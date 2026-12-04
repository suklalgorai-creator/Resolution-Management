import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/core/utils/weekday_mask.dart';
import 'package:resolution_assistant/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart';
import 'package:resolution_assistant/features/daily_accountability/data/repositories/drift_daily_accountability_repository.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/repositories/daily_accountability_repository.dart';
import 'package:resolution_assistant/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:resolution_assistant/features/habits/data/repositories/drift_habit_repository.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit_pause_record.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

Habit _buildHabit({
  required String id,
  HabitStatus status = HabitStatus.active,
}) {
  return Habit(
    id: id,
    title: 'Morning Stretch',
    category: HabitCategory.healthFitness,
    status: status,
    startDate: const LocalDate(2026, 6, 1),
    recurrenceType: HabitRecurrenceType.daily,
    selectedDaysMask: WeekdayMask.allDays,
    timezone: 'Asia/Kolkata',
    createdAtUtcMillis: 1000,
    updatedAtUtcMillis: 1000,
  );
}

DailyTask _buildTask({
  required String id,
  required String habitId,
  required LocalDate localDate,
  String titleSnapshot = 'Morning Stretch',
  int utcMillis = 1000,
}) {
  return DailyTask(
    id: id,
    sourceType: ActivitySourceType.habit,
    sourceId: habitId,
    localDate: localDate,
    slotIndex: 0,
    titleSnapshot: titleSnapshot,
    status: DailyTaskStatus.notStarted,
    timezone: 'Asia/Kolkata',
    createdAtUtcMillis: utcMillis,
    updatedAtUtcMillis: utcMillis,
  );
}

