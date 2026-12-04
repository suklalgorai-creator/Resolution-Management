import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/app/sync/rollover_source_eligibility_adapter.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/core/utils/weekday_mask.dart';
import 'package:resolution_assistant/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart';
import 'package:resolution_assistant/features/daily_accountability/data/repositories/drift_daily_accountability_repository.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/usecases/rollover_missed_tasks.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/usecases/task_transition_executor.dart';
import 'package:resolution_assistant/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:resolution_assistant/features/habits/data/repositories/drift_habit_repository.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit_pause_record.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';
import 'package:uuid/uuid.dart';

final class _FixedClock implements AppClock {
  _FixedClock(this.today);

  LocalDate today;

  @override
  DateTime nowUtc() => DateTime.utc(today.year, today.month, today.day, 9);

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

Habit _habit({
  required String id,
  HabitStatus status = HabitStatus.active,
  HabitStatus? preArchiveStatus,
  int? archivedAt,
  LocalDate? archivedLocalDate,
}) => Habit(
  id: id,
  title: 'Habit $id',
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

DailyTask _task({
  required String id,
  required String sourceId,
  required LocalDate localDate,
  ActivitySourceType sourceType = ActivitySourceType.habit,
  int slotIndex = 0,
}) => DailyTask(
  id: id,
  sourceType: sourceType,
  sourceId: sourceId,
  localDate: localDate,
  slotIndex: slotIndex,
  titleSnapshot: 'Task $id',
  status: DailyTaskStatus.notStarted,
  timezone: 'Asia/Kolkata',
  createdAtUtcMillis: 1000,
  updatedAtUtcMillis: 1000,
);

void main() {
  late AppDatabase db;
  late DriftHabitRepository habitRepo;
  late DriftDailyAccountabilityRepository dailyRepo;
  late _FixedClock clock;
  late RolloverMissedTasks rollover;
  const uuid = Uuid();

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    habitRepo = DriftHabitRepository(HabitLocalDataSource(db));
    dailyRepo = DriftDailyAccountabilityRepository(
      DailyAccountabilityLocalDataSource(db),
    );
    clock = _FixedClock(const LocalDate(2026, 6, 15));
    rollover = RolloverMissedTasks(
      dailyRepository: dailyRepo,
      executor: TaskTransitionExecutor(
        dailyRepository: dailyRepo,
        clock: clock,
        idGenerator: uuid.v7,
      ),
      clock: clock,
      eligibilityPort: RolloverSourceEligibilityAdapter(
        habitRepository: habitRepo,
      ),
    );
  });

  tearDown(() => db.close());

