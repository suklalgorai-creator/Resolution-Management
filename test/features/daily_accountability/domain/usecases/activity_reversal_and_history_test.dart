import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/activity_log.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_log_event_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

import 'activity_execution_fixture.dart';

void main() {
  late ActivityExecutionTestHarness h;

  setUp(() async {
    h = await ActivityExecutionTestHarness.create();
  });

  tearDown(() => h.dispose());

  group('Phase 5.3: Reversals and supersession chain integrity', () {
    test(
      'supports valid today/past reversals while preserving original logs and reversing target progress',
      () async {
        const today = LocalDate(2026, 6, 15);
        final yesterday = today.addDays(-1);
        await h.dailyRepo.ensureTasksIdempotently([
          h.buildTask(id: 't-today', localDate: today, slotIndex: 0),
          h.buildTask(id: 't-yesterday', localDate: yesterday, slotIndex: 0),
          h.buildTask(id: 't-skip', localDate: today, slotIndex: 1),
        ]);

        // Today: completed -> returnToInProgress -> complete -> undoOrReverse (notStarted).
        final c1 = await h.completeTask(taskId: 't-today');
        expect(c1.updatedTargetAchievedValue, 5.0);

        final returned = await h.reverseTask.returnToInProgress(
          taskId: 't-today',
          note: 'Actually still running',
        );
        expect(returned.task.status, DailyTaskStatus.inProgress);
        expect(returned.task.completedAtUtcMillis, isNull);
        expect(returned.activityLog?.eventType, ActivityLogEventType.reverted);
        expect(returned.activityLog?.supersedesLogId, c1.activityLog!.id);
        expect(returned.updatedTargetAchievedValue, 0.0);

        // Cannot reverse again while currently inProgress / reverted.
        await expectLater(
          h.reverseTask.undoOrReverse(taskId: 't-today'),
          throwsA(isA<InvalidLifecycleTransitionException>()),
        );

        // Re-complete from inProgress, then undo back to notStarted.
        final c2 = await h.completeTask(taskId: 't-today');
        expect(c2.activityLog?.supersedesLogId, returned.activityLog!.id);
        expect(c2.updatedTargetAchievedValue, 5.0);

        final undoneToday = await h.reverseTask.undoOrReverse(
          taskId: 't-today',
        );
        expect(undoneToday.task.status, DailyTaskStatus.notStarted);
        expect(undoneToday.activityLog?.supersedesLogId, c2.activityLog!.id);
        expect(undoneToday.updatedTargetAchievedValue, 0.0);

        // Past editable day reversal returns to missed & keeps history intact.
        final cPast = await h.completeTask(taskId: 't-yesterday');
        expect(cPast.updatedTargetAchievedValue, 5.0);

        final undonePast = await h.reverseTask.undoOrReverse(
          taskId: 't-yesterday',
          note: 'Logged wrong resolution',
        );
        expect(undonePast.task.status, DailyTaskStatus.missed);
        expect(undonePast.updatedTargetAchievedValue, 0.0);

        // Direct intentionallySkipped / missed -> inProgress stays rejected.
        await h.skipTask(taskId: 't-skip');
        await expectLater(
          h.reverseTask.returnToInProgress(taskId: 't-skip'),
          throwsA(isA<InvalidLifecycleTransitionException>()),
        );
        await expectLater(
          h.reverseTask.returnToInProgress(taskId: 't-yesterday'),
          throwsA(isA<InvalidLifecycleTransitionException>()),
        );

        final historyView = await h.getHistory.forTask('t-today');
        expect(historyView.totalLogCount, 4);
        expect(historyView.supersededCount, 3);
        expect(historyView.currentLog?.id, undoneToday.activityLog!.id);
      },
    );

    test(
      'rejects reversals lacking valid history and rejects missing parent, self-reference, or cycles',
      () async {
        const today = LocalDate(2026, 6, 15);
        await h.dailyRepo.ensureTasksIdempotently([
          h.buildTask(
            id: 't-no-history',
            localDate: today,
            slotIndex: 0,
            status: DailyTaskStatus.completed,
          ),
          h.buildTask(id: 't-chain', localDate: today, slotIndex: 1),
        ]);

        // Resolved task with 0 ActivityLogs must fail reversal.
        await expectLater(
          h.reverseTask.undoOrReverse(taskId: 't-no-history'),
          throwsA(isA<DomainValidationException>()),
        );

        // Self-reference & missing parent guards on repository layer.
        await expectLater(
          h.dailyRepo.recordActivityAndTransitionTask(
            updatedTask: h.buildTask(
              id: 't-chain',
              localDate: today,
              slotIndex: 1,
              status: DailyTaskStatus.completed,
            ),
            newLog: const ActivityLog(
              id: 'self-ref',
              dailyTaskId: 't-chain',
              sourceType: ActivitySourceType.resolution,
              sourceId: 'res-run',
              loggedLocalDate: today,
              eventType: ActivityLogEventType.completed,
              supersedesLogId: 'self-ref',
              isCurrent: true,
              timezone: 'Asia/Kolkata',
              occurredAtUtcMillis: 2000,
              createdAtUtcMillis: 2000,
            ),
          ),
          throwsA(isA<DomainValidationException>()),
        );
        await expectLater(
          h.dailyRepo.recordActivityAndTransitionTask(
            updatedTask: h.buildTask(
              id: 't-chain',
              localDate: today,
              slotIndex: 1,
              status: DailyTaskStatus.completed,
            ),
            newLog: const ActivityLog(
              id: 'orphan-ref',
              dailyTaskId: 't-chain',
              sourceType: ActivitySourceType.resolution,
              sourceId: 'res-run',
              loggedLocalDate: today,
              eventType: ActivityLogEventType.completed,
              supersedesLogId: 'missing-parent',
              isCurrent: true,
              timezone: 'Asia/Kolkata',
              occurredAtUtcMillis: 2000,
              createdAtUtcMillis: 2000,
            ),
          ),
          throwsA(isA<DomainValidationException>()),
        );

        // Build valid 2-node chain then simulate SQL cycle corruption to verify DFS cycle check.
        await h.completeTask(taskId: 't-chain');
        final existing = await h.dailyRepo.getActivityLogsForTask('t-chain');
        final log1 = existing.single;

        await h.dailyRepo.recordActivityAndTransitionTask(
          updatedTask: h.buildTask(
            id: 't-chain',
            localDate: today,
            slotIndex: 1,
            status: DailyTaskStatus.partiallyCompleted,
          ),
          newLog: ActivityLog(
            id: 'log-2',
            dailyTaskId: 't-chain',
            sourceType: ActivitySourceType.resolution,
            sourceId: 'res-run',
            loggedLocalDate: today,
            eventType: ActivityLogEventType.partiallyCompleted,
            actualQuantity: 2.0,
            supersedesLogId: log1.id,
            isCurrent: true,
            timezone: 'Asia/Kolkata',
            occurredAtUtcMillis: 3000,
            createdAtUtcMillis: 3000,
          ),
        );
        await h.db.customStatement(
          'UPDATE activity_logs SET supersedes_log_id = ? WHERE id = ?',
          ['log-2', log1.id],
        );
        await expectLater(
          h.correctHistory(
            taskId: 't-chain',
            correctedStatus: DailyTaskStatus.completed,
          ),
          throwsA(isA<DomainValidationException>()),
        );
      },
    );
  });
}
