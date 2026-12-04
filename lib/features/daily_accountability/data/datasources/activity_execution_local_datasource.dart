import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../../domain/entities/activity_log.dart';
import '../../domain/entities/daily_task.dart';
import '../../domain/repositories/daily_accountability_repository.dart';
import '../mappers/daily_accountability_mappers.dart';

/// Transactional SQLite execution & audit-trail queries for [ActivityLog] and
/// [DailyTask] state transitions (`Phase 5.3`).
final class ActivityExecutionLocalDataSource {
  const ActivityExecutionLocalDataSource(this._db);

  final AppDatabase _db;

  Future<T> runInTransaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  Future<TaskTransitionCommit> executeTaskTransition({
    required String taskId,
    required TaskTransitionPlan Function(TaskExecutionSnapshot snapshot)
    planTransition,
    Future<void> Function(
      DailyTask updatedTask,
      ActivityLog? newLog,
      List<ActivityLog> priorLogs,
    )?
    onCommittedInTx,
  }) {
    return _db.transaction(() async {
      final existingRow =
          await (_db.select(_db.dailyTasks)
                ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
              .getSingleOrNull();
      if (existingRow == null) {
        throw ResolutionNotFoundException('DailyTask "$taskId" not found.');
      }

      final existingTask = existingRow.toDomain();
      final logRows = await getActivityLogsForTask(taskId);
      final priorLogs = logRows
          .map((r) => r.toDomain())
          .toList(growable: false);
      final currentLogs = priorLogs
          .where((l) => l.isCurrent)
          .toList(growable: false);
      if (currentLogs.length > 1) {
        throw const DomainValidationException(
          'ActivityLog invariant violated: multiple current logs exist.',
        );
      }
      final currentLog = currentLogs.isEmpty ? null : currentLogs.single;

      final plan = planTransition(
        TaskExecutionSnapshot(
          task: existingTask,
          logs: priorLogs,
          currentLog: currentLog,
        ),
      );
      if (plan.isNoOp) {
        return TaskTransitionCommit(
          task: existingTask,
          activityLog: currentLog,
          wasNoOp: true,
          priorLogs: priorLogs,
        );
      }

      final updatedTask = plan.updatedTask;
      final newLog = plan.newLog;
      if (updatedTask.id != taskId || updatedTask.isDeleted) {
        throw const DomainValidationException(
          'Transition target must preserve task ID and non-deleted state.',
        );
      }
      if (updatedTask.titleSnapshot.trim().isEmpty ||
          updatedTask.timezone.trim().isEmpty) {
        throw const DomainValidationException(
          'DailyTask titleSnapshot and timezone cannot be empty.',
        );
      }

      final updatedRows =
          await (_db.update(_db.dailyTasks)
                ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
              .write(updatedTask.toCompanion());
      if (updatedRows != 1) {
        throw ResolutionNotFoundException(
          'DailyTask "$taskId" could not be updated because it no longer exists.',
        );
      }

      if (newLog != null) {
        if (newLog.dailyTaskId != taskId) {
          throw const DomainValidationException(
            'ActivityLog dailyTaskId must match updatedTask.id.',
          );
        }
        if (newLog.sourceType != existingTask.sourceType ||
            newLog.sourceId != existingTask.sourceId) {
          throw const DomainValidationException(
            'ActivityLog source identity must match parent DailyTask.',
          );
        }
        if (!newLog.isCurrent) {
          throw const DomainValidationException(
            'Newly recorded ActivityLog must have isCurrent == true.',
          );
        }
        if (newLog.supersedesLogId != null) {
          await assertValidSupersedesChain(
            dailyTaskId: taskId,
            newLogId: newLog.id,
            supersedesLogId: newLog.supersedesLogId!,
          );
        }

        await (_db.update(_db.activityLogs)..where(
              (t) => t.dailyTaskId.equals(taskId) & t.isCurrent.equals(1),
            ))
            .write(const ActivityLogsCompanion(isCurrent: Value(0)));
        await _db.into(_db.activityLogs).insert(newLog.toCompanion());
      }

      if (onCommittedInTx != null) {
        await onCommittedInTx(updatedTask, newLog, priorLogs);
      }

      return TaskTransitionCommit(
        task: updatedTask,
        activityLog: newLog ?? currentLog,
        wasNoOp: false,
        priorLogs: priorLogs,
      );
    });
  }

  Future<void> recordActivityAndTransitionTask({
    required DailyTasksCompanion updatedTask,
    required ActivityLogsCompanion newLog,
  }) {
    return _db.transaction(() async {
      final supersedesId = newLog.supersedesLogId.value;
      if (supersedesId != null) {
        await assertValidSupersedesChain(
          dailyTaskId: newLog.dailyTaskId.value,
          newLogId: newLog.id.value,
          supersedesLogId: supersedesId,
        );
      }

      await _db.into(_db.dailyTasks).insertOnConflictUpdate(updatedTask);
      await (_db.update(_db.activityLogs)..where(
            (t) =>
                t.dailyTaskId.equals(newLog.dailyTaskId.value) &
                t.isCurrent.equals(1),
          ))
          .write(const ActivityLogsCompanion(isCurrent: Value(0)));
      await _db.into(_db.activityLogs).insert(newLog);
    });
  }

  Future<void> assertValidSupersedesChain({
    required String dailyTaskId,
    required String newLogId,
    required String supersedesLogId,
  }) async {
    if (supersedesLogId == newLogId) {
      throw const DomainValidationException(
        'ActivityLog cannot supersede itself.',
      );
    }

    final taskLogs = await (_db.select(
      _db.activityLogs,
    )..where((t) => t.dailyTaskId.equals(dailyTaskId))).get();
    final byId = <String, ActivityLogRow>{
      for (final row in taskLogs) row.id: row,
    };
    if (!byId.containsKey(supersedesLogId)) {
      throw const DomainValidationException(
        'Referenced supersedesLogId does not exist for this DailyTask.',
      );
    }

    final visited = <String>{newLogId};
    String? cursor = supersedesLogId;
    while (cursor != null) {
      if (!visited.add(cursor)) {
        throw const DomainValidationException(
          'ActivityLog supersedes_log_id chain contains a cycle.',
        );
      }
      cursor = byId[cursor]?.supersedesLogId;
    }
  }

  Future<List<ActivityLogRow>> getActivityLogsForTask(String dailyTaskId) {
    return (_db.select(_db.activityLogs)
          ..where((t) => t.dailyTaskId.equals(dailyTaskId))
          ..orderBy([
            (t) => OrderingTerm.desc(t.isCurrent),
            (t) => OrderingTerm.desc(t.occurredAt),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .get();
  }

  Future<List<ActivityLogRow>> getActivityHistoryForSource({
    required String sourceType,
    required String sourceId,
    required String fromDate,
    required String toDateInclusive,
    required int limit,
    required int offset,
  }) {
    return (_db.select(_db.activityLogs)
          ..where(
            (t) =>
                t.sourceType.equals(sourceType) &
                t.sourceId.equals(sourceId) &
                t.isCurrent.equals(1) &
                t.loggedLocalDate.isBiggerOrEqualValue(fromDate) &
                t.loggedLocalDate.isSmallerOrEqualValue(toDateInclusive),
          )
          ..orderBy([
            (t) => OrderingTerm.desc(t.loggedLocalDate),
            (t) => OrderingTerm.desc(t.occurredAt),
          ])
          ..limit(limit, offset: offset))
        .get();
  }
}
