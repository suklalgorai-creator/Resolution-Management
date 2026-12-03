import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

/// Encapsulates Drift queries and transactions for Daily Accountability.
class DailyAccountabilityLocalDataSource {
  const DailyAccountabilityLocalDataSource(this._db);

  final AppDatabase _db;

  Future<void> upsertTask(DailyTasksCompanion task) {
    return _db.into(_db.dailyTasks).insertOnConflictUpdate(task);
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
  }) {
    return _db.transaction(() async {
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

  Future<List<ActivityLogRow>> getActivityLogsForTask(String dailyTaskId) {
    return (_db.select(_db.activityLogs)
          ..where((t) => t.dailyTaskId.equals(dailyTaskId))
          ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]))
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