void main() {
  late AppDatabase db;
  late DriftHabitRepository habitRepo;
  late DriftDailyAccountabilityRepository dailyRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    habitRepo = DriftHabitRepository(HabitLocalDataSource(db));
    dailyRepo = DriftDailyAccountabilityRepository(
      DailyAccountabilityLocalDataSource(db),
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('Phase 5.4 Batch 1.1 — Nested SAVEPOINT and mutation guards', () {
    test(
      'nested reconcileAndPersistTasks SAVEPOINT rolls back Habit and DailyTask writes on inner or outer error',
      () async {
        final active = _buildHabit(id: 'hab-sp-1');
        await habitRepo.saveHabit(active);
        const openPause = HabitPauseRecord(
          id: 'hp-sp-open',
          habitId: 'hab-sp-1',
          pausedAtUtcMillis: 2000,
          pausedLocalDate: LocalDate(2026, 6, 10),
        );
        await habitRepo.applyPause(
          habit: active.copyWith(
            status: HabitStatus.paused,
            updatedAtUtcMillis: 2000,
          ),
          pauseRecord: openPause,
        );
        await dailyRepo.saveOrUpdateTask(
          _buildTask(
            id: 'dt-sp-obsolete',
            habitId: 'hab-sp-1',
            localDate: const LocalDate(2026, 6, 16),
          ),
        );

        final closedPause = openPause.close(
          resumedAtUtcMillis: 3000,
          resumedLocalDate: const LocalDate(2026, 6, 15),
        );

        // Inner failure inside nested reconcileAndPersistTasks rolls back
        // both obsolete cancellation and outer applyResume writes.
        await expectLater(
          habitRepo.runInTransaction(() async {
            await habitRepo.applyResume(
              habit: active.copyWith(
                status: HabitStatus.active,
                updatedAtUtcMillis: 3000,
              ),
              closedPause: closedPause,
            );
            await dailyRepo.reconcileAndPersistTasks(
              reconciliations: [
                SourceReconciliationScope(
                  sourceType: ActivitySourceType.habit,
                  sourceId: 'hab-sp-1',
                  fromDate: const LocalDate(2026, 6, 15),
                  toDateInclusive: const LocalDate(2026, 6, 17),
                  validSlots: {(const LocalDate(2026, 6, 15), 0)},
                ),
              ],
              tasksToEnsure: [
                // Colliding PK after dt-sp-obsolete cancellation triggers SqliteException
                // inside reconcileAndPersistTasks's nested _db.transaction SAVEPOINT.
                _buildTask(
                  id: 'dt-sp-obsolete',
                  habitId: 'hab-sp-1',
                  localDate: const LocalDate(2026, 6, 15),
                  utcMillis: 3000,
                ),
              ],
              nowUtcMillis: 3000,
            );
          }),
          throwsA(isA<SqliteException>()),
        );

        expect(
          (await habitRepo.getHabitById('hab-sp-1'))?.status,
          HabitStatus.paused,
        );
        expect((await habitRepo.getOpenPause('hab-sp-1'))?.id, 'hp-sp-open');
        expect(await dailyRepo.getTaskById('dt-sp-obsolete'), isNotNull);

        // Post-reconcile outer failure rolls back nested SAVEPOINT commit too.
        await expectLater(
          habitRepo.runInTransaction(() async {
            await habitRepo.applyResume(
              habit: active.copyWith(
                status: HabitStatus.active,
                updatedAtUtcMillis: 4000,
              ),
              closedPause: closedPause,
            );
            await dailyRepo.reconcileAndPersistTasks(
              reconciliations: [
                SourceReconciliationScope(
                  sourceType: ActivitySourceType.habit,
                  sourceId: 'hab-sp-1',
                  fromDate: const LocalDate(2026, 6, 15),
                  toDateInclusive: const LocalDate(2026, 6, 17),
                  validSlots: {(const LocalDate(2026, 6, 17), 0)},
                ),
              ],
              tasksToEnsure: [
                _buildTask(
                  id: 'dt-sp-new',
                  habitId: 'hab-sp-1',
                  localDate: const LocalDate(2026, 6, 17),
                  utcMillis: 4000,
                ),
              ],
              nowUtcMillis: 4000,
            );
            throw StateError('Simulated outer failure after nested SAVEPOINT');
          }),
          throwsA(isA<StateError>()),
        );

        expect(
          (await habitRepo.getHabitById('hab-sp-1'))?.status,
          HabitStatus.paused,
        );
        expect((await habitRepo.getOpenPause('hab-sp-1'))?.id, 'hp-sp-open');
        expect(await dailyRepo.getTaskById('dt-sp-obsolete'), isNotNull);
        expect(await dailyRepo.getTaskById('dt-sp-new'), isNull);

        // Clean execution commits all writes atomically.
        final result = await habitRepo.runInTransaction(() async {
          await habitRepo.applyResume(
            habit: active.copyWith(
              status: HabitStatus.active,
              updatedAtUtcMillis: 5000,
            ),
            closedPause: closedPause,
          );
          return dailyRepo.reconcileAndPersistTasks(
            reconciliations: [
              SourceReconciliationScope(
                sourceType: ActivitySourceType.habit,
                sourceId: 'hab-sp-1',
                fromDate: const LocalDate(2026, 6, 15),
                toDateInclusive: const LocalDate(2026, 6, 17),
                validSlots: {(const LocalDate(2026, 6, 17), 0)},
              ),
            ],
            tasksToEnsure: [
              _buildTask(
                id: 'dt-sp-new',
                habitId: 'hab-sp-1',
                localDate: const LocalDate(2026, 6, 17),
                utcMillis: 5000,
              ),
            ],
            nowUtcMillis: 5000,
          );
        });

        expect(result.cancelledObsoleteCount, 1);
        expect(result.syncResult.insertedCount, 1);
        expect(
          (await habitRepo.getHabitById('hab-sp-1'))?.status,
          HabitStatus.active,
        );
        expect(await habitRepo.getOpenPause('hab-sp-1'), isNull);
        expect(await dailyRepo.getTaskById('dt-sp-obsolete'), isNull);
        expect(await dailyRepo.getTaskById('dt-sp-new'), isNotNull);
      },
    );

    test(
      'soft-delete guard preserves existing open pause row on failed applyResume and updateStatus',
      () async {
        final habit = _buildHabit(id: 'hab-del-open-pause');
        await habitRepo.saveHabit(habit);
        const existingOpenPause = HabitPauseRecord(
          id: 'hp-existing-open',
          habitId: 'hab-del-open-pause',
          pausedAtUtcMillis: 2000,
          pausedLocalDate: LocalDate(2026, 6, 10),
        );
        await habitRepo.applyPause(
          habit: habit.copyWith(
            status: HabitStatus.paused,
            updatedAtUtcMillis: 2000,
          ),
          pauseRecord: existingOpenPause,
        );
        await (db.update(db.habits)
              ..where((t) => t.id.equals('hab-del-open-pause')))
            .write(const HabitsCompanion(deletedAt: Value(5000)));

        final closedAttempt = existingOpenPause.close(
          resumedAtUtcMillis: 6000,
          resumedLocalDate: const LocalDate(2026, 6, 15),
        );

        await expectLater(
          habitRepo.applyResume(
            habit: habit.copyWith(
              status: HabitStatus.active,
              updatedAtUtcMillis: 6000,
            ),
            closedPause: closedAttempt,
          ),
          throwsA(isA<ResolutionNotFoundException>()),
        );
        await expectLater(
          habitRepo.updateStatus(
            habit: habit.copyWith(
              status: HabitStatus.archived,
              preArchiveStatus: HabitStatus.paused,
              archivedAtUtcMillis: 6000,
              archivedLocalDate: const LocalDate(2026, 6, 15),
              updatedAtUtcMillis: 6000,
            ),
            closedPause: closedAttempt,
          ),
          throwsA(isA<ResolutionNotFoundException>()),
        );

        expect(await habitRepo.getHabitById('hab-del-open-pause'), isNull);
        final openAfterFailure = await habitRepo.getOpenPause(
          'hab-del-open-pause',
        );
        expect(openAfterFailure?.id, 'hp-existing-open');
        expect(openAfterFailure?.isCurrentlyPaused, isTrue);
        final history = await habitRepo.getPauseHistory('hab-del-open-pause');
        expect(history.length, 1);
        expect(history.single.resumedAtUtcMillis, isNull);
      },
    );

    test(
      'rejects applyPause, applyResume, and updateStatus for never-created missing Habit IDs',
      () async {
        final missing = _buildHabit(id: 'hab-never-inserted');

        await expectLater(
          habitRepo.applyPause(
            habit: missing.copyWith(
              status: HabitStatus.paused,
              updatedAtUtcMillis: 2000,
            ),
            pauseRecord: const HabitPauseRecord(
              id: 'hp-missing',
              habitId: 'hab-never-inserted',
              pausedAtUtcMillis: 2000,
              pausedLocalDate: LocalDate(2026, 6, 10),
            ),
          ),
          throwsA(isA<ResolutionNotFoundException>()),
        );
        await expectLater(
          habitRepo.applyResume(
            habit: missing.copyWith(
              status: HabitStatus.active,
              updatedAtUtcMillis: 3000,
            ),
            closedPause: const HabitPauseRecord(
              id: 'hp-missing-closed',
              habitId: 'hab-never-inserted',
              pausedAtUtcMillis: 2000,
              pausedLocalDate: LocalDate(2026, 6, 10),
              resumedAtUtcMillis: 3000,
              resumedLocalDate: LocalDate(2026, 6, 12),
            ),
          ),
          throwsA(isA<ResolutionNotFoundException>()),
        );
        await expectLater(
          habitRepo.updateStatus(
            habit: missing.copyWith(
              status: HabitStatus.archived,
              preArchiveStatus: HabitStatus.active,
              archivedAtUtcMillis: 4000,
              archivedLocalDate: const LocalDate(2026, 6, 15),
              updatedAtUtcMillis: 4000,
            ),
          ),
          throwsA(isA<ResolutionNotFoundException>()),
        );

        expect(await habitRepo.getHabitById('hab-never-inserted'), isNull);
        expect(await habitRepo.getPauseHistory('hab-never-inserted'), isEmpty);
      },
    );
  });
}
