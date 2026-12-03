import '../entities/habit.dart';
import '../entities/habit_pause_record.dart';

/// Persistence contract for independent Habit domain foundation.
abstract interface class HabitRepository {
  Stream<List<Habit>> watchByStatuses(Set<HabitStatus> statuses);

  Future<List<Habit>> getActiveHabits();

  Future<Habit?> getHabitById(String habitId);

  Future<void> saveHabit(Habit habit);

  Future<void> applyPause({
    required Habit habit,
    required HabitPauseRecord pauseRecord,
  });

  Future<void> applyResume({
    required Habit habit,
    required HabitPauseRecord closedPause,
  });

  Future<void> updateStatus({
    required Habit habit,
    HabitPauseRecord? closedPause,
  });

  Future<List<HabitPauseRecord>> getPauseHistory(String habitId);

  Future<HabitPauseRecord?> getOpenPause(String habitId);
}
