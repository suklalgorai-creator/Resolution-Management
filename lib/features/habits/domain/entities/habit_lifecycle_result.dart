import 'habit.dart';
import 'habit_pause_record.dart';

/// Counts returned when reconciling daily tasks inside a serialized Habit
/// lifecycle transaction.
final class HabitTaskSyncCounts {
  const HabitTaskSyncCounts({
    required this.cancelledCount,
    required this.generatedCount,
  });

  final int cancelledCount;
  final int generatedCount;
}

/// Result returned by Habit lifecycle workflows (`PauseHabit`, `ResumeHabit`,
/// `ArchiveHabit`, `UnarchiveHabit`).
final class HabitLifecycleResult {
  const HabitLifecycleResult({
    required this.habit,
    this.pauseRecord,
    this.cancelledTaskCount = 0,
    this.generatedTaskCount = 0,
    this.wasIdempotentNoOp = false,
  });

  final Habit habit;
  final HabitPauseRecord? pauseRecord;
  final int cancelledTaskCount;
  final int generatedTaskCount;
  final bool wasIdempotentNoOp;
}
