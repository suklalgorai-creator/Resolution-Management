import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/habit.dart';
import '../entities/habit_pause_record.dart';
import '../ports/habit_schedule_sync_port.dart';
import '../repositories/habit_repository.dart';

/// Closed pause result keeping timestamps monotonic after backward TZ travel.
typedef ClampedPauseClosure = ({
  HabitPauseRecord closedPause,
  int effectiveUtcMillis,
});

/// Shared serialized single-transaction execution helper for Habit lifecycle
/// use cases (`Phase 5.4`, `[F-1]`, `[F-10]`).
final class HabitLifecycleTxHelper {
  const HabitLifecycleTxHelper({
    required HabitRepository habitRepository,
    required HabitScheduleSyncPort scheduleSyncPort,
    required AppClock clock,
  }) : _habitRepository = habitRepository,
       _scheduleSyncPort = scheduleSyncPort,
       _clock = clock;

  final HabitRepository _habitRepository;
  final HabitScheduleSyncPort _scheduleSyncPort;
  final AppClock _clock;

  /// Enters `_serialized` once at the outer boundary before opening the Drift
  /// database transaction (`_serialized -> _db.transaction -> unserialized sync`).
  Future<T> runSerializedTransaction<T>(
    Future<T> Function(LocalDate today, int nowUtcMillis) action,
  ) {
    return _scheduleSyncPort.runSerializedMutation(() {
      return _habitRepository.runInTransaction(() {
        final today = _clock.todayLocal();
        final nowUtcMillis = _clock.nowUtc().millisecondsSinceEpoch;
        return action(today, nowUtcMillis);
      });
    });
  }

  /// Loads an active/non-deleted [Habit] inside the current transaction or
  /// throws [ResolutionNotFoundException].
  Future<Habit> requireHabit(String habitId) async {
    final habit = await _habitRepository.getHabitById(habitId);
    if (habit == null) {
      throw ResolutionNotFoundException('Habit "$habitId" not found.');
    }
    return habit;
  }

  /// Closes [openPause] monotonically so backward device clock or timezone
  /// travel cannot violate `HabitValidator` or SQLite `CHECK` constraints.
  static ClampedPauseClosure closePauseClamped(
    HabitPauseRecord openPause, {
    required LocalDate today,
    required int nowUtcMillis,
  }) {
    final safeResumedAt = nowUtcMillis < openPause.pausedAtUtcMillis
        ? openPause.pausedAtUtcMillis
        : nowUtcMillis;
    final safeResumedLocalDate = today < openPause.pausedLocalDate
        ? openPause.pausedLocalDate
        : today;
    return (
      closedPause: openPause.close(
        resumedAtUtcMillis: safeResumedAt,
        resumedLocalDate: safeResumedLocalDate,
      ),
      effectiveUtcMillis: safeResumedAt,
    );
  }

  /// Trims optional pause reasons and maps blank input to `null`.
  static String? normalizeReason(String? reason) {
    if (reason == null) return null;
    final trimmed = reason.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
