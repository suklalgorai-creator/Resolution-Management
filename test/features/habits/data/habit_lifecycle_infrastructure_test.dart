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
import 'package:resolution_assistant/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:resolution_assistant/features/habits/data/repositories/drift_habit_repository.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit_lifecycle_result.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit_pause_record.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

Habit _buildHabit({
  required String id,
  HabitStatus status = HabitStatus.active,
  HabitStatus? preArchiveStatus,
  int? archivedAt,
  LocalDate? archivedLocalDate,
}) {
  return Habit(
    id: id,
    title: 'Daily Walk',
    category: HabitCategory.healthFitness,
    status: status,
    preArchiveStatus: preArchiveStatus,
    startDate: const LocalDate(2026, 6, 1),
    recurrenceType: HabitRecurrenceType.daily,
    selectedDaysMask: WeekdayMask.allDays,
    timezone: 'Asia/Kolkata',
    createdAtUtcMillis: 1000,
    updatedAtUtcMillis: 1000,
    archivedAtUtcMillis: archivedAt,
    archivedLocalDate: archivedLocalDate,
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

  group('Phase 5.4 Batch 1 — Habit lifecycle infrastructure', () {
    test(
      'runInTransaction propagates Drift zone across Habit and DailyTask writes and rolls back on error',
      () async {
        final active = _buildHabit(id: 'hab-tx-1');
        await habitRepo.saveHabit(active);
        await dailyRepo.saveOrUpdateTask(
          const DailyTask(
            id: 'dt-tx-1',
            sourceType: ActivitySourceType.habit,
            sourceId: 'hab-tx-1',
            localDate: LocalDate(2026, 6, 15),
            slotIndex: 0,
            titleSnapshot: 'Daily Walk',
            status: DailyTaskStatus.notStarted,
            timezone: 'Asia/Kolkata',
            createdAtUtcMillis: 1000,
            updatedAtUtcMillis: 1000,
          ),
        );

        // Simulated mid-transaction failure after Habit pause + DailyTask cancel
        // must roll back both tables atomically.
        await expectLater(
          habitRepo.runInTransaction(() async {
            await habitRepo.applyPause(
              habit: active.copyWith(
                status: HabitStatus.paused,
                updatedAtUtcMillis: 2000,
              ),
              pauseRecord: const HabitPauseRecord(
                id: 'hp-tx-1',
                habitId: 'hab-tx-1',
                pausedAtUtcMillis: 2000,
                pausedLocalDate: LocalDate(2026, 6, 15),
              ),
            );
            await dailyRepo.cancelUnfinishedFutureTasks(
              sourceType: ActivitySourceType.habit,
              sourceId: 'hab-tx-1',
              fromDate: const LocalDate(2026, 6, 15),
              nowUtcMillis: 2000,
            );
            throw StateError('Simulated post-cancel failure');
          }),
          throwsA(isA<StateError>()),
        );

        expect(
          (await habitRepo.getHabitById('hab-tx-1'))?.status,
          HabitStatus.active,
        );
        expect(await habitRepo.getOpenPause('hab-tx-1'), isNull);
        expect(await dailyRepo.getTaskById('dt-tx-1'), isNotNull);

        // Successful shared transaction commits both atomically.
        final cancelled = await habitRepo.runInTransaction(() async {
          await habitRepo.applyPause(
            habit: active.copyWith(
              status: HabitStatus.paused,
              updatedAtUtcMillis: 3000,
            ),
            pauseRecord: const HabitPauseRecord(
              id: 'hp-tx-2',
              habitId: 'hab-tx-1',
              pausedAtUtcMillis: 3000,
              pausedLocalDate: LocalDate(2026, 6, 15),
            ),
          );
          return dailyRepo.cancelUnfinishedFutureTasks(
            sourceType: ActivitySourceType.habit,
            sourceId: 'hab-tx-1',
            fromDate: const LocalDate(2026, 6, 15),
            nowUtcMillis: 3000,
          );
        });

        expect(cancelled, 1);
        expect(
          (await habitRepo.getHabitById('hab-tx-1'))?.status,
          HabitStatus.paused,
        );
        expect((await habitRepo.getOpenPause('hab-tx-1'))?.id, 'hp-tx-2');
        expect(await dailyRepo.getTaskById('dt-tx-1'), isNull);
      },
    );

    test(
      'rejects lifecycle mutations on missing or soft-deleted habits without resurrecting them',
      () async {
        final habit = _buildHabit(id: 'hab-soft-del');
        await habitRepo.saveHabit(habit);
        await (db.update(db.habits)..where((t) => t.id.equals('hab-soft-del')))
            .write(const HabitsCompanion(deletedAt: Value(9000)));

        await expectLater(
          habitRepo.applyPause(
            habit: habit.copyWith(
              status: HabitStatus.paused,
              updatedAtUtcMillis: 9500,
            ),
            pauseRecord: const HabitPauseRecord(
              id: 'hp-ghost',
              habitId: 'hab-soft-del',
              pausedAtUtcMillis: 9500,
              pausedLocalDate: LocalDate(2026, 6, 15),
            ),
          ),
          throwsA(isA<ResolutionNotFoundException>()),
        );
        await expectLater(
          habitRepo.applyResume(
            habit: habit.copyWith(
              status: HabitStatus.active,
              updatedAtUtcMillis: 9500,
            ),
            closedPause: const HabitPauseRecord(
              id: 'hp-ghost-closed',
              habitId: 'hab-soft-del',
              pausedAtUtcMillis: 1000,
              pausedLocalDate: LocalDate(2026, 6, 10),
              resumedAtUtcMillis: 9500,
              resumedLocalDate: LocalDate(2026, 6, 15),
            ),
          ),
          throwsA(isA<ResolutionNotFoundException>()),
        );
        await expectLater(
          habitRepo.updateStatus(
            habit: habit.copyWith(
              status: HabitStatus.archived,
              preArchiveStatus: HabitStatus.active,
              archivedAtUtcMillis: 9500,
              archivedLocalDate: const LocalDate(2026, 6, 15),
              updatedAtUtcMillis: 9500,
            ),
          ),
          throwsA(isA<ResolutionNotFoundException>()),
        );

        expect(await habitRepo.getHabitById('hab-soft-del'), isNull);
        expect(await habitRepo.getPauseHistory('hab-soft-del'), isEmpty);
      },
    );

    test(
      'getRolloverSnapshotsByIds omits absent rows and batches deleted, paused, legacy, and v4 archived snapshots',
      () async {
        expect(await habitRepo.getRolloverSnapshotsByIds(const {}), isEmpty);

        final activeWithClosedPause = _buildHabit(id: 'hab-active');
        await habitRepo.saveHabit(activeWithClosedPause);
        await habitRepo.applyPause(
          habit: activeWithClosedPause.copyWith(
            status: HabitStatus.paused,
            updatedAtUtcMillis: 2000,
          ),
          pauseRecord: const HabitPauseRecord(
            id: 'hp-closed',
            habitId: 'hab-active',
            pausedAtUtcMillis: 2000,
            pausedLocalDate: LocalDate(2026, 6, 5),
          ),
        );
        await habitRepo.applyResume(
          habit: activeWithClosedPause.copyWith(
            status: HabitStatus.active,
            updatedAtUtcMillis: 3000,
          ),
          closedPause: const HabitPauseRecord(
            id: 'hp-closed',
            habitId: 'hab-active',
            pausedAtUtcMillis: 2000,
            pausedLocalDate: LocalDate(2026, 6, 5),
            resumedAtUtcMillis: 3000,
            resumedLocalDate: LocalDate(2026, 6, 8),
          ),
        );

        await habitRepo.saveHabit(
          _buildHabit(
            id: 'hab-legacy-archived',
            status: HabitStatus.archived,
            preArchiveStatus: HabitStatus.active,
            archivedAt: 4000,
          ),
        );
        await habitRepo.saveHabit(
          _buildHabit(
            id: 'hab-v4-archived',
            status: HabitStatus.archived,
            preArchiveStatus: HabitStatus.paused,
            archivedAt: 5000,
            archivedLocalDate: const LocalDate(2026, 6, 12),
          ),
        );
        await habitRepo.saveHabit(_buildHabit(id: 'hab-deleted'));
        await (db.update(db.habits)..where((t) => t.id.equals('hab-deleted')))
            .write(const HabitsCompanion(deletedAt: Value(6000)));

        final snapshots = await habitRepo.getRolloverSnapshotsByIds({
          'hab-active',
          'hab-legacy-archived',
          'hab-v4-archived',
          'hab-deleted',
          'missing-orphan-fixture',
        });

        expect(snapshots.containsKey('missing-orphan-fixture'), isFalse);
        expect(snapshots['hab-active']?.status, HabitStatus.active);
        expect(snapshots['hab-active']?.isDeleted, isFalse);
        expect(snapshots['hab-active']?.pauseHistory.map((p) => p.id), const [
          'hp-closed',
        ]);

        expect(snapshots['hab-legacy-archived']?.status, HabitStatus.archived);
        expect(snapshots['hab-legacy-archived']?.archivedLocalDate, isNull);

        expect(
          snapshots['hab-v4-archived']?.archivedLocalDate,
          const LocalDate(2026, 6, 12),
        );
        expect(snapshots['hab-deleted']?.isDeleted, isTrue);

        // Result models retain explicit defaults.
        const counts = HabitTaskSyncCounts(
          cancelledCount: 2,
          generatedCount: 4,
        );
        final lifecycleResult = HabitLifecycleResult(
          habit: activeWithClosedPause,
          cancelledTaskCount: counts.cancelledCount,
          generatedTaskCount: counts.generatedCount,
        );
        expect(lifecycleResult.wasIdempotentNoOp, isFalse);
        expect(lifecycleResult.cancelledTaskCount, 2);
        expect(lifecycleResult.generatedTaskCount, 4);
      },
    );
  });
}
