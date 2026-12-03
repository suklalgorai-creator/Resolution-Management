import '../../../../core/utils/local_date.dart';

/// Recorded pause/resume window for an independent [Habit].
final class HabitPauseRecord {
  const HabitPauseRecord({
    required this.id,
    required this.habitId,
    required this.pausedAtUtcMillis,
    required this.pausedLocalDate,
    this.resumedAtUtcMillis,
    this.resumedLocalDate,
    this.reason,
  });

  final String id;
  final String habitId;
  final int pausedAtUtcMillis;
  final LocalDate pausedLocalDate;
  final int? resumedAtUtcMillis;
  final LocalDate? resumedLocalDate;
  final String? reason;

  bool get isCurrentlyPaused => resumedAtUtcMillis == null;

  /// Half-open `[pausedLocalDate, resumedLocalDate)` when resumed;
  /// closed `[pausedLocalDate, today]` while currently paused.
  bool containsDate(LocalDate date, {required LocalDate today}) {
    if (date < pausedLocalDate) return false;
    if (resumedLocalDate != null) {
      return date < resumedLocalDate!;
    }
    return date <= today;
  }

  HabitPauseRecord close({
    required int resumedAtUtcMillis,
    required LocalDate resumedLocalDate,
  }) {
    return HabitPauseRecord(
      id: id,
      habitId: habitId,
      pausedAtUtcMillis: pausedAtUtcMillis,
      pausedLocalDate: pausedLocalDate,
      resumedAtUtcMillis: resumedAtUtcMillis,
      resumedLocalDate: resumedLocalDate,
      reason: reason,
    );
  }
}
