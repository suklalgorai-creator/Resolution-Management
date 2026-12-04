import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';

/// Encapsulates Drift queries and transactions for Habits persistence.
class HabitLocalDataSource {
  const HabitLocalDataSource(this._db);

  final AppDatabase _db;

  Future<T> runInTransaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  Stream<List<HabitRow>> watchByStatuses(Set<String> statusKeys) {
    return (_db.select(_db.habits)
          ..where((t) => t.deletedAt.isNull() & t.status.isIn(statusKeys))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Future<List<HabitRow>> getByStatuses(Set<String> statusKeys) {
    return (_db.select(_db.habits)
          ..where((t) => t.deletedAt.isNull() & t.status.isIn(statusKeys))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Future<List<HabitRow>> getActiveHabits() {
    return (_db.select(_db.habits)
          ..where((t) => t.deletedAt.isNull() & t.status.equals('active'))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Future<HabitRow?> getHabitById(String habitId) {
    return (_db.select(_db.habits)
          ..where((t) => t.id.equals(habitId) & t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  Future<List<HabitRow>> getHabitsIncludingDeletedByIds(Set<String> habitIds) {
    if (habitIds.isEmpty) return Future.value(const []);
    return (_db.select(_db.habits)..where((t) => t.id.isIn(habitIds))).get();
  }

  Future<void> upsertHabit(HabitsCompanion habit) {
    return _db.into(_db.habits).insertOnConflictUpdate(habit);
  }

  Future<void> _updateActiveHabitLifecycleRow(HabitsCompanion habit) async {
    final habitId = habit.id.value;
    final updatedRows = await (_db.update(
      _db.habits,
    )..where((t) => t.id.equals(habitId) & t.deletedAt.isNull())).write(habit);
    if (updatedRows != 1) {
      throw ResolutionNotFoundException(
        'Habit "$habitId" not found or has been deleted.',
      );
    }
  }

  Future<void> applyPause({
    required HabitsCompanion habit,
    required HabitPauseHistoryCompanion pauseRecord,
  }) {
    return _db.transaction(() async {
      await _updateActiveHabitLifecycleRow(habit);
      await _db.into(_db.habitPauseHistory).insert(pauseRecord);
    });
  }

  Future<void> applyResume({
    required HabitsCompanion habit,
    required HabitPauseHistoryCompanion closedPause,
  }) {
    return _db.transaction(() async {
      await _updateActiveHabitLifecycleRow(habit);
      await _db.into(_db.habitPauseHistory).insertOnConflictUpdate(closedPause);
    });
  }

  Future<void> updateStatus({
    required HabitsCompanion habit,
    HabitPauseHistoryCompanion? closedPause,
  }) {
    return _db.transaction(() async {
      await _updateActiveHabitLifecycleRow(habit);
      if (closedPause != null) {
        await _db
            .into(_db.habitPauseHistory)
            .insertOnConflictUpdate(closedPause);
      }
    });
  }

  Future<List<HabitPauseRow>> getPauseHistory(String habitId) {
    return (_db.select(_db.habitPauseHistory)
          ..where((t) => t.habitId.equals(habitId))
          ..orderBy([(t) => OrderingTerm.asc(t.pausedAt)]))
        .get();
  }

  Future<List<HabitPauseRow>> getPauseHistoryForHabits(Set<String> habitIds) {
    if (habitIds.isEmpty) return Future.value(const []);
    return (_db.select(_db.habitPauseHistory)
          ..where((t) => t.habitId.isIn(habitIds))
          ..orderBy([(t) => OrderingTerm.asc(t.pausedAt)]))
        .get();
  }

  Future<HabitPauseRow?> getOpenPause(String habitId) {
    return (_db.select(_db.habitPauseHistory)
          ..where((t) => t.habitId.equals(habitId) & t.resumedAt.isNull()))
        .getSingleOrNull();
  }
}
