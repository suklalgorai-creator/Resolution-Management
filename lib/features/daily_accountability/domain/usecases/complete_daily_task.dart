import '../entities/activity_execution_result.dart';
import '../enums/activity_source_type.dart';
import '../enums/daily_task_status.dart';
import '../policies/activity_execution_validator.dart';
import 'task_transition_executor.dart';

/// Marks a scheduled [DailyTask] as completed (or started via [startTask])
/// atomically with its [ActivityLog] and Resolution target progress.
///
/// Repeated calls with an identical outcome behave idempotently without creating
/// duplicate [ActivityLog] rows.
final class CompleteDailyTask {
  const CompleteDailyTask(this._executor);

  final TaskTransitionExecutor _executor;

  Future<TaskExecutionResult> call({
    required String taskId,
    ActivitySourceType? expectedSourceType,
    String? expectedSourceId,
    DailyTaskStatus? expectedCurrentStatus,
    double? actualQuantity,
    String? quantityUnit,
    int? actualDurationMinutes,
    String? note,
  }) {
    return _executor.transition(
      taskId: taskId,
      targetStatus: DailyTaskStatus.completed,
      expectedSourceType: expectedSourceType,
      expectedSourceId: expectedSourceId,
      expectedCurrentStatus: expectedCurrentStatus,
      resolvePayload: (task) =>
          ActivityExecutionValidator.validateCompletionInput(
            task,
            actualQuantity: actualQuantity,
            quantityUnit: quantityUnit,
            actualDurationMinutes: actualDurationMinutes,
            note: note,
          ),
    );
  }

  /// Moves a `notStarted` task to `inProgress` without writing an `ActivityLog`
  /// (per `DailyTaskLifecyclePolicy.requiresActivityLog`).
  Future<TaskExecutionResult> startTask({
    required String taskId,
    ActivitySourceType? expectedSourceType,
    String? expectedSourceId,
    DailyTaskStatus? expectedCurrentStatus,
  }) {
    return _executor.transition(
      taskId: taskId,
      targetStatus: DailyTaskStatus.inProgress,
      expectedSourceType: expectedSourceType,
      expectedSourceId: expectedSourceId,
      expectedCurrentStatus: expectedCurrentStatus,
    );
  }
}
