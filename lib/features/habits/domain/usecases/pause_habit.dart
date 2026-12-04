import '../../../../core/utils/clock.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/habit.dart';
import '../entities/habit_lifecycle_result.dart';
import '../entities/habit_pause_record.dart';
import '../policies/habit_lifecycle_policy.dart';
import '../ports/habit_schedule_sync_port.dart';
import '../repositories/habit_repository.dart';
import 'habit_lifecycle_tx_helper.dart';

final class PauseHabitCommand {
  const PauseHabitCommand({
    required this.habitId,
    this.reason,
    this.idempotent = false,
  });

  final String habitId;
  final String? reason;
  final bool idempotent;
}

/// Pauses an `active` [Habit], records an open [HabitPauseRecord], and
/// soft-cancels unfinished future tasks (`>= today`) in one atomic transaction.
final class PauseHabit {
  PauseHabit({
    required HabitRepository habitRepository,
    required HabitScheduleSyncPort scheduleSyncPort,
    required AppClock clock,
    required String Function() idGenerator,
  }) : _habitRepository = habitRepository,
       _scheduleSyncPort = scheduleSyncPort,
       _idGenerator = idGenerator,
       _txHelper = HabitLifecycleTxHelper(
         habitRepository: habitRepository,
         scheduleSyncPort: scheduleSyncPort,
         clock: clock,
       );

  final HabitRepository _habitRepository;
  final HabitScheduleSyncPort _scheduleSyncPort;
  final String Function() _idGenerator;
  final HabitLifecycleTxHelper _txHelper;

  Future<HabitLifecycleResult> call(PauseHabitCommand command) {
    return _txHelper.runSerializedTransaction((today, nowUtcMillis) async {
      final habit = await _txHelper.requireHabit(command.habitId);

      if (habit.status == HabitStatus.paused && command.idempotent) {
        final openPause = await _habitRepository.getOpenPause(habit.id);
        final cancelled = await _scheduleSyncPort.cancelFutureTasks(
          habitId: habit.id,
          fromDate: today,
          nowUtcMillis: nowUtcMillis,
        );
        return HabitLifecycleResult(
          habit: habit,
          pauseRecord: openPause,
          cancelledTaskCount: cancelled,
          wasIdempotentNoOp: true,
        );
      }

      HabitLifecyclePolicy.assertTransitionAllowed(
        from: habit.status,
        to: HabitStatus.paused,
      );

      final existingOpen = await _habitRepository.getOpenPause(habit.id);
      if (existingOpen != null) {
        throw const DomainValidationException(
          'Habit already has an open pause record.',
        );
      }

      final pauseRecord = HabitPauseRecord(
        id: _idGenerator(),
        habitId: habit.id,
        pausedAtUtcMillis: nowUtcMillis,
        pausedLocalDate: today,
        reason: HabitLifecycleTxHelper.normalizeReason(command.reason),
      );

      final updated = habit.copyWith(
        status: HabitStatus.paused,
        updatedAtUtcMillis: nowUtcMillis,
      );

      await _habitRepository.applyPause(
        habit: updated,
        pauseRecord: pauseRecord,
      );

      final cancelled = await _scheduleSyncPort.cancelFutureTasks(
        habitId: habit.id,
        fromDate: today,
        nowUtcMillis: nowUtcMillis,
      );

      return HabitLifecycleResult(
        habit: updated,
        pauseRecord: pauseRecord,
        cancelledTaskCount: cancelled,
      );
    });
  }
}
