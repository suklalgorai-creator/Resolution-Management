import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_log_event_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

import 'activity_execution_fixture.dart';

void main() {
  late ActivityExecutionTestHarness h;

  setUp(() async {
    h = await ActivityExecutionTestHarness.create();
  });

  tearDown(() => h.dispose());

  group('Phase 5.3: 30-day historical corrections, timezones, and DST', () {
    test(
      'enforces exact 30-day rolling local window, preserves history, and maintains target balance across chained edits',
      () async {
        const today = LocalDate(2026, 6, 15);
        final oldestPermitted = today.addDays(-30);
        final tooOld = today.addDays(-31);
        final future = today.addDays(1);

        await h.dailyRepo.ensureTasksIdempotently([
          h.buildTask(id: 't-today', localDate: today),
          h.buildTask(
            id: 't-oldest',
            localDate: oldestPermitted,
            status: DailyTaskStatus.missed,
          ),
          h.buildTask(
            id: 't-too-old',
            localDate: tooOld,
            status: DailyTaskStatus.missed,
          ),
          h.buildTask(id: 't-future', localDate: future),
        ]);

        // Correction outside 30-day window & on future date rejected.
        await expectLater(
          h.correctHistory(
            taskId: 't-too-old',
            correctedStatus: DailyTaskStatus.completed,
          ),
          throwsA(isA<DomainValidationException>()),
        );
        await expectLater(
          h.correctHistory(
            taskId: 't-future',
            correctedStatus: DailyTaskStatus.completed,
          ),
          throwsA(isA<DomainValidationException>()),
        );

        // Oldest permitted day: missed -> partial(2) -> completed(6) -> skip(0) -> partial(3.5).
        final e1 = await h.correctHistory(
          taskId: 't-oldest',
          correctedStatus: DailyTaskStatus.partiallyCompleted,
          actualQuantity: 2.0,
          note: 'Ran short lap',
        );
        expect(e1.updatedTargetAchievedValue, 2.0);

        final e2 = await h.correctHistory(
          taskId: 't-oldest',
          correctedStatus: DailyTaskStatus.completed,
          actualQuantity: 6.0,
          expectedCurrentLogId: e1.activityLog!.id,
          note: 'Forgot afternoon loop',
        );
        expect(e2.updatedTargetAchievedValue, 6.0);
        expect(e2.activityLog?.supersedesLogId, e1.activityLog!.id);

        final e3 = await h.correctHistory(
          taskId: 't-oldest',
          correctedStatus: DailyTaskStatus.intentionallySkipped,
          expectedCurrentLogId: e2.activityLog!.id,
          note: 'Wrong day logged',
        );
        expect(e3.updatedTargetAchievedValue, 0.0);

        final e4 = await h.correctHistory(
          taskId: 't-oldest',
          correctedStatus: DailyTaskStatus.partiallyCompleted,
          actualQuantity: 3.5,
          expectedCurrentLogId: e3.activityLog!.id,
        );
        expect(e4.updatedTargetAchievedValue, 3.5);

        // Today correction also works & preserves prior log snapshot immutably.
        final t1 = await h.correctHistory(
          taskId: 't-today',
          correctedStatus: DailyTaskStatus.completed,
        );
        expect(t1.updatedTargetAchievedValue, 8.5); // 3.5 + 5.0

        final allOldestLogs = await h.dailyRepo.getActivityLogsForTask(
          't-oldest',
        );
        expect(allOldestLogs, hasLength(4));
        expect(
          allOldestLogs.where((l) => l.isCurrent).single.id,
          e4.activityLog!.id,
        );
        final archivedFirst = allOldestLogs.firstWhere(
          (l) => l.id == e1.activityLog!.id,
        );
        expect(archivedFirst.actualQuantity, 2.0);
        expect(archivedFirst.note, 'Ran short lap');
        expect(archivedFirst.isCurrent, isFalse);
      },
    );

    test(
      'P1-1 regression: validates skipped corrections without mutating task, logs, chain, or target progress',
      () async {
        const today = LocalDate(2026, 6, 15);
        final yesterday = today.addDays(-1);
        await h.dailyRepo.ensureTasksIdempotently([
          h.buildTask(id: 't-p1-skip', localDate: yesterday, slotIndex: 0),
          h.buildTask(id: 't-p1-valid', localDate: yesterday, slotIndex: 1),
        ]);

        // Seed initial completed task with target attribution (+5.0).
        final initial = await h.completeTask(
          taskId: 't-p1-skip',
          actualDurationMinutes: 30,
          note: 'Initial run',
        );
        final initialLog = initial.activityLog!;
        expect(initial.updatedTargetAchievedValue, 5.0);

        // 1. Intentionally skipped with positive duration -> DomainValidationException.
        await expectLater(
          h.correctHistory(
            taskId: 't-p1-skip',
            correctedStatus: DailyTaskStatus.intentionallySkipped,
            actualDurationMinutes: 25,
            note: 'Should fail validation',
          ),
          throwsA(
            isA<DomainValidationException>().having(
              (e) => e.message,
              'message',
              contains('actual duration'),
            ),
          ),
        );

        // 2. Intentionally skipped with negative duration -> DomainValidationException (never SqliteException).
        await expectLater(
          h.correctHistory(
            taskId: 't-p1-skip',
            correctedStatus: DailyTaskStatus.intentionallySkipped,
            actualDurationMinutes: -5,
          ),
          throwsA(
            isA<DomainValidationException>().having(
              (e) => e.message,
              'message',
              contains('negative'),
            ),
          ),
        );

        // 3. Intentionally skipped with actual quantity -> DomainValidationException.
        await expectLater(
          h.correctHistory(
            taskId: 't-p1-skip',
            correctedStatus: DailyTaskStatus.intentionallySkipped,
            actualQuantity: 3.0,
          ),
          throwsA(
            isA<DomainValidationException>().having(
              (e) => e.message,
              'message',
              contains('actual quantity'),
            ),
          ),
        );

        // Confirm invalid corrections left task, ActivityLogs, chain, and target unchanged.
        final unchangedTask = await h.dailyRepo.getTaskById('t-p1-skip');
        expect(unchangedTask?.status, DailyTaskStatus.completed);
        final unchangedLogs = await h.dailyRepo.getActivityLogsForTask(
          't-p1-skip',
        );
        expect(unchangedLogs, hasLength(1));
        expect(unchangedLogs.single.id, initialLog.id);
        expect(unchangedLogs.single.isCurrent, isTrue);
        expect(unchangedLogs.single.actualDurationMinutes, 30);
        expect((await h.resolutionRepo.getById('res-run'))?.achievedValue, 5.0);

        // 4. Valid skip correction (no quantity/duration) zeroes credit & chains cleanly.
        final validSkip = await h.correctHistory(
          taskId: 't-p1-skip',
          correctedStatus: DailyTaskStatus.intentionallySkipped,
          note: 'Actually rested',
        );
        expect(validSkip.task.status, DailyTaskStatus.intentionallySkipped);
        expect(validSkip.activityLog?.actualDurationMinutes, isNull);
        expect(validSkip.activityLog?.actualQuantity, isNull);
        expect(validSkip.activityLog?.supersedesLogId, initialLog.id);
        expect(validSkip.updatedTargetAchievedValue, 0.0);

        // 5. Valid partial then completed corrections with duration/quantity preserve chain & target.
        final pValid = await h.correctHistory(
          taskId: 't-p1-valid',
          correctedStatus: DailyTaskStatus.partiallyCompleted,
          actualQuantity: 2.5,
          actualDurationMinutes: 14,
          note: 'Half run',
        );
        expect(
          pValid.activityLog?.eventType,
          ActivityLogEventType.partiallyCompleted,
        );
        expect(pValid.activityLog?.actualQuantity, 2.5);
        expect(pValid.activityLog?.actualDurationMinutes, 14);
        expect(pValid.updatedTargetAchievedValue, 2.5);

        final cValid = await h.correctHistory(
          taskId: 't-p1-valid',
          correctedStatus: DailyTaskStatus.completed,
          actualQuantity: 7.0,
          actualDurationMinutes: 42,
          expectedCurrentLogId: pValid.activityLog!.id,
          note: 'Finished evening lap',
        );
        expect(cValid.activityLog?.eventType, ActivityLogEventType.completed);
        expect(cValid.activityLog?.actualQuantity, 7.0);
        expect(cValid.activityLog?.actualDurationMinutes, 42);
        expect(cValid.activityLog?.supersedesLogId, pValid.activityLog!.id);
        expect(cValid.updatedTargetAchievedValue, 7.0);

        final validLogs = await h.dailyRepo.getActivityLogsForTask(
          't-p1-valid',
        );
        expect(validLogs, hasLength(2));
        expect(validLogs.first.id, cValid.activityLog!.id);
        expect(validLogs.first.isCurrent, isTrue);
        expect(validLogs.last.isCurrent, isFalse);
      },
    );

    test(
      'handles UTC/local date mismatch, local midnight transitions, and DST boundaries accurately',
      () async {
        // UTC date is 2026-03-31 20:30Z, local Asia/Kolkata is 2026-04-01 02:00.
        h.clock.utcNow = DateTime.utc(2026, 3, 31, 20, 30);
        h.clock.localToday = const LocalDate(2026, 4, 1);
        h.clock.timezone = 'Asia/Kolkata';

        // Calendar subtraction across America/New_York spring-forward DST (2026-03-08)
        // remains exact: 2026-04-01 - 30 days = 2026-03-02.
        await h.dailyRepo.ensureTasksIdempotently([
          h.buildTask(
            id: 't-dst-boundary',
            localDate: const LocalDate(2026, 3, 2),
            status: DailyTaskStatus.missed,
          ),
          h.buildTask(
            id: 't-local-apr1',
            localDate: const LocalDate(2026, 4, 1),
          ),
        ]);

        final apr1 = await h.completeTask(taskId: 't-local-apr1');
        expect(apr1.task.status, DailyTaskStatus.completed);
        expect(apr1.activityLog?.loggedLocalDate, const LocalDate(2026, 4, 1));
        expect(apr1.activityLog?.timezone, 'Asia/Kolkata');

        h.clock.timezone = 'America/New_York';
        final dstEdge = await h.correctHistory(
          taskId: 't-dst-boundary',
          correctedStatus: DailyTaskStatus.completed,
        );
        expect(dstEdge.task.status, DailyTaskStatus.completed);
        expect(dstEdge.activityLog?.timezone, 'America/New_York');

        // Advancing past midnight makes 2026-03-02 (31 days ago) read-only.
        h.clock.localToday = const LocalDate(2026, 4, 2);
        await expectLater(
          h.correctHistory(
            taskId: 't-dst-boundary',
            correctedStatus: DailyTaskStatus.intentionallySkipped,
          ),
          throwsA(isA<DomainValidationException>()),
        );
      },
    );
  });
}
