import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/value_objects/daily_task_source_key.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/pause_habit.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/resume_habit.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

import 'habit_usecase_test_harness.dart';

void main() {
  late HabitUseCaseTestHarness h;

  setUp(() {
    h = HabitUseCaseTestHarness(
      utcNow: DateTime.utc(2026, 6, 15, 10),
      localToday: const LocalDate(2026, 6, 15),
    );
  });

  tearDown(() => h.dispose());

  group('Phase 5.4 Batch 2 — PauseHabit & ResumeHabit', () {
    test(
      'pauses active habit, records pause history, cancels unfinished future tasks, and preserves historical/completed tasks',
      () async {
        await h.habitRepo.saveHabit(h.buildHabit(id: 'hab-1'));
        await h.dailyRepo.ensureTasksIdempotently([
          h.buildTask(
            id: 'dt-past-missed',
            habitId: 'hab-1',
            date: const LocalDate(2026, 6, 14),
            status: DailyTaskStatus.missed,
          ),
          h.buildTask(
            id: 'dt-today-done',
            habitId: 'hab-1',
            date: const LocalDate(2026, 6, 15),
            status: DailyTaskStatus.completed,
          ),
          h.buildTask(
            id: 'dt-tmrw-open',
            habitId: 'hab-1',
            date: const LocalDate(2026, 6, 16),
          ),
          h.buildTask(
            id: 'dt-d2-inprog',
            habitId: 'hab-1',
            date: const LocalDate(2026, 6, 17),
            status: DailyTaskStatus.inProgress,
          ),
        ]);

        final res = await h.pauseHabit(
          const PauseHabitCommand(habitId: 'hab-1', reason: '  Vacation  '),
        );

        expect(res.habit.status, HabitStatus.paused);
        expect(res.wasIdempotentNoOp, isFalse);
        expect(res.pauseRecord?.pausedLocalDate, const LocalDate(2026, 6, 15));
        expect(res.pauseRecord?.reason, 'Vacation');
        expect(res.cancelledTaskCount, 2);

        expect(
          (await h.dailyRepo.getTaskById('dt-past-missed'))?.status,
          DailyTaskStatus.missed,
        );
        expect(
          (await h.dailyRepo.getTaskById('dt-today-done'))?.status,
          DailyTaskStatus.completed,
        );
        expect(await h.dailyRepo.getTaskById('dt-tmrw-open'), isNull);
        expect(await h.dailyRepo.getTaskById('dt-d2-inprog'), isNull);
      },
    );

    test(
      'rejects invalid transitions and handles idempotent pause & resume safely',
      () async {
        await h.habitRepo.saveHabit(h.buildHabit(id: 'hab-2'));
        await expectLater(
          h.resumeHabit(const ResumeHabitCommand(habitId: 'hab-2')),
          throwsA(isA<InvalidLifecycleTransitionException>()),
        );

        await h.pauseHabit(
          const PauseHabitCommand(habitId: 'hab-2', reason: '   '),
        );
        final open = await h.habitRepo.getOpenPause('hab-2');
        expect(open?.reason, isNull);

        await expectLater(
          h.pauseHabit(const PauseHabitCommand(habitId: 'hab-2')),
          throwsA(isA<InvalidLifecycleTransitionException>()),
        );

        await h.dailyRepo.saveOrUpdateTask(
          h.buildTask(
            id: 'dt-stray',
            habitId: 'hab-2',
            date: const LocalDate(2026, 6, 16),
          ),
        );
        final retryPause = await h.pauseHabit(
          const PauseHabitCommand(habitId: 'hab-2', idempotent: true),
        );
        expect(retryPause.wasIdempotentNoOp, isTrue);
        expect(retryPause.cancelledTaskCount, 1);
        expect((await h.habitRepo.getPauseHistory('hab-2')).length, 1);

        final resumed = await h.resumeHabit(
          const ResumeHabitCommand(habitId: 'hab-2'),
        );
        expect(resumed.wasIdempotentNoOp, isFalse);

        final retryResume = await h.resumeHabit(
          const ResumeHabitCommand(habitId: 'hab-2', idempotent: true),
        );
        expect(retryResume.wasIdempotentNoOp, isTrue);
        expect(retryResume.habit.status, HabitStatus.active);
      },
    );

    test(
      'resumes with open pause, refreshes timezone, skips paused backfill, preserves custom interval anchor, and clamps backward TZ travel',
      () async {
        const anchor = LocalDate(2026, 6, 10);
        await h.habitRepo.saveHabit(
          h.buildHabit(
            id: 'hab-interval',
            recurrenceType: HabitRecurrenceType.customInterval,
            intervalDays: 3,
            intervalAnchorDate: anchor,
            startDate: anchor,
          ),
        );

        await h.pauseHabit(const PauseHabitCommand(habitId: 'hab-interval'));

        // Anchor June 10 step 3 -> valid June 19, June 22 inside [18..22];
        // paused June 15..17 not backfilled.
        h.clock.utcNow = DateTime.utc(2026, 6, 18, 8);
        h.clock.localToday = const LocalDate(2026, 6, 18);
        h.clock.timezone = 'America/New_York';

        final res = await h.resumeHabit(
          const ResumeHabitCommand(habitId: 'hab-interval'),
        );
        expect(res.habit.status, HabitStatus.active);
        expect(res.habit.timezone, 'America/New_York');
        expect(res.pauseRecord?.resumedLocalDate, const LocalDate(2026, 6, 18));
        expect(res.generatedTaskCount, 2);

        final tasks = await h.dailyRepo.getTasksForSourceInRange(
          sourceType: ActivitySourceType.habit,
          sourceId: 'hab-interval',
          range: BoundedDateRange(
            fromDate: const LocalDate(2026, 6, 15),
            toDateInclusive: const LocalDate(2026, 6, 22),
          ),
        );
        expect(tasks.map((t) => t.localDate).toList(), [
          const LocalDate(2026, 6, 19),
          const LocalDate(2026, 6, 22),
        ]);

        await h.habitRepo.saveHabit(h.buildHabit(id: 'hab-tz'));
        await h.pauseHabit(const PauseHabitCommand(habitId: 'hab-tz'));
        h.clock.utcNow = DateTime.utc(2026, 6, 17, 23);
        h.clock.localToday = const LocalDate(2026, 6, 17);
        final clamped = await h.resumeHabit(
          const ResumeHabitCommand(habitId: 'hab-tz'),
        );
        expect(
          clamped.pauseRecord?.pausedLocalDate,
          const LocalDate(2026, 6, 18),
        );
        expect(
          clamped.pauseRecord?.resumedLocalDate,
          const LocalDate(2026, 6, 18),
        );
        expect(
          clamped.pauseRecord?.resumedAtUtcMillis,
          DateTime.utc(2026, 6, 18, 8).millisecondsSinceEpoch,
        );
      },
    );

    test(
      'rolls back real Habit and DailyTask mutations when synchronization fails inside PauseHabit or ResumeHabit',
      () async {
        await h.habitRepo.saveHabit(h.buildHabit(id: 'hab-rb'));
        await h.dailyRepo.saveOrUpdateTask(
          h.buildTask(
            id: 'dt-rb-1',
            habitId: 'hab-rb',
            date: const LocalDate(2026, 6, 16),
          ),
        );

        h.syncPort.throwOnCancel = true;
        await expectLater(
          h.pauseHabit(const PauseHabitCommand(habitId: 'hab-rb')),
          throwsA(isA<StateError>()),
        );
        expect(
          (await h.habitRepo.getHabitById('hab-rb'))?.status,
          HabitStatus.active,
        );
        expect(await h.habitRepo.getOpenPause('hab-rb'), isNull);
        expect(await h.dailyRepo.getTaskById('dt-rb-1'), isNotNull);

        h.syncPort.throwOnCancel = false;
        await h.pauseHabit(const PauseHabitCommand(habitId: 'hab-rb'));

        h.syncPort.throwOnSync = true;
        await expectLater(
          h.resumeHabit(const ResumeHabitCommand(habitId: 'hab-rb')),
          throwsA(isA<StateError>()),
        );
        expect(
          (await h.habitRepo.getHabitById('hab-rb'))?.status,
          HabitStatus.paused,
        );
        expect(await h.habitRepo.getOpenPause('hab-rb'), isNotNull);
        expect(
          await h.dailyRepo.getTasksForSourceInRange(
            sourceType: ActivitySourceType.habit,
            sourceId: 'hab-rb',
            range: BoundedDateRange(
              fromDate: const LocalDate(2026, 6, 15),
              toDateInclusive: const LocalDate(2026, 6, 20),
            ),
          ),
          isEmpty,
        );
      },
    );
  });
}
