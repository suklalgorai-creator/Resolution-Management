import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/activity_log.dart';
import '../../domain/entities/daily_task.dart';
import '../../domain/repositories/daily_accountability_repository.dart';
import '../../domain/services/future_task_reconciler.dart';
import '../../domain/value_objects/daily_task_source_key.dart';
import '../mappers/daily_accountability_mappers.dart';
import 'activity_execution_local_datasource.dart';

/// Encapsulates Drift queries and transactions for Daily Accountability.
class DailyAccountabilityLocalDataSource {
  DailyAccountabilityLocalDataSource(
    this._db, [
    ActivityExecutionLocalDataSource? activityExecution,
  ]) : _activityExecution =
           activityExecution ?? ActivityExecutionLocalDataSource(_db);

  final AppDatabase _db;
  final ActivityExecutionLocalDataSource _activityExecution;

  Future<T> runInTransaction<T>(Future<T> Function() action) =>
      _activityExecution.runInTransaction(action);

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
  }) => _activityExecution.executeTaskTransition(
    taskId: taskId,
    planTransition: planTransition,
    onCommittedInTx: onCommittedInTx,
  );

  Future<void> upsertTask(DailyTasksCompanion task) {
    return _db.into(_db.dailyTasks).insertOnConflictUpdate(task);
  }

  Future<DailyTaskUpsertOutcome> upsertTaskBySourceKey(DailyTask task) {
    return _db.transaction(() => _upsertTaskBySourceKeyInTx(task));
  }

  Future<DailyTaskBatchSyncResult> ensureTasksIdempotently(
    List<DailyTask> tasks,
  ) {
    return _db.transaction(() => _ensureTasksIdempotentlyInTx(tasks));
  }

  Future<ReconcileAndPersistResult> reconcileAndPersistTasks({
    required List<SourceReconciliationScope> reconciliations,
    required List<SourceFullCancellationScope> fullCancelSources,
    required List<DailyTask> tasksToEnsure,
    required int nowUtcMillis,
  }) {
    return _db.transaction(() async {
      var cancelledCount = 0;

      for (final scope in reconciliations) {
        if (scope.toDateInclusive < scope.fromDate) continue;
        final existingRows = await getTasksForSourceInRange(
          sourceType: scope.sourceType.storageKey,
          sourceId: scope.sourceId,
          fromDate: scope.fromDate.toIsoString(),
          toDateInclusive: scope.toDateInclusive.toIsoString(),
        );
        final existing = existingRows
            .map((r) => r.toDomain())
            .toList(growable: false);
        final obsoleteIds =
            FutureTaskReconciler.selectObsoleteUnfinishedTaskIds(
              existing,
              validSlots: scope.validSlots,
            );
        if (obsoleteIds.isNotEmpty) {
          cancelledCount +=
              await (_db.update(_db.dailyTasks)..where(
                    (t) =>
                        t.deletedAt.isNull() &
                        t.id.isIn(obsoleteIds) &
                        t.status.isIn(const ['not_started', 'in_progress']),
                  ))
                  .write(
                    DailyTasksCompanion(
                      deletedAt: Value(nowUtcMillis),
                      updatedAt: Value(nowUtcMillis),
                    ),
                  );
        }
      }

      for (final full in fullCancelSources) {
        cancelledCount +=
            await (_db.update(_db.dailyTasks)..where(
                  (t) =>
                      t.deletedAt.isNull() &
                      t.sourceType.equals(full.sourceType.storageKey) &
                      t.sourceId.equals(full.sourceId) &
                      t.localDate.isBiggerOrEqualValue(
                        full.fromDate.toIsoString(),
                      ) &
                      t.status.isIn(const ['not_started', 'in_progress']),
                ))
                .write(
                  DailyTasksCompanion(
                    deletedAt: Value(nowUtcMillis),
                    updatedAt: Value(nowUtcMillis),
                  ),
                );
      }

      final syncResult = await _ensureTasksIdempotentlyInTx(tasksToEnsure);
      return ReconcileAndPersistResult(
        cancelledObsoleteCount: cancelledCount,
        syncResult: syncResult,
      );
    });
  }

  Future<DailyTaskBatchSyncResult> _ensureTasksIdempotentlyInTx(
    List<DailyTask> tasks,
  ) async {
    if (tasks.isEmpty) {
      return const DailyTaskBatchSyncResult(
        insertedCount: 0,
        updatedCount: 0,
        preservedCount: 0,
        tasks: [],
      );
    }

    final uniqueBySourceKey = <DailyTaskSourceKey, DailyTask>{};
    for (final task in tasks) {
      uniqueBySourceKey.putIfAbsent(task.sourceKey, () => task);
    }

    var insertedCount = 0;
    var updatedCount = 0;
    var preservedCount = 0;
    final persisted = <DailyTask>[];

    for (final task in uniqueBySourceKey.values) {
      final outcome = await _upsertTaskBySourceKeyInTx(task);
      if (outcome.inserted) insertedCount++;
      if (outcome.updated) updatedCount++;
      if (outcome.preservedHistoricalStatus) preservedCount++;
      persisted.add(outcome.task);
    }

    return DailyTaskBatchSyncResult(
      insertedCount: insertedCount,
      updatedCount: updatedCount,
      preservedCount: preservedCount,
      tasks: List<DailyTask>.unmodifiable(persisted),
    );
  }

  Future<DailyTaskUpsertOutcome> _upsertTaskBySourceKeyInTx(
    DailyTask candidate,
  ) async {
    final existingRow = await findTaskBySourceKey(
      sourceType: candidate.sourceType.storageKey,
      sourceId: candidate.sourceId,
      localDate: candidate.localDate.toIsoString(),
      slotIndex: candidate.slotIndex,
    );

    if (existingRow == null) {
      await _db.into(_db.dailyTasks).insert(candidate.toCompanion());
      return DailyTaskUpsertOutcome(
        task: candidate,
        inserted: true,
        updated: false,
        preservedHistoricalStatus: false,
      );
    }

    final existing = existingRow.toDomain();
    if (existing.status.isResolved) {
      return DailyTaskUpsertOutcome(
        task: existing,
        inserted: false,
        updated: false,
        preservedHistoricalStatus: true,
      );
    }

    final updated = existing.copyWith(
      scheduleVersionId: candidate.scheduleVersionId,
      titleSnapshot: candidate.titleSnapshot,
      categorySnapshot: candidate.categorySnapshot,
      preferredTimeMinutes: candidate.preferredTimeMinutes,
      expectedDurationMinutes: candidate.expectedDurationMinutes,
      plannedQuantity: candidate.plannedQuantity,
      quantityUnit: candidate.quantityUnit,
      timezone: candidate.timezone,
      updatedAtUtcMillis: candidate.updatedAtUtcMillis,
    );
    await (_db.update(
      _db.dailyTasks,
    )..where((t) => t.id.equals(existing.id))).write(updated.toCompanion());
    return DailyTaskUpsertOutcome(
      task: updated,
      inserted: false,
      updated: true,
      preservedHistoricalStatus: false,
    );
  }

  Future<int> cancelUnfinishedFutureTasks({
    required String sourceType,
    required String sourceId,
    required String fromDate,
    required int nowUtcMillis,
  }) {
    return _db.transaction(() {
      return (_db.update(_db.dailyTasks)..where(
            (t) =>
                t.deletedAt.isNull() &
                t.sourceType.equals(sourceType) &
                t.sourceId.equals(sourceId) &
                t.localDate.isBiggerOrEqualValue(fromDate) &
                t.status.isIn(const ['not_started', 'in_progress']),
          ))
          .write(
            DailyTasksCompanion(
              deletedAt: Value(nowUtcMillis),
              updatedAt: Value(nowUtcMillis),
            ),
          );
    });
  }

  Future<int> cancelUnfinishedTasksByIds({
    required List<String> taskIds,
    required int nowUtcMillis,
  }) {
    if (taskIds.isEmpty) return Future.value(0);
    return _db.transaction(() {
      return (_db.update(_db.dailyTasks)..where(
            (t) =>
                t.deletedAt.isNull() &
                t.id.isIn(taskIds) &
                t.status.isIn(const ['not_started', 'in_progress']),
          ))
          .write(
            DailyTasksCompanion(
              deletedAt: Value(nowUtcMillis),
              updatedAt: Value(nowUtcMillis),
            ),
          );
    });
  }

  Future<List<DailyTaskRow>> getTasksForSourceInRange({
    required String sourceType,
    required String sourceId,
    required String fromDate,
    required String toDateInclusive,
  }) {
    return (_db.select(_db.dailyTasks)
          ..where(
            (t) =>
                t.deletedAt.isNull() &
                t.sourceType.equals(sourceType) &
                t.sourceId.equals(sourceId) &
                t.localDate.isBiggerOrEqualValue(fromDate) &
                t.localDate.isSmallerOrEqualValue(toDateInclusive),
          )
          ..orderBy([
            (t) => OrderingTerm.asc(t.localDate),
            (t) => OrderingTerm.asc(t.slotIndex),
          ]))
        .get();
  }

  Future<List<DailyTaskRow>> getOverdueUnfinishedTasks({
    required String beforeDate,
    required int limit,
    required int offset,
  }) {
    return (_db.select(_db.dailyTasks)
          ..where(
            (t) =>
                t.deletedAt.isNull() &
                t.localDate.isSmallerThanValue(beforeDate) &
                t.status.isIn(const ['not_started', 'in_progress']),
          )
          ..orderBy([
            (t) => OrderingTerm.asc(t.localDate),
            (t) => OrderingTerm.asc(t.createdAt),
          ])
          ..limit(limit, offset: offset))
        .get();
  }

  Future<DailyTaskRow?> getTaskById(String id) {
    return (_db.select(
      _db.dailyTasks,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<DailyTaskRow?> findTaskBySourceKey({
    required String sourceType,
    required String sourceId,
    required String localDate,
    required int slotIndex,
  }) {
    return (_db.select(_db.dailyTasks)..where(
          (t) =>
              t.deletedAt.isNull() &
              t.sourceType.equals(sourceType) &
              t.sourceId.equals(sourceId) &
              t.localDate.equals(localDate) &
              t.slotIndex.equals(slotIndex),
        ))
        .getSingleOrNull();
  }

  Future<List<DailyTaskRow>> getTasksForDate(String localDate) {
    return (_db.select(_db.dailyTasks)
          ..where((t) => t.deletedAt.isNull() & t.localDate.equals(localDate))
          ..orderBy([
            (t) => OrderingTerm.asc(t.preferredTimeMinutes),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .get();
  }

  Stream<List<DailyTaskRow>> watchTasksForDate(String localDate) {
    return (_db.select(_db.dailyTasks)
          ..where((t) => t.deletedAt.isNull() & t.localDate.equals(localDate))
          ..orderBy([
            (t) => OrderingTerm.asc(t.preferredTimeMinutes),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch();
  }

  Future<List<DailyTaskRow>> getTasksInRange({
    required String fromDate,
    required String toDateInclusive,
  }) {
    return (_db.select(_db.dailyTasks)
          ..where(
            (t) =>
                t.deletedAt.isNull() &
                t.localDate.isBiggerOrEqualValue(fromDate) &
                t.localDate.isSmallerOrEqualValue(toDateInclusive),
          )
          ..orderBy([
            (t) => OrderingTerm.asc(t.localDate),
            (t) => OrderingTerm.asc(t.preferredTimeMinutes),
          ]))
        .get();
  }

  Future<void> recordActivityAndTransitionTask({
    required DailyTasksCompanion updatedTask,
    required ActivityLogsCompanion newLog,
  }) => _activityExecution.recordActivityAndTransitionTask(
    updatedTask: updatedTask,
    newLog: newLog,
  );

  Future<List<ActivityLogRow>> getActivityLogsForTask(String dailyTaskId) =>
      _activityExecution.getActivityLogsForTask(dailyTaskId);

  Future<List<ActivityLogRow>> getActivityHistoryForSource({
    required String sourceType,
    required String sourceId,
    required String fromDate,
    required String toDateInclusive,
    required int limit,
    required int offset,
  }) => _activityExecution.getActivityHistoryForSource(
    sourceType: sourceType,
    sourceId: sourceId,
    fromDate: fromDate,
    toDateInclusive: toDateInclusive,
    limit: limit,
    offset: offset,
  );
}
