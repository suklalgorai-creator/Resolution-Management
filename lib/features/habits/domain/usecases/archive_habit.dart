import '../../../../core/utils/clock.dart';
import '../entities/habit.dart';
import '../entities/habit_lifecycle_result.dart';
import '../entities/habit_pause_record.dart';
import '../policies/habit_lifecycle_policy.dart';
import '../ports/habit_schedule_sync_port.dart';
import '../repositories/habit_repository.dart';
import 'habit_lifecycle_tx_helper.dart';

final class ArchiveHabitCommand {
  const ArchiveHabitCommand({required this.habitId, this.idempotent = false});

  final String habitId;
  final bool idempotent;
}

/// Archives an `active` or `paused` [Habit], persisting exact
/// `archivedLocalDate` (`v4`), closing any open pause monotonically, and
/// soft-cancelling unfinished future tasks (`>= today`) atomically.
final class ArchiveHabit {
  ArchiveHabit({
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

  Future<HabitLifecycleResult> call(ArchiveHabitCommand command) {
    return _txHelper.runSerializedTransaction((today, nowUtcMillis) async {
      final habit = await _txHelper.requireHabit(command.habitId);

      if (habit.status == HabitStatus.archived) {
        if (!command.idempotent) {
          HabitLifecyclePolicy.assertTransitionAllowed(
            from: habit.status,
            to: HabitStatus.archived,
          );
        }
        final cancelled = await _scheduleSyncPort.cancelFutureTasks(
          habitId: habit.id,
          fromDate: today,
          nowUtcMillis: nowUtcMillis,
        );
        return HabitLifecycleResult(
          habit: habit,
          cancelledTaskCount: cancelled,
          wasIdempotentNoOp: true,
        );
      }

      HabitLifecyclePolicy.assertTransitionAllowed(
        from: habit.status,
        to: HabitStatus.archived,
      );

      final openPause = await _habitRepository.getOpenPause(habit.id);
      final HabitPauseRecord? closedPause;
      final int effectiveUtcMillis;
      if (openPause != null) {
        final clamped = HabitLifecycleTxHelper.closePauseClamped(
          openPause,
          today: today,
          nowUtcMillis: nowUtcMillis,
        );
        closedPause = clamped.closedPause;
        effectiveUtcMillis = clamped.effectiveUtcMillis;
      } else {
        closedPause = null;
        effectiveUtcMillis = nowUtcMillis;
      }

      final archived = habit.copyWith(
        status: HabitStatus.archived,
        preArchiveStatus: habit.status,
        archivedAtUtcMillis: effectiveUtcMillis,
        archivedLocalDate: today,
        updatedAtUtcMillis: effectiveUtcMillis,
      );

      await _habitRepository.updateStatus(
        habit: archived,
        closedPause: closedPause,
      );

      final cancelled = await _scheduleSyncPort.cancelFutureTasks(
        habitId: habit.id,
        fromDate: today,
        nowUtcMillis: effectiveUtcMillis,
      );

      return HabitLifecycleResult(
        habit: archived,
        pauseRecord: closedPause,
        cancelledTaskCount: cancelled,
      );
    });
  }
}
