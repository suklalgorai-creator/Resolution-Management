import '../../../../core/utils/clock.dart';
import '../entities/activity_execution_result.dart';
import '../enums/activity_log_event_type.dart';
import '../enums/activity_source_type.dart';
import '../enums/daily_task_status.dart';
import '../policies/activity_execution_validator.dart';
import '../policies/daily_task_lifecycle_policy.dart';
import '../repositories/daily_accountability_repository.dart';
import 'task_transition_executor.dart';

/// Reverses a resolved [DailyTask] outcome cleanly via `isReversal: true` and
/// [DailyTaskLifecyclePolicy.assertValidReversalWithHistory].
///
/// - On `today`, [undoOrReverse] reverts `completed` / `partiallyCompleted` /
///   `intentionallySkipped` back to `notStarted`.
/// - On editable past dates (`[today - 30, today)`), [undoOrReverse] reverts
///   those resolved states back to `missed`.
/// - [returnToInProgress] only transitions `completed` / `partiallyCompleted` on
///   `today` back to `inProgress`, strictly rejecting `intentionallySkipped` and
///   `missed` tasks.
final class ReverseDailyTaskActivity {
  const ReverseDailyTaskActivity({
    required TaskTransitionExecutor executor,
    required DailyAccountabilityRepository dailyRepository,
    required AppClock clock,
  }) : _executor = executor,
       _dailyRepository = dailyRepository,
       _clock = clock;

  final TaskTransitionExecutor _executor;
  final DailyAccountabilityRepository _dailyRepository;
  final AppClock _clock;

  Future<TaskExecutionResult> undoOrReverse({
    required String taskId,
    String? note,
    ActivitySourceType? expectedSourceType,
    String? expectedSourceId,
    String? expectedCurrentLogId,
  }) async {
    final existing = await _dailyRepository.getTaskById(taskId);
    final today = _clock.todayLocal();
    final targetStatus = existing == null
        ? DailyTaskStatus.notStarted
        : DailyTaskLifecyclePolicy.statusAfterReversal(
            existing.localDate,
            today: today,
          );

    return _executor.transition(
      taskId: taskId,
      targetStatus: targetStatus,
      explicitEventType: ActivityLogEventType.reverted,
      isReversal: true,
      allowIdempotentRepeat: false,
      expectedSourceType: expectedSourceType,
      expectedSourceId: expectedSourceId,
      expectedCurrentLogId: expectedCurrentLogId,
      resolvePayload: (task) => (
        actualQuantity: 0.0,
        quantityUnit: task.quantityUnit,
        actualDurationMinutes: null,
        note: ActivityExecutionValidator.normalizeOptionalText(note),
      ),
    );
  }

  Future<TaskExecutionResult> returnToInProgress({
    required String taskId,
    String? note,
    ActivitySourceType? expectedSourceType,
    String? expectedSourceId,
    String? expectedCurrentLogId,
  }) {
    return _executor.transition(
      taskId: taskId,
      targetStatus: DailyTaskStatus.inProgress,
      explicitEventType: ActivityLogEventType.reverted,
      isReversal: true,
      allowIdempotentRepeat: false,
      expectedSourceType: expectedSourceType,
      expectedSourceId: expectedSourceId,
      expectedCurrentLogId: expectedCurrentLogId,
      resolvePayload: (task) => (
        actualQuantity: 0.0,
        quantityUnit: task.quantityUnit,
        actualDurationMinutes: null,
        note: ActivityExecutionValidator.normalizeOptionalText(note),
      ),
    );
  }
}
