import '../../../../core/utils/local_date.dart';
import '../entities/activity_log.dart';
import '../entities/daily_task.dart';
import '../enums/activity_source_type.dart';
import '../value_objects/daily_task_source_key.dart';

/// Outcome of an idempotent single-task upsert keyed by [DailyTaskSourceKey].
final class DailyTaskUpsertOutcome {
  const DailyTaskUpsertOutcome({
    required this.task,
    required this.inserted,
    required this.updated,
    required this.preservedHistoricalStatus,
  });

  final DailyTask task;
  final bool inserted;
  final bool updated;
  final bool preservedHistoricalStatus;
}

/// Summary returned by transactional batch idempotent task synchronization.
final class DailyTaskBatchSyncResult {
  const DailyTaskBatchSyncResult({
    required this.insertedCount,
    required this.updatedCount,
    required this.preservedCount,
    required this.tasks,
  });

  final int insertedCount;
  final int updatedCount;
  final int preservedCount;
  final List<DailyTask> tasks;
}

/// Reconciliation target for one scheduled source within `[fromDate, toDateInclusive]`.
final class SourceReconciliationScope {
  const SourceReconciliationScope({
    required this.sourceType,
    required this.sourceId,
    required this.fromDate,
    required this.toDateInclusive,
    required this.validSlots,
  });

  final ActivitySourceType sourceType;
  final String sourceId;
  final LocalDate fromDate;
  final LocalDate toDateInclusive;
  final Set<(LocalDate, int)> validSlots;
}

/// Full future unfinished-task cancellation target (`>= fromDate`) for an
/// inactive source participating in an atomic sync transaction.
final class SourceFullCancellationScope {
  const SourceFullCancellationScope({
    required this.sourceType,
    required this.sourceId,
    required this.fromDate,
  });

  final ActivitySourceType sourceType;
  final String sourceId;
  final LocalDate fromDate;
}

/// Combined outcome of an atomic reconcile-and-persist transaction (`P1-1`).
final class ReconcileAndPersistResult {
  const ReconcileAndPersistResult({
    required this.cancelledObsoleteCount,
    required this.syncResult,
  });

  final int cancelledObsoleteCount;
  final DailyTaskBatchSyncResult syncResult;
}

/// Authoritative task and activity history loaded inside an exclusive
/// database transaction for concurrency-safe workflow decisions (`Phase 5.3`).
final class TaskExecutionSnapshot {
  const TaskExecutionSnapshot({
    required this.task,
    required this.logs,
    required this.currentLog,
  });

  final DailyTask task;
  final List<ActivityLog> logs;
  final ActivityLog? currentLog;
}

/// Pure transition output planned from [TaskExecutionSnapshot].
final class TaskTransitionPlan {
  const TaskTransitionPlan.commit({required this.updatedTask, this.newLog})
    : isNoOp = false;

  const TaskTransitionPlan.noOp(this.updatedTask)
    : newLog = null,
      isNoOp = true;

  final DailyTask updatedTask;
  final ActivityLog? newLog;
  final bool isNoOp;
}

/// Committed result produced by [DailyAccountabilityRepository.executeTaskTransition].
final class TaskTransitionCommit {
  const TaskTransitionCommit({
    required this.task,
    required this.activityLog,
    required this.wasNoOp,
    required this.priorLogs,
  });

  final DailyTask task;
  final ActivityLog? activityLog;
  final bool wasNoOp;
  final List<ActivityLog> priorLogs;
}

/// Persistence contract for Daily Accountability (`Phase 5.1` + `5.1.1` + `5.3`).
/// All queries are date-bounded or paginated (`Standards` §C).
abstract interface class DailyAccountabilityRepository {
  Future<T> runInTransaction<T>(Future<T> Function() action);

  /// Atomically reads the active [DailyTask] and its [ActivityLog] history,
  /// invokes [planTransition], persists the updated task + optional new
  /// superseding log, and executes optional [onCommittedInTx] callbacks within
  /// one SQLite transaction.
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
  });

  Future<void> saveOrUpdateTask(DailyTask task);

  /// Idempotently inserts or updates a scheduled task keyed by logical identity
  /// `(sourceType, sourceId, localDate, slotIndex)`.
  ///
  /// Preserves the existing task ID, creation timestamp, resolved status, and
  /// `ActivityLog` history.
  Future<DailyTaskUpsertOutcome> upsertTaskBySourceKey(DailyTask task);

  /// Transactionally synchronizes a batch of scheduled tasks keyed by
  /// [DailyTaskSourceKey], deduplicating duplicate keys within the batch and
  /// preserving historical/completed tasks and `ActivityLog` entries.
  Future<DailyTaskBatchSyncResult> ensureTasksIdempotently(
    List<DailyTask> tasks,
  );

  /// Atomically reconciles obsolete unfinished tasks across [reconciliations]
  /// and [fullCancelSources], then idempotently persists [tasksToEnsure] inside
  /// a single database transaction so failure rolls back all cancellations.
  Future<ReconcileAndPersistResult> reconcileAndPersistTasks({
    required List<SourceReconciliationScope> reconciliations,
    List<SourceFullCancellationScope> fullCancelSources = const [],
    required List<DailyTask> tasksToEnsure,
    required int nowUtcMillis,
  });

  /// Soft-cancels unfinished (`not_started` / `in_progress`) future tasks for
  /// `[sourceType]/[sourceId]` on or after [fromDate], preserving completed/
  /// resolved tasks and all `ActivityLog` records. Returns affected row count.
  Future<int> cancelUnfinishedFutureTasks({
    required ActivitySourceType sourceType,
    required String sourceId,
    required LocalDate fromDate,
    required int nowUtcMillis,
  });

  /// Soft-cancels specific unfinished (`not_started` / `in_progress`) tasks by
  /// ID during schedule reconciliation while preserving completed rows and
  /// `ActivityLog` history.
  Future<int> cancelUnfinishedTasksByIds({
    required List<String> taskIds,
    required int nowUtcMillis,
  });

  /// Returns active (non-deleted) tasks for one source within [range].
  Future<List<DailyTask>> getTasksForSourceInRange({
    required ActivitySourceType sourceType,
    required String sourceId,
    required BoundedDateRange range,
  });

  /// Bounded, indexed read-only query returning overdue unfinished tasks strictly
  /// prior to [beforeDate]. Does not mutate task statuses.
  Future<List<DailyTask>> getOverdueUnfinishedTasks({
    required LocalDate beforeDate,
    int limit = 200,
    int offset = 0,
  });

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
