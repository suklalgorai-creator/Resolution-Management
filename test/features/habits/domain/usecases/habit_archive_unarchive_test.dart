import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/archive_habit.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/pause_habit.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/resume_habit.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/unarchive_habit.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

import 'habit_usecase_test_harness.dart';

void main() {
  late HabitUseCaseTestHarness h;

  setUp(() {
    h = HabitUseCaseTestHarness(
      utcNow: DateTime.utc(2026, 6, 15, 22),
      localToday: const LocalDate(2026, 6, 16),
      syncHorizonDays: 2,
    );
  });

  tearDown(() => h.dispose());

  group('Phase 5.4 Batch 2 — ArchiveHabit & UnarchiveHabit', () {
    test(
      'archives active habit with exact archivedAtUtcMillis and archivedLocalDate, cancels future tasks, preserves history, and supports idempotent retry',
      () async {
        await h.habitRepo.saveHabit(h.buildHabit(id: 'hab-arch'));
        await h.dailyRepo.ensureTasksIdempotently([
          h.buildTask(
            id: 'dt-past-done',
            habitId: 'hab-arch',
            date: const LocalDate(2026, 6, 15),
            status: DailyTaskStatus.completed,
          ),
          h.buildTask(
            id: 'dt-today-open',
            habitId: 'hab-arch',
            date: const LocalDate(2026, 6, 16),
          ),
        ]);

        final first = await h.archiveHabit(
          const ArchiveHabitCommand(habitId: 'hab-arch'),
        );
        final expectedUtc = DateTime.utc(
          2026,
          6,
          15,
          22,
        ).millisecondsSinceEpoch;
        expect(first.habit.status, HabitStatus.archived);
        expect(first.habit.preArchiveStatus, HabitStatus.active);
        expect(first.habit.archivedAtUtcMillis, expectedUtc);
        expect(first.habit.archivedLocalDate, const LocalDate(2026, 6, 16));
        expect(first.cancelledTaskCount, 1);

        expect(
          (await h.dailyRepo.getTaskById('dt-past-done'))?.status,
          DailyTaskStatus.completed,
        );
        expect(await h.dailyRepo.getTaskById('dt-today-open'), isNull);

        await expectLater(
          h.archiveHabit(const ArchiveHabitCommand(habitId: 'hab-arch')),
          throwsA(isA<InvalidLifecycleTransitionException>()),
        );

        h.clock.utcNow = DateTime.utc(2026, 6, 20, 9);
        h.clock.localToday = const LocalDate(2026, 6, 20);
        final retry = await h.archiveHabit(
          const ArchiveHabitCommand(habitId: 'hab-arch', idempotent: true),
        );
        expect(retry.wasIdempotentNoOp, isTrue);
        expect(retry.habit.archivedAtUtcMillis, expectedUtc);
        expect(retry.habit.archivedLocalDate, const LocalDate(2026, 6, 16));
      },
    );

    test(
      'archives paused habit closing open pause monotonically and executes unarchive -> resume without synthetic pauses ([F-3])',
      () async {
        await h.habitRepo.saveHabit(h.buildHabit(id: 'hab-f3'));
        await h.pauseHabit(const PauseHabitCommand(habitId: 'hab-f3'));

        h.clock.utcNow = DateTime.utc(2026, 6, 14, 5);
        h.clock.localToday = const LocalDate(2026, 6, 14);
        final archFromPaused = await h.archiveHabit(
          const ArchiveHabitCommand(habitId: 'hab-f3'),
        );
        expect(archFromPaused.habit.preArchiveStatus, HabitStatus.paused);
        expect(
          archFromPaused.habit.archivedLocalDate,
          const LocalDate(2026, 6, 14),
        );
        expect(
          archFromPaused.pauseRecord?.resumedLocalDate,
          const LocalDate(2026, 6, 16),
        );
        expect(await h.habitRepo.getOpenPause('hab-f3'), isNull);

        await expectLater(
          h.resumeHabit(const ResumeHabitCommand(habitId: 'hab-f3')),
          throwsA(isA<InvalidLifecycleTransitionException>()),
        );

        h.clock.utcNow = DateTime.utc(2026, 6, 18, 9);
        h.clock.localToday = const LocalDate(2026, 6, 18);
        final unarchived = await h.unarchiveHabit(
          const UnarchiveHabitCommand(habitId: 'hab-f3'),
        );
        expect(unarchived.habit.status, HabitStatus.paused);
        expect(unarchived.habit.preArchiveStatus, isNull);
        expect(unarchived.habit.archivedAtUtcMillis, isNull);
        expect(unarchived.habit.archivedLocalDate, isNull);
        expect(unarchived.pauseRecord, isNull);
        expect(unarchived.generatedTaskCount, 0);
        expect((await h.habitRepo.getPauseHistory('hab-f3')).length, 1);

        await expectLater(
          h.unarchiveHabit(const UnarchiveHabitCommand(habitId: 'hab-f3')),
          throwsA(isA<InvalidLifecycleTransitionException>()),
        );

        await h.archiveHabit(const ArchiveHabitCommand(habitId: 'hab-f3'));
        await h.unarchiveHabit(const UnarchiveHabitCommand(habitId: 'hab-f3'));
        final resumed = await h.resumeHabit(
          const ResumeHabitCommand(habitId: 'hab-f3'),
        );
        expect(resumed.habit.status, HabitStatus.active);
        expect(resumed.pauseRecord, isNull);
        expect(resumed.generatedTaskCount, 3);
      },
    );

    test(
      'rolls back ArchiveHabit and UnarchiveHabit cleanly when task cancellation fails',
      () async {
        await h.habitRepo.saveHabit(h.buildHabit(id: 'hab-rb-arch'));
        await h.dailyRepo.saveOrUpdateTask(
          h.buildTask(
            id: 'dt-rb-arch',
            habitId: 'hab-rb-arch',
            date: const LocalDate(2026, 6, 17),
          ),
        );

        h.syncPort.throwOnCancel = true;
        await expectLater(
          h.archiveHabit(const ArchiveHabitCommand(habitId: 'hab-rb-arch')),
          throwsA(isA<StateError>()),
        );
        final stillActive = await h.habitRepo.getHabitById('hab-rb-arch');
        expect(stillActive?.status, HabitStatus.active);
        expect(stillActive?.archivedLocalDate, isNull);
        expect(await h.dailyRepo.getTaskById('dt-rb-arch'), isNotNull);

        h.syncPort.throwOnCancel = false;
        await h.archiveHabit(const ArchiveHabitCommand(habitId: 'hab-rb-arch'));

        h.syncPort.throwOnCancel = true;
        await expectLater(
          h.unarchiveHabit(const UnarchiveHabitCommand(habitId: 'hab-rb-arch')),
          throwsA(isA<StateError>()),
        );
        final stillArchived = await h.habitRepo.getHabitById('hab-rb-arch');
        expect(stillArchived?.status, HabitStatus.archived);
        expect(stillArchived?.archivedLocalDate, const LocalDate(2026, 6, 16));
      },
    );
  });
}
