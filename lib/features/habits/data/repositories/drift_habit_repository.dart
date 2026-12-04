import '../../../../core/utils/local_date.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_pause_record.dart';
import '../../domain/entities/habit_rollover_snapshot.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../domain/validators/habit_validator.dart';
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
  Future<List<Habit>> getByStatuses(Set<HabitStatus> statuses) async {
    if (statuses.isEmpty) return const [];
    final keys = statuses.map((s) => s.storageKey).toSet();
    final rows = await _localDataSource.getByStatuses(keys);
    return rows.map((r) => r.toDomain()).toList(growable: false);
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
    HabitValidator.validateHabit(habit);
    return _localDataSource.upsertHabit(habit.toCompanion());
  }

  @override
  Future<void> applyPause({
    required Habit habit,
    required HabitPauseRecord pauseRecord,
  }) {
    HabitValidator.validateHabit(habit);
    HabitValidator.validatePauseRecord(pauseRecord);
    if (habit.status != HabitStatus.paused) {
      throw const DomainValidationException(
        'applyPause requires habit status to be paused.',
      );
    }
    if (pauseRecord.habitId != habit.id || !pauseRecord.isCurrentlyPaused) {
      throw const DomainValidationException(
        'applyPause requires an open pauseRecord matching habit.id.',
      );
    }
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
    HabitValidator.validateHabit(habit);
    HabitValidator.validatePauseRecord(closedPause);
    if (habit.status != HabitStatus.active) {
      throw const DomainValidationException(
        'applyResume requires habit status to be active.',
      );
    }
    if (closedPause.habitId != habit.id || closedPause.isCurrentlyPaused) {
      throw const DomainValidationException(
        'applyResume requires a closed pauseRecord matching habit.id.',
      );
    }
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
    HabitValidator.validateHabit(habit);
    if (closedPause != null) {
      HabitValidator.validatePauseRecord(closedPause);
      if (closedPause.habitId != habit.id || closedPause.isCurrentlyPaused) {
        throw const DomainValidationException(
          'updateStatus closedPause must match habit.id and be closed.',
        );
      }
    }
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
  Future<Map<String, List<HabitPauseRecord>>> getPauseHistoryForHabits(
    Set<String> habitIds,
  ) async {
    if (habitIds.isEmpty) return const {};
    final rows = await _localDataSource.getPauseHistoryForHabits(habitIds);
    final grouped = <String, List<HabitPauseRecord>>{
      for (final id in habitIds) id: <HabitPauseRecord>[],
    };
    for (final row in rows) {
      grouped
          .putIfAbsent(row.habitId, () => <HabitPauseRecord>[])
          .add(row.toDomain());
    }
    return {
      for (final entry in grouped.entries)
        entry.key: List<HabitPauseRecord>.unmodifiable(entry.value),
    };
  }

  @override
  Future<T> runInTransaction<T>(Future<T> Function() action) =>
      _localDataSource.runInTransaction(action);

  @override
  Future<Map<String, HabitRolloverSnapshot>> getRolloverSnapshotsByIds(
    Set<String> habitIds,
  ) async {
    if (habitIds.isEmpty) return const {};
    final rows = await _localDataSource.getHabitsIncludingDeletedByIds(
      habitIds,
    );
    if (rows.isEmpty) return const {};
    final pausesByHabit = await getPauseHistoryForHabits(
      rows.map((r) => r.id).toSet(),
    );
    return {
      for (final row in rows)
        row.id: HabitRolloverSnapshot(
          habitId: row.id,
          status: HabitStatus.fromStorageKey(row.status),
          isDeleted: row.deletedAt != null,
          archivedAtUtcMillis: row.archivedAt,
          archivedLocalDate: row.archivedLocalDate == null
              ? null
              : LocalDate.parse(row.archivedLocalDate!),
          pauseHistory: pausesByHabit[row.id] ?? const <HabitPauseRecord>[],
        ),
    };
  }

  @override
  Future<HabitPauseRecord?> getOpenPause(String habitId) async {
    final row = await _localDataSource.getOpenPause(habitId);
    return row?.toDomain();
  }
}
