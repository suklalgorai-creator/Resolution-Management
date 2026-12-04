import '../../../../core/utils/clock.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/activity_execution_result.dart';
import '../entities/daily_task.dart';
import '../enums/activity_log_event_type.dart';
import '../enums/daily_task_status.dart';
import '../policies/missed_task_policy.dart';
import '../ports/rollover_source_eligibility_port.dart';
import '../repositories/daily_accountability_repository.dart';
import 'task_transition_executor.dart';

/// Marks eligible overdue unfinished tasks (`localDate < today`) as `missed`
/// with matching audit-trail [ActivityLog] entries inside a single transaction,
/// while soft-cancelling paused, post-archive, or deleted Habit tasks (`P2-2`).
final class RolloverMissedTasks {
  const RolloverMissedTasks({
    required DailyAccountabilityRepository dailyRepository,
    required TaskTransitionExecutor executor,
    required AppClock clock,
    RolloverSourceEligibilityPort eligibilityPort =
        const NoopRolloverSourceEligibilityPort(),
  }) : _dailyRepository = dailyRepository,
       _executor = executor,
       _clock = clock,
       _eligibilityPort = eligibilityPort;

  static const int _batchLimit = 200;
  static const int _maxBatchesPerPass = 50;

  final DailyAccountabilityRepository _dailyRepository;
  final TaskTransitionExecutor _executor;
  final AppClock _clock;
  final RolloverSourceEligibilityPort _eligibilityPort;

  Future<MissedRolloverResult> rolloverOverdueTasks() {
    return _dailyRepository.runInTransaction(() async {
      final today = _clock.todayLocal();
      final nowUtcMillis = _clock.nowUtc().millisecondsSinceEpoch;
      var scannedCount = 0;
      var softCancelledTotal = 0;
      final updatedTasks = <DailyTask>[];

      for (var batch = 0; batch < _maxBatchesPerPass; batch++) {
        final overdueBatch = await _dailyRepository.getOverdueUnfinishedTasks(
          beforeDate: today,
          limit: _batchLimit,
          offset: 0,
        );
        if (overdueBatch.isEmpty) {
          break;
        }
        scannedCount += overdueBatch.length;

        final policyEligible = overdueBatch
            .where(
              (t) => MissedTaskPolicy.isEligibleForRollover(t, today: today),
            )
            .toList(growable: false);
        final eligibilityById = await _eligibilityPort.classifyOverdueTasks(
          policyEligible,
          today: today,
        );

        final softCancelIds = <String>[];
        final markMissedTasks = <DailyTask>[];
        for (final task in policyEligible) {
          final decision =
              eligibilityById[task.id] ?? RolloverTaskEligibility.markMissed;
          if (decision == RolloverTaskEligibility.softCancel) {
            softCancelIds.add(task.id);
          } else {
            markMissedTasks.add(task);
          }
        }

        final softCancelledInBatch = softCancelIds.isEmpty
            ? 0
            : await _dailyRepository.cancelUnfinishedTasksByIds(
                taskIds: softCancelIds,
                nowUtcMillis: nowUtcMillis,
              );
        softCancelledTotal += softCancelledInBatch;

        var transitionedInBatch = 0;
        for (final task in markMissedTasks) {
          final result = await _executor.transition(
            taskId: task.id,
            targetStatus: DailyTaskStatus.missed,
            explicitEventType: ActivityLogEventType.missed,
            isSystemRollover: true,
            allowIdempotentRepeat: true,
          );
          if (!result.wasIdempotentNoOp) {
            updatedTasks.add(result.task);
            transitionedInBatch++;
          }
        }

        final handledInBatch = transitionedInBatch + softCancelledInBatch;
        if (handledInBatch == 0 || overdueBatch.length < _batchLimit) {
          break;
        }
      }

      return MissedRolloverResult(
        scannedCount: scannedCount,
        markedMissedCount: updatedTasks.length,
        softCancelledCount: softCancelledTotal,
        updatedTasks: List<DailyTask>.unmodifiable(updatedTasks),
      );
    });
  }

  /// Explicitly marks a single overdue task (`localDate < today`) as missed
  /// after verifying source eligibility inside the same SQLite transaction.
  Future<TaskExecutionResult> markTaskMissed({required String taskId}) {
    return _dailyRepository.runInTransaction(() async {
      final today = _clock.todayLocal();
      final existing = await _dailyRepository.getTaskById(taskId);
      if (existing != null) {
        MissedTaskPolicy.assertEligibleForRollover(existing, today: today);
        final classification = await _eligibilityPort.classifyOverdueTasks([
          existing,
        ], today: today);
        if (classification[existing.id] == RolloverTaskEligibility.softCancel) {
          throw InvalidLifecycleTransitionException(
            'Task "${existing.id}" is ineligible for missed rollover because '
            'its source habit is paused, archived, or deleted.',
          );
        }
      }
      return _executor.transition(
        taskId: taskId,
        targetStatus: DailyTaskStatus.missed,
        explicitEventType: ActivityLogEventType.missed,
        isSystemRollover: true,
        allowIdempotentRepeat: true,
      );
    });
  }
}
