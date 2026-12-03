import '../../../../core/utils/local_date.dart';
import '../entities/habit.dart';
import '../entities/habit_pause_record.dart';

/// Pure evaluator determining whether a [Habit] is eligible on a local date.
final class HabitRecurrenceEvaluator {
  const HabitRecurrenceEvaluator();

  bool isEligibleOn({
    required Habit habit,
    required List<HabitPauseRecord> pauseHistory,
    required LocalDate date,
    required LocalDate today,
  }) {
    if (habit.status != HabitStatus.active) return false;
    if (pauseHistory.any((p) => p.containsDate(date, today: today))) {
      return false;
    }
    return habit.matchesRecurrenceOn(date);
  }
}
