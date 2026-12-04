import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_log_event_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/policies/missed_task_policy.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

import 'activity_execution_fixture.dart';

void main() {
  late ActivityExecutionTestHarness h;

  setUp(() async {
    h = await ActivityExecutionTestHarness.create();
  });

  tearDown(() => h.dispose());

  group('Phase 5.3: Core task execution workflows', () {
    test(
      'completes, logs partial progress, skips intentionally, and validates inputs',
      () async {
        const today = LocalDate(2026, 6, 15);
        await h.dailyRepo.ensureTasksIdempotently([
          h.buildTask(id: 't-complete', localDate: today, slotIndex: 0),
          h.buildTask(id: 't-partial', localDate: today, slotIndex: 1),
          h.buildTask(id: 't-skip', localDate: today, slotIndex: 2),
          h.buildTask(
            id: 't-habit',
            localDate: today,
            sourceType: ActivitySourceType.habit,
            sourceId: 'hab-1',
            plannedQuantity: 1,
            quantityUnit: 'session',
          ),
        ]);

        // Start task -> no ActivityLog written when entering in_progress.
        final started = await h.completeTask.startTask(taskId: 't-complete');
        expect(started.task.status, DailyTaskStatus.inProgress);
        expect(started.activityLog, isNull);
        expect(await h.dailyRepo.getActivityLogsForTask('t-complete'), isEmpty);

        // Complete task atomically updates DailyTask, ActivityLog, & Resolution target.
        final completed = await h.completeTask(
          taskId: 't-complete',
          actualDurationMinutes: 28,
          note: 'Felt strong',
        );
        expect(completed.wasIdempotentNoOp, isFalse);
        expect(completed.task.status, DailyTaskStatus.completed);
        expect(completed.task.completedAtUtcMillis, isNotNull);
        expect(
          completed.activityLog?.eventType,
          ActivityLogEventType.completed,
        );
        expect(completed.activityLog?.actualQuantity, 5.0);
        expect(completed.activityLog?.quantityUnit, 'km');
        expect(completed.activityLog?.actualDurationMinutes, 28);
        expect(completed.updatedTargetAchievedValue, 5.0);

        // Repeated identical completion is an idempotent no-op.
        final repeat = await h.completeTask(
          taskId: 't-complete',
          actualDurationMinutes: 28,
          note: '  Felt strong ',
        );
        expect(repeat.wasIdempotentNoOp, isTrue);
        expect(
          await h.dailyRepo.getActivityLogsForTask('t-complete'),
          hasLength(1),
        );

        // Partial completion preserves amount, duration, and note cleanly.
        final partial = await h.logPartial(
          taskId: 't-partial',
          actualQuantity: 2.5,
          actualDurationMinutes: 15,
          note: 'Stopped halfway due to rain',
        );
        expect(partial.task.status, DailyTaskStatus.partiallyCompleted);
        expect(partial.task.completedAtUtcMillis, isNull);
        expect(
          partial.activityLog?.eventType,
          ActivityLogEventType.partiallyCompleted,
        );
        expect(partial.activityLog?.actualQuantity, 2.5);
        expect(partial.activityLog?.actualDurationMinutes, 15);
        expect(partial.updatedTargetAchievedValue, 7.5);

        // Habit complete never touches Resolution target progress.
        final habitDone = await h.completeTask(
          taskId: 't-habit',
          expectedSourceType: ActivitySourceType.habit,
          expectedSourceId: 'hab-1',
        );
        expect(habitDone.updatedTargetAchievedValue, isNull);
        expect((await h.resolutionRepo.getById('res-run'))?.achievedValue, 7.5);

        // Intentional skip stays distinct from missed & leaves target unchanged.
        final skipped = await h.skipTask(
          taskId: 't-skip',
          note: 'Planned recovery day',
        );
        expect(skipped.task.status, DailyTaskStatus.intentionallySkipped);
        expect(
          skipped.activityLog?.eventType,
          ActivityLogEventType.intentionallySkipped,
        );
        expect(skipped.activityLog?.actualQuantity, isNull);
        expect(skipped.task.completedAtUtcMillis, isNull);
        expect((await h.resolutionRepo.getById('res-run'))?.achievedValue, 7.5);

        // Unknown task & source mismatch guards.
        await expectLater(
          h.completeTask(taskId: 'does-not-exist'),
          throwsA(isA<ResolutionNotFoundException>()),
        );
        await expectLater(
          h.completeTask(
            taskId: 't-habit',
            expectedSourceType: ActivitySourceType.resolution,
          ),
          throwsA(isA<DomainValidationException>()),
        );

        // Invalid partial inputs & unit mismatch.
        await expectLater(
          h.logPartial(taskId: 't-partial', actualQuantity: -1),
          throwsA(isA<DomainValidationException>()),
        );
        await expectLater(
          h.logPartial(taskId: 't-partial', actualQuantity: 0),
          throwsA(isA<DomainValidationException>()),
        );
        await expectLater(
          h.logPartial(
            taskId: 't-partial',
            actualQuantity: 2,
            quantityUnit: 'pages',
          ),
          throwsA(isA<DomainValidationException>()),
        );
      },
    );

    test(
      'enforces invalid transitions and missed-task policy strictly',
      () async {
        const today = LocalDate(2026, 6, 15);
        final pastTask = h.buildTask(
          id: 't-past',
          localDate: today.addDays(-1),
        );
        final todayTask = h.buildTask(id: 't-today', localDate: today);
        final futureTask = h.buildTask(
          id: 't-future',
          localDate: today.addDays(1),
        );
        await h.dailyRepo.ensureTasksIdempotently([
          pastTask,
          todayTask,
          futureTask,
        ]);

        expect(
          MissedTaskPolicy.isEligibleForRollover(pastTask, today: today),
          isTrue,
        );
        expect(
          MissedTaskPolicy.isEligibleForRollover(todayTask, today: today),
          isFalse,
        );
        expect(
          MissedTaskPolicy.isEligibleForRollover(futureTask, today: today),
          isFalse,
        );

        // Future tasks cannot be completed or skipped.
        await expectLater(
          h.completeTask(taskId: 't-future'),
          throwsA(isA<DomainValidationException>()),
        );
        await expectLater(
          h.skipTask(taskId: 't-future'),
          throwsA(isA<DomainValidationException>()),
        );

        // Completed -> completed with different values via CompleteDailyTask is rejected.
        await h.completeTask(taskId: 't-today');
        await expectLater(
          h.completeTask(taskId: 't-today', actualQuantity: 8.0),
          throwsA(isA<InvalidLifecycleTransitionException>()),
        );
      },
    );
  });
}
