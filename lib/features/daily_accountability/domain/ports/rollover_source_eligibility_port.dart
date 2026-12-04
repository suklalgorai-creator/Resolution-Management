import '../../../../core/utils/local_date.dart';
import '../entities/daily_task.dart';

/// Per-task overdue classification decided inside rollover transactions (`P2-2`).
enum RolloverTaskEligibility { markMissed, softCancel }

/// Batch source-eligibility port consulted by [RolloverMissedTasks] inside its
/// active transaction lock so paused, soft-deleted, or archived Habit tasks are
/// never rolled over to `missed`.
abstract interface class RolloverSourceEligibilityPort {
  Future<Map<String, RolloverTaskEligibility>> classifyOverdueTasks(
    List<DailyTask> overdueTasks, {
    required LocalDate today,
  });
}

/// Default pass-through eligibility port when source filtering is not injected.
final class NoopRolloverSourceEligibilityPort
    implements RolloverSourceEligibilityPort {
  const NoopRolloverSourceEligibilityPort();

  @override
  Future<Map<String, RolloverTaskEligibility>> classifyOverdueTasks(
    List<DailyTask> overdueTasks, {
    required LocalDate today,
  }) async => {
    for (final task in overdueTasks)
      task.id: RolloverTaskEligibility.markMissed,
  };
}
