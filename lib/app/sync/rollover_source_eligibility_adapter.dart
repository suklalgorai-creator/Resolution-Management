import '../../core/utils/local_date.dart';
import '../../features/daily_accountability/domain/entities/daily_task.dart';
import '../../features/daily_accountability/domain/enums/activity_source_type.dart';
import '../../features/daily_accountability/domain/ports/rollover_source_eligibility_port.dart';
import '../../features/habits/domain/entities/habit.dart';
import '../../features/habits/domain/entities/habit_rollover_snapshot.dart';
import '../../features/habits/domain/repositories/habit_repository.dart';

/// Batch source-eligibility classifier protecting paused, archived, and
/// soft-deleted Habit tasks from incorrect `missed` rollover (`P2-2`, `F-2`,
/// Schema `v4`) while keeping absent test fixtures and Resolution tasks intact.
final class RolloverSourceEligibilityAdapter
    implements RolloverSourceEligibilityPort {
  const RolloverSourceEligibilityAdapter({
    required HabitRepository habitRepository,
  }) : _habitRepository = habitRepository;

  final HabitRepository _habitRepository;

  @override
  Future<Map<String, RolloverTaskEligibility>> classifyOverdueTasks(
    List<DailyTask> overdueTasks, {
    required LocalDate today,
  }) async {
    if (overdueTasks.isEmpty) return const {};

    final habitIds = overdueTasks
        .where((t) => t.sourceType == ActivitySourceType.habit)
        .map((t) => t.sourceId)
        .toSet();
    final snapshots = habitIds.isEmpty
        ? const <String, HabitRolloverSnapshot>{}
        : await _habitRepository.getRolloverSnapshotsByIds(habitIds);

    return {
      for (final task in overdueTasks)
        task.id: _classifySingle(task, snapshots, today: today),
    };
  }

  RolloverTaskEligibility _classifySingle(
    DailyTask task,
    Map<String, HabitRolloverSnapshot> snapshots, {
    required LocalDate today,
  }) {
    if (task.sourceType != ActivitySourceType.habit) {
      return RolloverTaskEligibility.markMissed;
    }

    final snapshot = snapshots[task.sourceId];
    if (snapshot == null) {
      // Absent orphan rows preserve backward compatibility with isolated fixtures.
      return RolloverTaskEligibility.markMissed;
    }
    if (snapshot.isDeleted) {
      return RolloverTaskEligibility.softCancel;
    }
    if (snapshot.pauseHistory.any(
      (pause) => pause.containsDate(task.localDate, today: today),
    )) {
      return RolloverTaskEligibility.softCancel;
    }
    if (snapshot.status == HabitStatus.archived) {
      final archivedLocalDate = snapshot.archivedLocalDate;
      if (archivedLocalDate == null) {
        // Safe legacy v3 fallback: never infer dates from archivedAtUtcMillis.
        return RolloverTaskEligibility.softCancel;
      }
      return task.localDate >= archivedLocalDate
          ? RolloverTaskEligibility.softCancel
          : RolloverTaskEligibility.markMissed;
    }

    return RolloverTaskEligibility.markMissed;
  }
}
