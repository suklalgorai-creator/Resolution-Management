import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_pause_record.dart';
import '../../domain/repositories/habit_repository.dart';
import '../datasources/habit_local_datasource.dart';
import '../mappers/habit_mappers.dart';

/// Drift/SQLite implementation of [HabitRepository].
class DriftHabitRepository implements HabitRepository {
  const DriftHabitRepository(this._localDataSource);

  final HabitLocalDataSource _localDataSource;

  @override
  Stream<List<Habit>> watchByStatuses(Set<HabitStatus> statuses) {
    if (statuses.isEmpty) return Stream.value(const []);
    final keys = statuses.map((s) => s.storageKey).toSet();
    return _localDataSource
        .watchByStatuses(keys)
        .map((rows) => rows.map((r) => r.toDomain()).toList(growable: false));
  }

  @override
  Future<List<Habit>> getActiveHabits() async {
    final rows = await _localDataSource.getActiveHabits();
    return rows.map((r) => r.toDomain()).toList(growable: false);
  }

  @override
  Future<Habit?> getHabitById(String habitId) async {
    final row = await _localDataSource.getHabitById(habitId);
    return row?.toDomain();
  }

  @override
  Future<void> saveHabit(Habit habit) {
    if (habit.title.trim().isEmpty || habit.title.trim().length > 120) {
      throw const DomainValidationException(
        'Habit title must be between 1 and 120 non-whitespace characters.',
      );
    }
    return _localDataSource.upsertHabit(habit.toCompanion());
  }

  @override
  Future<void> applyPause({
    required Habit habit,
    required HabitPauseRecord pauseRecord,
  }) {
    return _localDataSource.applyPause(
      habit: habit.toCompanion(),
      pauseRecord: pauseRecord.toCompanion(),
    );
  }

  @override
  Future<void> applyResume({
    required Habit habit,
    required HabitPauseRecord closedPause,
  }) {
    return _localDataSource.applyResume(
      habit: habit.toCompanion(),
      closedPause: closedPause.toCompanion(),
    );
  }

  @override
  Future<void> updateStatus({
    required Habit habit,
    HabitPauseRecord? closedPause,
  }) {
    return _localDataSource.updateStatus(
      habit: habit.toCompanion(),
      closedPause: closedPause?.toCompanion(),
    );
  }

  @override
  Future<List<HabitPauseRecord>> getPauseHistory(String habitId) async {
    final rows = await _localDataSource.getPauseHistory(habitId);
    return rows.map((r) => r.toDomain()).toList(growable: false);
  }

  @override
  Future<HabitPauseRecord?> getOpenPause(String habitId) async {
    final row = await _localDataSource.getOpenPause(habitId);
    return row?.toDomain();
  }
}
