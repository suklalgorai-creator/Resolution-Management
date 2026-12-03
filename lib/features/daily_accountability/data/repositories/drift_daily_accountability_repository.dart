import '../../../../core/utils/local_date.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../../domain/entities/activity_log.dart';
import '../../domain/entities/daily_task.dart';
import '../../domain/enums/activity_source_type.dart';
import '../../domain/repositories/daily_accountability_repository.dart';
import '../../domain/value_objects/daily_task_source_key.dart';
import '../datasources/daily_accountability_local_datasource.dart';
import '../mappers/daily_accountability_mappers.dart';

/// Drift/SQLite implementation of [DailyAccountabilityRepository].
class DriftDailyAccountabilityRepository
    implements DailyAccountabilityRepository {
  const DriftDailyAccountabilityRepository(this._localDataSource);

  final DailyAccountabilityLocalDataSource _localDataSource;

  @override
  Future<void> saveOrUpdateTask(DailyTask task) {
    if (task.titleSnapshot.trim().isEmpty) {
      throw const DomainValidationException(
        'DailyTask titleSnapshot cannot be empty.',
      );
    }
    return _localDataSource.upsertTask(task.toCompanion());
  }

  @override
  Future<DailyTask?> getTaskById(String taskId) async {
    final row = await _localDataSource.getTaskById(taskId);
    return row?.toDomain();
  }

  @override
  Future<DailyTask?> findTaskBySourceKey(DailyTaskSourceKey key) async {
    final row = await _localDataSource.findTaskBySourceKey(
      sourceType: key.sourceType.storageKey,
      sourceId: key.sourceId,
      localDate: key.localDate.toIsoString(),
      slotIndex: key.slotIndex,
    );
    return row?.toDomain();
  }

  @override
  Future<List<DailyTask>> getTasksForDate(LocalDate date) async {
    final rows = await _localDataSource.getTasksForDate(date.toIsoString());
    return rows.map((r) => r.toDomain()).toList(growable: false);
  }

  @override
  Stream<List<DailyTask>> watchTasksForDate(LocalDate date) {
    return _localDataSource
        .watchTasksForDate(date.toIsoString())
        .map((rows) => rows.map((r) => r.toDomain()).toList(growable: false));
  }

  @override
  Future<List<DailyTask>> getTasksInRange(BoundedDateRange range) async {
    final rows = await _localDataSource.getTasksInRange(
      fromDate: range.fromDate.toIsoString(),
      toDateInclusive: range.toDateInclusive.toIsoString(),
    );
    return rows.map((r) => r.toDomain()).toList(growable: false);
  }

  @override
  Future<void> recordActivityAndTransitionTask({
    required DailyTask updatedTask,
    required ActivityLog newLog,
  }) {
    if (newLog.dailyTaskId != updatedTask.id) {
      throw const DomainValidationException(
        'ActivityLog dailyTaskId must match updatedTask.id.',
      );
    }
    if (!newLog.isCurrent) {
      throw const DomainValidationException(
        'Newly recorded ActivityLog must have isCurrent == true.',
      );
    }
    return _localDataSource.recordActivityAndTransitionTask(
      updatedTask: updatedTask.toCompanion(),
      newLog: newLog.toCompanion(),
    );
  }

  @override
  Future<List<ActivityLog>> getActivityLogsForTask(String dailyTaskId) async {
    final rows = await _localDataSource.getActivityLogsForTask(dailyTaskId);
    return rows.map((r) => r.toDomain()).toList(growable: false);
  }

  @override
  Future<List<ActivityLog>> getActivityHistoryForSource({
    required ActivitySourceType sourceType,
    required String sourceId,
    required BoundedDateRange range,
    int limit = 100,
    int offset = 0,
  }) async {
    if (limit <= 0 || offset < 0) {
      throw const DomainValidationException(
        'Pagination requires limit > 0 and offset >= 0.',
      );
    }
    final rows = await _localDataSource.getActivityHistoryForSource(
      sourceType: sourceType.storageKey,
      sourceId: sourceId,
      fromDate: range.fromDate.toIsoString(),
      toDateInclusive: range.toDateInclusive.toIsoString(),
      limit: limit,
      offset: offset,
    );
    return rows.map((r) => r.toDomain()).toList(growable: false);
  }
}
