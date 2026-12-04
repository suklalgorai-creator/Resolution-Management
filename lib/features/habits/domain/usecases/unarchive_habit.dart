import '../../../../core/utils/clock.dart';
import '../entities/habit.dart';
import '../entities/habit_lifecycle_result.dart';
import '../policies/habit_lifecycle_policy.dart';
import '../ports/habit_schedule_sync_port.dart';
import '../repositories/habit_repository.dart';
import 'habit_lifecycle_tx_helper.dart';

final class UnarchiveHabitCommand {
  const UnarchiveHabitCommand({required this.habitId});

  final String habitId;
}

/// Restores an `archived` [Habit] to `paused` without fabricating a synthetic
/// `HabitPauseRecord`, clearing archive markers atomically (`v4`, `[F-3]`), and
/// leaving task reactivation to an explicit [ResumeHabit] call.
final class UnarchiveHabit {
  UnarchiveHabit({
    required HabitRepository habitRepository,
    required HabitScheduleSyncPort scheduleSyncPort,
    required AppClock clock,
  }) : _habitRepository = habitRepository,
       _scheduleSyncPort = scheduleSyncPort,
       _txHelper = HabitLifecycleTxHelper(
         habitRepository: habitRepository,
         scheduleSyncPort: scheduleSyncPort,
         clock: clock,
       );

  final HabitRepository _habitRepository;
  final HabitScheduleSyncPort _scheduleSyncPort;
  final HabitLifecycleTxHelper _txHelper;

  Future<HabitLifecycleResult> call(UnarchiveHabitCommand command) {
    return _txHelper.runSerializedTransaction((today, nowUtcMillis) async {
      final habit = await _txHelper.requireHabit(command.habitId);

      // Strictly require HabitStatus.archived so a normal paused Habit is never
      // mistaken for an unarchive operation (`[F-3]`).
      HabitLifecyclePolicy.assertTransitionAllowed(
        from: habit.status,
        to: HabitStatus.paused,
      );

      final restored = habit.copyWith(
        status: HabitStatus.paused,
        preArchiveStatus: null,
        archivedAtUtcMillis: null,
        archivedLocalDate: null,
        updatedAtUtcMillis: nowUtcMillis,
      );

      await _habitRepository.updateStatus(habit: restored, closedPause: null);

      final cancelled = await _scheduleSyncPort.cancelFutureTasks(
        habitId: habit.id,
        fromDate: today,
        nowUtcMillis: nowUtcMillis,
      );

      return HabitLifecycleResult(
        habit: restored,
        cancelledTaskCount: cancelled,
        generatedTaskCount: 0,
      );
    });
  }
}
