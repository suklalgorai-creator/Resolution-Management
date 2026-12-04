import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/activity_log.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_log_event_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/repositories/daily_accountability_repository.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

import 'activity_execution_fixture.dart';

void main() {
  late ActivityExecutionTestHarness h;

  setUp(() async {
    h = await ActivityExecutionTestHarness.create();
  });

  tearDown(() => h.dispose());

  group('Phase 5.3: Transaction atomicity and rollback', () {
    test(
      'rolls back DailyTask and ActivityLog atomically on target failure and allows clean retry',
      () async {
        const today = LocalDate(2026, 6, 15);
        await h.dailyRepo.ensureTasksIdempotently([
          h.buildTask(id: 't-atomic', localDate: today),
        ]);

        // Fail inside onCommittedInTx after DailyTask update and ActivityLog insert.
        h.targetPort.shouldFail = true;
        await expectLater(
          h.completeTask(taskId: 't-atomic'),
          throwsA(isA<StateError>()),
        );

        final afterTargetFailure = await h.dailyRepo.getTaskById('t-atomic');
        expect(afterTargetFailure?.status, DailyTaskStatus.notStarted);
        expect(afterTargetFailure?.completedAtUtcMillis, isNull);
        expect(await h.dailyRepo.getActivityLogsForTask('t-atomic'), isEmpty);
        expect((await h.resolutionRepo.getById('res-run'))?.achievedValue, 0.0);

        // Retry succeeds cleanly after clearing failure.
        h.targetPort.shouldFail = false;
        final retried = await h.completeTask(taskId: 't-atomic');
        expect(retried.task.status, DailyTaskStatus.completed);
        expect(retried.updatedTargetAchievedValue, 5.0);
        expect(
          await h.dailyRepo.getActivityLogsForTask('t-atomic'),
          hasLength(1),
        );

        // Failure updating task inside tx also leaves ActivityLogs unchanged.
        await expectLater(
          h.dailyRepo.executeTaskTransition(
            taskId: 't-atomic',
            planTransition: (snapshot) => TaskTransitionPlan.commit(
              updatedTask: snapshot.task.copyWith(
                titleSnapshot: '   ',
                status: DailyTaskStatus.partiallyCompleted,
              ),
              newLog: ActivityLog(
                id: 'bad-task-update-log',
                dailyTaskId: 't-atomic',
                sourceType: ActivitySourceType.resolution,
                sourceId: 'res-run',
                loggedLocalDate: today,
                eventType: ActivityLogEventType.partiallyCompleted,
                actualQuantity: 2.0,
                supersedesLogId: snapshot.currentLog!.id,
                isCurrent: true,
                timezone: 'Asia/Kolkata',
                occurredAtUtcMillis: 5000,
                createdAtUtcMillis: 5000,
              ),
            ),
          ),
          throwsA(isA<DomainValidationException>()),
        );
        final afterTaskFail = await h.dailyRepo.getTaskById('t-atomic');
        expect(afterTaskFail?.status, DailyTaskStatus.completed);
        expect(
          await h.dailyRepo.getActivityLogsForTask('t-atomic'),
          hasLength(1),
        );

        // SQLite CHECK constraint failure on ActivityLog rolls back DailyTask update.
        await expectLater(
          h.dailyRepo.executeTaskTransition(
            taskId: 't-atomic',
            planTransition: (snapshot) => TaskTransitionPlan.commit(
              updatedTask: snapshot.task.copyWith(
                status: DailyTaskStatus.partiallyCompleted,
                completedAtUtcMillis: null,
              ),
              newLog: ActivityLog(
                id: 'sql-check-fail-log',
                dailyTaskId: 't-atomic',
                sourceType: ActivitySourceType.resolution,
                sourceId: 'res-run',
                loggedLocalDate: today,
                eventType: ActivityLogEventType.partiallyCompleted,
                actualQuantity: -3.0, // violates CHECK (actual_quantity >= 0)
                supersedesLogId: snapshot.currentLog!.id,
                isCurrent: true,
                timezone: 'Asia/Kolkata',
                occurredAtUtcMillis: 6000,
                createdAtUtcMillis: 6000,
              ),
            ),
          ),
          throwsA(isA<SqliteException>()),
        );
        expect(
          (await h.dailyRepo.getTaskById('t-atomic'))?.status,
          DailyTaskStatus.completed,
        );
        expect(
          await h.dailyRepo.getActivityLogsForTask('t-atomic'),
          hasLength(1),
        );
      },
    );
  });

  group('Phase 5.3: Concurrency & idempotency protection', () {
    test(
      'deduplicates concurrent duplicate completions and blocks conflicting concurrent status/correction races',
      () async {
        const today = LocalDate(2026, 6, 15);
        await h.dailyRepo.ensureTasksIdempotently([
          h.buildTask(id: 't-double-tap', localDate: today, slotIndex: 0),
          h.buildTask(id: 't-conflict-race', localDate: today, slotIndex: 1),
          h.buildTask(id: 't-correct-race', localDate: today, slotIndex: 2),
        ]);

        // Even with simulated async work inside the transaction, concurrent double taps
        // serialize cleanly in SQLite -> 1 real commit, 1 idempotent no-op, no double count.
        h.targetPort.asyncDelayMs = 25;
        final doubleTapResults = await Future.wait([
          h.completeTask(taskId: 't-double-tap'),
          h.completeTask(taskId: 't-double-tap'),
        ]);
        h.targetPort.asyncDelayMs = 0;

        expect(
          doubleTapResults.where((r) => !r.wasIdempotentNoOp),
          hasLength(1),
        );
        expect(
          doubleTapResults.where((r) => r.wasIdempotentNoOp),
          hasLength(1),
        );
        expect(
          await h.dailyRepo.getActivityLogsForTask('t-double-tap'),
          hasLength(1),
        );
        expect((await h.resolutionRepo.getById('res-run'))?.achievedValue, 5.0);

        // Concurrent conflicting state transitions with expectedCurrentStatus:
        // one wins, the other raises InvalidLifecycleTransitionException.
        final raceFutures = [
          h.completeTask(
            taskId: 't-conflict-race',
            expectedCurrentStatus: DailyTaskStatus.notStarted,
          ),
          h.skipTask(
            taskId: 't-conflict-race',
            expectedCurrentStatus: DailyTaskStatus.notStarted,
          ),
        ];
        final outcomes = await Future.wait(
          raceFutures.map(
            (f) => f.then<Object?>((v) => v).catchError((Object e) => e),
          ),
        );
        expect(
          outcomes.whereType<InvalidLifecycleTransitionException>(),
          hasLength(1),
        );
        expect(
          await h.dailyRepo.getActivityLogsForTask('t-conflict-race'),
          hasLength(1),
        );

        // Concurrent conflicting historical corrections sharing expectedCurrentLogId.
        final initial = await h.completeTask(taskId: 't-correct-race');
        final initialLogId = initial.activityLog!.id;

        final correctionOutcomes = await Future.wait([
          h
              .correctHistory(
                taskId: 't-correct-race',
                correctedStatus: DailyTaskStatus.partiallyCompleted,
                actualQuantity: 2.0,
                expectedCurrentLogId: initialLogId,
              )
              .then<Object?>((v) => v)
              .catchError((Object e) => e),
          h
              .correctHistory(
                taskId: 't-correct-race',
                correctedStatus: DailyTaskStatus.intentionallySkipped,
                note: 'Skipped instead',
                expectedCurrentLogId: initialLogId,
              )
              .then<Object?>((v) => v)
              .catchError((Object e) => e),
        ]);

        expect(
          correctionOutcomes.whereType<InvalidLifecycleTransitionException>(),
          hasLength(1),
        );
        final logsAfterRace = await h.dailyRepo.getActivityLogsForTask(
          't-correct-race',
        );
        expect(logsAfterRace, hasLength(2));
        expect(logsAfterRace.where((l) => l.isCurrent), hasLength(1));
      },
    );
  });
}