  group('Phase 5.4 Batch 3 — Rollover source eligibility (P2-2, F-2, F-4)', () {
    test(
      'distinguishes paused, resumed, pre/on/post archive dates, legacy v3 null, soft-deleted, missing fixture, and resolution tasks',
      () async {
        // 1. Paused before today (June 10..today).
        final pausedHabit = _habit(id: 'hab-paused');
        await habitRepo.saveHabit(pausedHabit);
        await habitRepo.applyPause(
          habit: pausedHabit.copyWith(status: HabitStatus.paused),
          pauseRecord: const HabitPauseRecord(
            id: 'hp-open',
            habitId: 'hab-paused',
            pausedAtUtcMillis: 2000,
            pausedLocalDate: LocalDate(2026, 6, 10),
          ),
        );

        // 2. Resumed after pause ([June 5, June 8) closed pause).
        final resumedHabit = _habit(id: 'hab-resumed');
        await habitRepo.saveHabit(resumedHabit);
        await habitRepo.applyPause(
          habit: resumedHabit.copyWith(status: HabitStatus.paused),
          pauseRecord: const HabitPauseRecord(
            id: 'hp-closed',
            habitId: 'hab-resumed',
            pausedAtUtcMillis: 2000,
            pausedLocalDate: LocalDate(2026, 6, 5),
          ),
        );
        await habitRepo.applyResume(
          habit: resumedHabit.copyWith(status: HabitStatus.active),
          closedPause: const HabitPauseRecord(
            id: 'hp-closed',
            habitId: 'hab-resumed',
            pausedAtUtcMillis: 2000,
            pausedLocalDate: LocalDate(2026, 6, 5),
            resumedAtUtcMillis: 3000,
            resumedLocalDate: LocalDate(2026, 6, 8),
          ),
        );

        // 3. v4 archived on June 12.
        await habitRepo.saveHabit(
          _habit(
            id: 'hab-arch-v4',
            status: HabitStatus.archived,
            preArchiveStatus: HabitStatus.active,
            archivedAt: 4000,
            archivedLocalDate: const LocalDate(2026, 6, 12),
          ),
        );

        // 4. Legacy v3 archived with archivedLocalDate == null.
        await habitRepo.saveHabit(
          _habit(
            id: 'hab-arch-legacy',
            status: HabitStatus.archived,
            preArchiveStatus: HabitStatus.active,
            archivedAt: 4000,
          ),
        );

        // 5. Soft-deleted habit.
        await habitRepo.saveHabit(_habit(id: 'hab-deleted'));
        await (db.update(db.habits)..where((t) => t.id.equals('hab-deleted')))
            .write(const HabitsCompanion(deletedAt: Value(5000)));

        await dailyRepo.ensureTasksIdempotently([
          // Pre-pause -> missed; during open pause -> softCancel.
          _task(
            id: 't-pre-pause',
            sourceId: 'hab-paused',
            localDate: const LocalDate(2026, 6, 9),
          ),
          _task(
            id: 't-in-pause',
            sourceId: 'hab-paused',
            localDate: const LocalDate(2026, 6, 12),
          ),
          // During closed pause -> softCancel; after resume -> missed.
          _task(
            id: 't-closed-pause',
            sourceId: 'hab-resumed',
            localDate: const LocalDate(2026, 6, 6),
          ),
          _task(
            id: 't-post-resume',
            sourceId: 'hab-resumed',
            localDate: const LocalDate(2026, 6, 9),
          ),
          // Pre-archive -> missed; on/after archive -> softCancel.
          _task(
            id: 't-pre-arch',
            sourceId: 'hab-arch-v4',
            localDate: const LocalDate(2026, 6, 11),
          ),
          _task(
            id: 't-on-arch',
            sourceId: 'hab-arch-v4',
            localDate: const LocalDate(2026, 6, 12),
          ),
          _task(
            id: 't-post-arch',
            sourceId: 'hab-arch-v4',
            localDate: const LocalDate(2026, 6, 13),
          ),
          // Legacy null -> softCancel; soft-deleted -> softCancel.
          _task(
            id: 't-legacy-arch',
            sourceId: 'hab-arch-legacy',
            localDate: const LocalDate(2026, 6, 10),
          ),
          _task(
            id: 't-del-hab',
            sourceId: 'hab-deleted',
            localDate: const LocalDate(2026, 6, 11),
          ),
          // Absent fixture -> missed; Resolution task -> missed.
          _task(
            id: 't-missing-fix',
            sourceId: 'hab-absent',
            localDate: const LocalDate(2026, 6, 11),
          ),
          _task(
            id: 't-res',
            sourceId: 'res-1',
            sourceType: ActivitySourceType.resolution,
            localDate: const LocalDate(2026, 6, 11),
          ),
        ]);

        // Direct markTaskMissed rejects ineligible paused/post-archive tasks.
        await expectLater(
          rollover.markTaskMissed(taskId: 't-in-pause'),
          throwsA(isA<InvalidLifecycleTransitionException>()),
        );
        await expectLater(
          rollover.markTaskMissed(taskId: 't-on-arch'),
          throwsA(isA<InvalidLifecycleTransitionException>()),
        );

        final res = await rollover.rolloverOverdueTasks();
        expect(res.markedMissedCount, 5);
        expect(res.softCancelledCount, 6);

        for (final missedId in const [
          't-pre-pause',
          't-post-resume',
          't-pre-arch',
          't-missing-fix',
          't-res',
        ]) {
          expect(
            (await dailyRepo.getTaskById(missedId))?.status,
            DailyTaskStatus.missed,
            reason: '$missedId must be missed',
          );
        }
        for (final cancelledId in const [
          't-in-pause',
          't-closed-pause',
          't-on-arch',
          't-post-arch',
          't-legacy-arch',
          't-del-hab',
        ]) {
          expect(
            await dailyRepo.getTaskById(cancelledId),
            isNull,
            reason: '$cancelledId must be soft-cancelled',
          );
          expect(await dailyRepo.getActivityLogsForTask(cancelledId), isEmpty);
        }
      },
    );

    test(
      '[F-4] continues pagination when first 200-row batch is 100% soft-cancelled ahead of genuine missed tasks',
      () async {
        final pausedHabit = _habit(id: 'hab-bulk-pause');
        await habitRepo.saveHabit(pausedHabit);
        await habitRepo.applyPause(
          habit: pausedHabit.copyWith(status: HabitStatus.paused),
          pauseRecord: const HabitPauseRecord(
            id: 'hp-bulk',
            habitId: 'hab-bulk-pause',
            pausedAtUtcMillis: 2000,
            pausedLocalDate: LocalDate(2026, 6, 1),
          ),
        );

        // First 205 overdue tasks sit inside pause window (earlier dates);
        // next 3 resolution tasks sit on June 14 (second batch).
        final tasks = <DailyTask>[
          for (var i = 0; i < 205; i++)
            _task(
              id: 'bulk-cancel-$i',
              sourceId: 'hab-bulk-pause',
              localDate: const LocalDate(2026, 6, 10),
              slotIndex: i,
            ),
          for (var i = 0; i < 3; i++)
            _task(
              id: 'bulk-miss-$i',
              sourceId: 'res-bulk',
              sourceType: ActivitySourceType.resolution,
              localDate: const LocalDate(2026, 6, 14),
              slotIndex: i,
            ),
        ];
        await dailyRepo.ensureTasksIdempotently(tasks);

        final res = await rollover.rolloverOverdueTasks();
        expect(res.softCancelledCount, 205);
        expect(res.markedMissedCount, 3);
      },
    );
  });
}
