import '../../../../core/utils/clock.dart';
import '../entities/habit.dart';
import '../entities/habit_lifecycle_result.dart';
import '../entities/habit_pause_record.dart';
import '../policies/habit_lifecycle_policy.dart';
import '../ports/habit_schedule_sync_port.dart';
import '../repositories/habit_repository.dart';
import 'habit_lifecycle_tx_helper.dart';

final class ResumeHabitCommand {
  const ResumeHabitCommand({required this.habitId, this.idempotent = false});

  final String habitId;
  final bool idempotent;
}

/// Resumes a `paused` [Habit] back to `active`, closing any open pause record
/// cleanly or transitioning post-unarchive (`openPause == null`, `[F-3]`), then
/// reconciles forward tasks from `today` without backfilling paused dates.
final class ResumeHabit {
  ResumeHabit({
    required HabitRepository habitRepository,
    required HabitScheduleSyncPort scheduleSyncPort,
    required AppClock clock,
  }) : _habitRepository = habitRepository,
       _scheduleSyncPort = scheduleSyncPort,
       _clock = clock,
       _txHelper = HabitLifecycleTxHelper(
         habitRepository: habitRepository,
         scheduleSyncPort: scheduleSyncPort,
         clock: clock,
       );

  final HabitRepository _habitRepository;
  final HabitScheduleSyncPort _scheduleSyncPort;
  final AppClock _clock;
  final HabitLifecycleTxHelper _txHelper;

  Future<HabitLifecycleResult> call(ResumeHabitCommand command) {
    return _txHelper.runSerializedTransaction((today, nowUtcMillis) async {
      final habit = await _txHelper.requireHabit(command.habitId);

      if (habit.status == HabitStatus.active && command.idempotent) {
        final counts = await _scheduleSyncPort.syncHabitFromDate(
          habit: habit,
          fromDate: today,
          nowUtcMillis: nowUtcMillis,
        );
        return HabitLifecycleResult(
          habit: habit,
          cancelledTaskCount: counts.cancelledCount,
          generatedTaskCount: counts.generatedCount,
          wasIdempotentNoOp: true,
        );
      }

      HabitLifecyclePolicy.assertTransitionAllowed(
        from: habit.status,
        to: HabitStatus.active,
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

      final updated = habit.copyWith(
        status: HabitStatus.active,
        timezone: _clock.currentTimezoneName(),
        updatedAtUtcMillis: effectiveUtcMillis,
      );

      if (closedPause != null) {
        await _habitRepository.applyResume(
          habit: updated,
          closedPause: closedPause,
        );
      } else {
        await _habitRepository.updateStatus(habit: updated, closedPause: null);
      }

      final counts = await _scheduleSyncPort.syncHabitFromDate(
        habit: updated,
        fromDate: today,
        nowUtcMillis: effectiveUtcMillis,
      );

      return HabitLifecycleResult(
        habit: updated,
        pauseRecord: closedPause,
        cancelledTaskCount: counts.cancelledCount,
        generatedTaskCount: counts.generatedCount,
      );
    });
  }
}
