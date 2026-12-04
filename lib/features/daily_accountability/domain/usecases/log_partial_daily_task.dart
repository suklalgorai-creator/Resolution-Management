import '../entities/activity_execution_result.dart';
import '../enums/activity_source_type.dart';
import '../enums/daily_task_status.dart';
import '../policies/activity_execution_validator.dart';
import 'task_transition_executor.dart';

/// Records honest partial progress on a [DailyTask] using supported fields
/// (`actualQuantity`, `quantityUnit`, `actualDurationMinutes`, `note`).
final class LogPartialDailyTask {
  const LogPartialDailyTask(this._executor);

  final TaskTransitionExecutor _executor;

  Future<TaskExecutionResult> call({
    required String taskId,
    double? actualQuantity,
    String? quantityUnit,
    int? actualDurationMinutes,
    String? note,
    ActivitySourceType? expectedSourceType,
    String? expectedSourceId,
    DailyTaskStatus? expectedCurrentStatus,
  }) {
    return _executor.transition(
      taskId: taskId,
      targetStatus: DailyTaskStatus.partiallyCompleted,
      allowSameResolvedOutcomeAmendment: true,
      expectedSourceType: expectedSourceType,
      expectedSourceId: expectedSourceId,
      expectedCurrentStatus: expectedCurrentStatus,
      resolvePayload: (task) => ActivityExecutionValidator.validatePartialInput(
        task,
        actualQuantity: actualQuantity,
        quantityUnit: quantityUnit,
        actualDurationMinutes: actualDurationMinutes,
        note: note,
      ),
    );
  }
}
