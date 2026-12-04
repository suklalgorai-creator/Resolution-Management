import '../entities/activity_execution_result.dart';
import '../enums/activity_source_type.dart';
import '../enums/daily_task_status.dart';
import '../policies/activity_execution_validator.dart';
import 'task_transition_executor.dart';

/// Records an intentional skip (`intentionally_skipped`), preserving distinction
/// from `missed` and zeroing any prior target attribution atomically.
final class SkipDailyTask {
  const SkipDailyTask(this._executor);

  final TaskTransitionExecutor _executor;

  Future<TaskExecutionResult> call({
    required String taskId,
    String? note,
    ActivitySourceType? expectedSourceType,
    String? expectedSourceId,
    DailyTaskStatus? expectedCurrentStatus,
  }) {
    return _executor.transition(
      taskId: taskId,
      targetStatus: DailyTaskStatus.intentionallySkipped,
      expectedSourceType: expectedSourceType,
      expectedSourceId: expectedSourceId,
      expectedCurrentStatus: expectedCurrentStatus,
      resolvePayload: (_) =>
          ActivityExecutionValidator.validateSkipInput(note: note),
    );
  }
}
