import '../../../../core/utils/local_date.dart';
import '../entities/activity_log.dart';
import '../entities/daily_task.dart';
import '../enums/activity_source_type.dart';
import '../value_objects/daily_task_source_key.dart';

/// Persistence contract for Daily Accountability (`Phase 5.1`).
/// All queries are date-bounded or paginated (`Standards` §C).
abstract interface class DailyAccountabilityRepository {
  Future<void> saveOrUpdateTask(DailyTask task);

  Future<DailyTask?> getTaskById(String taskId);

  Future<DailyTask?> findTaskBySourceKey(DailyTaskSourceKey key);

  Future<List<DailyTask>> getTasksForDate(LocalDate date);

  Stream<List<DailyTask>> watchTasksForDate(LocalDate date);

  Future<List<DailyTask>> getTasksInRange(BoundedDateRange range);

  /// Atomically updates [updatedTask], marks any prior current log for this
  /// task as superseded (`isCurrent = false`), and inserts [newLog].
  Future<void> recordActivityAndTransitionTask({
    required DailyTask updatedTask,
    required ActivityLog newLog,
  });

  Future<List<ActivityLog>> getActivityLogsForTask(String dailyTaskId);

  /// Bounded and paginated activity history lookup for a specific source.
  Future<List<ActivityLog>> getActivityHistoryForSource({
    required ActivitySourceType sourceType,
    required String sourceId,
    required BoundedDateRange range,
    int limit = 100,
    int offset = 0,
  });
}
