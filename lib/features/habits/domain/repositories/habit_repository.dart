import '../entities/habit.dart';
import '../entities/habit_pause_record.dart';
import '../entities/habit_rollover_snapshot.dart';

/// Persistence contract for independent Habit domain foundation.
abstract interface class HabitRepository {
  Stream<List<Habit>> watchByStatuses(Set<HabitStatus> statuses);

  Future<List<Habit>> getByStatuses(Set<HabitStatus> statuses);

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

  /// Bulk pause-history lookup preventing N+1 queries during task generation.
  Future<Map<String, List<HabitPauseRecord>>> getPauseHistoryForHabits(
    Set<String> habitIds,
  );

  /// Executes [action] inside a single atomic database transaction.
  /// Nested calls on the same database share the active Drift transaction zone.
  Future<T> runInTransaction<T>(Future<T> Function() action);

  /// Bulk rollover-eligibility lookup omitting deleted-row filters so callers
  /// distinguish absent rows from persisted soft-deleted rows (`deletedAt != null`).
  Future<Map<String, HabitRolloverSnapshot>> getRolloverSnapshotsByIds(
    Set<String> habitIds,
  );

  Future<HabitPauseRecord?> getOpenPause(String habitId);
}
