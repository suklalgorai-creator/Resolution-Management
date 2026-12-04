import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/activity_execution_result.dart';
import '../enums/activity_log_event_type.dart';
import '../enums/activity_source_type.dart';
import '../enums/daily_task_status.dart';
import '../policies/activity_execution_validator.dart';
import 'task_transition_executor.dart';

/// Records an explicit, traceable correction for a task on `today` or within
/// the 30-day editable local calendar window (`HistoricalCorrectionPolicy`).
///
/// Always appends a superseding [ActivityLog] entry (`supersedesLogId`) without
/// mutating or deleting prior logs, enforcing optional [expectedCurrentLogId]
/// concurrency protection.
final class CorrectHistoricalActivity {
  const CorrectHistoricalActivity(this._executor);

  final TaskTransitionExecutor _executor;

  Future<TaskExecutionResult> call({
    required String taskId,
    required DailyTaskStatus correctedStatus,
    double? actualQuantity,
    String? quantityUnit,
    int? actualDurationMinutes,
    String? note,
    String? expectedCurrentLogId,
    ActivitySourceType? expectedSourceType,
    String? expectedSourceId,
  }) {
    if (correctedStatus != DailyTaskStatus.completed &&
        correctedStatus != DailyTaskStatus.partiallyCompleted &&
        correctedStatus != DailyTaskStatus.intentionallySkipped) {
      throw DomainValidationException(
        'Historical correction target must be completed, partially_completed, '
        'or intentionally_skipped (received "${correctedStatus.storageKey}").',
      );
    }

    return _executor.transition(
      taskId: taskId,
      targetStatus: correctedStatus,
      explicitEventType: switch (correctedStatus) {
        DailyTaskStatus.completed => ActivityLogEventType.completed,
        DailyTaskStatus.partiallyCompleted =>
          ActivityLogEventType.partiallyCompleted,
        DailyTaskStatus.intentionallySkipped =>
          ActivityLogEventType.intentionallySkipped,
        _ => null,
      },
      allowSameResolvedOutcomeAmendment: true,
      allowIdempotentRepeat: true,
      expectedSourceType: expectedSourceType,
      expectedSourceId: expectedSourceId,
      expectedCurrentLogId: expectedCurrentLogId,
      resolvePayload: (task) => switch (correctedStatus) {
        DailyTaskStatus.completed =>
          ActivityExecutionValidator.validateCompletionInput(
            task,
            actualQuantity: actualQuantity,
            quantityUnit: quantityUnit,
            actualDurationMinutes: actualDurationMinutes,
            note: note,
          ),
        DailyTaskStatus.partiallyCompleted =>
          ActivityExecutionValidator.validatePartialInput(
            task,
            actualQuantity: actualQuantity,
            quantityUnit: quantityUnit,
            actualDurationMinutes: actualDurationMinutes,
            note: note,
          ),
        DailyTaskStatus.intentionallySkipped =>
          ActivityExecutionValidator.validateSkipInput(
            actualQuantity: actualQuantity,
            quantityUnit: quantityUnit,
            actualDurationMinutes: actualDurationMinutes,
            note: note,
          ),
        _ => throw StateError('Unreachable status $correctedStatus'),
      },
    );
  }
}
