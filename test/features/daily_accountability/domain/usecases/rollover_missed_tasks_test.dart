import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/app/sync/app_sync_controller.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_log_event_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

import 'activity_execution_fixture.dart';

void main() {
  late ActivityExecutionTestHarness h;

  setUp(() async {
    h = await ActivityExecutionTestHarness.create();
  });

  tearDown(() => h.dispose());

  group('Phase 5.3: Overdue missed-task rollover and AppSync integration', () {
    test(
      'rolls over >200 overdue tasks atomically, preserves mixed resolved states, habit tasks, and prior chains',
      () async {
        const today = LocalDate(2026, 6, 15);
        final yesterday = today.addDays(-1);
        final overdueTasks = List<DailyTask>.generate(
          205,
          (i) => h.buildTask(
            id: 'overdue-$i',
            localDate: today.addDays(-1 - (i % 5)),
            slotIndex: i,
          ),
        );
        final mixedResolved = [
          h.buildTask(
            id: 'past-completed',
            localDate: yesterday,
            slotIndex: 400,
            status: DailyTaskStatus.completed,
          ),
          h.buildTask(
            id: 'past-partial',
            localDate: yesterday,
            slotIndex: 401,
            status: DailyTaskStatus.partiallyCompleted,
          ),
          h.buildTask(
            id: 'past-skipped',
            localDate: yesterday,
            slotIndex: 402,
            status: DailyTaskStatus.intentionallySkipped,
          ),
          h.buildTask(
            id: 'past-habit-overdue',
            localDate: yesterday,
            sourceType: ActivitySourceType.habit,
            sourceId: 'hab-1',
            slotIndex: 0,
          ),
          h.buildTask(id: 'today-open', localDate: today, slotIndex: 500),
          h.buildTask(
            id: 'future-open',
            localDate: today.addDays(1),
            slotIndex: 501,
          ),
        ];
        await h.dailyRepo.ensureTasksIdempotently([
          ...overdueTasks,
          ...mixedResolved,
        ]);

        // Create a resolved -> reverted (back to inProgress) task before midnight
        // so rollover must supersede its reverted log instead of leaving a broken chain.
        await h.dailyRepo.ensureTasksIdempotently([
          h.buildTask(
            id: 'midnight-reverted',
            localDate: yesterday,
            slotIndex: 600,
          ),
        ]);
        h.clock.localToday = yesterday;
        await h.completeTask(taskId: 'midnight-reverted');
        final revYesterday = await h.reverseTask.returnToInProgress(
          taskId: 'midnight-reverted',
        );
        expect(revYesterday.task.status, DailyTaskStatus.inProgress);

        // Cross midnight to 2026-06-15.
        h.clock.localToday = today;
        final rolloverResult = await h.rolloverMissed.rolloverOverdueTasks();
        // 205 resolution + 1 habit + 1 midnight-reverted = 207
        expect(rolloverResult.markedMissedCount, 207);

        expect(
          (await h.dailyRepo.getTaskById('past-completed'))?.status,
          DailyTaskStatus.completed,
        );
        expect(
          (await h.dailyRepo.getTaskById('past-partial'))?.status,
          DailyTaskStatus.partiallyCompleted,
        );
        expect(
          (await h.dailyRepo.getTaskById('past-skipped'))?.status,
          DailyTaskStatus.intentionallySkipped,
        );
        expect(
          (await h.dailyRepo.getTaskById('past-habit-overdue'))?.status,
          DailyTaskStatus.missed,
        );
        expect(
          (await h.dailyRepo.getTaskById('today-open'))?.status,
          DailyTaskStatus.notStarted,
        );
        expect(
          (await h.dailyRepo.getTaskById('future-open'))?.status,
          DailyTaskStatus.notStarted,
        );

        final rolledLogs = await h.dailyRepo.getActivityLogsForTask(
          'midnight-reverted',
        );
        expect(rolledLogs, hasLength(3));
        expect(rolledLogs.first.eventType, ActivityLogEventType.missed);
        expect(rolledLogs.first.supersedesLogId, revYesterday.activityLog!.id);
        expect(rolledLogs.first.isCurrent, isTrue);

        // Repeat rollover pass is idempotent (0 updates).
        final secondPass = await h.rolloverMissed.rolloverOverdueTasks();
        expect(secondPass.markedMissedCount, 0);

        // Direct markTaskMissed works on single overdue task too.
        await h.dailyRepo.ensureTasksIdempotently([
          h.buildTask(
            id: 'single-overdue',
            localDate: yesterday,
            slotIndex: 700,
          ),
        ]);
        final single = await h.rolloverMissed.markTaskMissed(
          taskId: 'single-overdue',
        );
        expect(single.task.status, DailyTaskStatus.missed);
        expect(single.activityLog?.eventType, ActivityLogEventType.missed);
      },
    );

    test(
      'AppSyncController runs rollover on startup and resume using refreshed IANA timezone date',
      () async {
        final tzService = SwitchingTestTimezoneService();
        // UTC 2026-06-15 21:00Z -> Asia/Kolkata is 2026-06-16 02:30 (local date June 16).
        var currentLocalDate = const LocalDate(2026, 6, 16);
        final syncClock = SystemAppClock(
          nowUtcBuilder: () => DateTime.utc(2026, 6, 15, 21, 0),
          localDateBuilder: () => currentLocalDate,
        );
        await h.dailyRepo.ensureTasksIdempotently([
          h.buildTask(
            id: 'yesterday-sync-task',
            localDate: const LocalDate(2026, 6, 15),
            slotIndex: 0,
          ),
          h.buildTask(
            id: 'today-sync-task',
            localDate: const LocalDate(2026, 6, 16),
            slotIndex: 0,
          ),
        ]);

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(h.db),
            appTimezoneServiceProvider.overrideWithValue(tzService),
            systemAppClockProvider.overrideWithValue(syncClock),
          ],
        );
        addTearDown(container.dispose);

        final startupState = await container
            .read(appSyncControllerProvider.notifier)
            .triggerStartupSync();
        expect(startupState.hasSucceeded, isTrue);
        expect(syncClock.currentTimezoneName(), 'Asia/Kolkata');
        expect(
          (await h.dailyRepo.getTaskById('yesterday-sync-task'))?.status,
          DailyTaskStatus.missed,
        );
        expect(
          (await h.dailyRepo.getTaskById('today-sync-task'))?.status,
          DailyTaskStatus.notStarted,
        );

        // Advance day + switch timezone on resume -> triggers resume rollover cleanly.
        currentLocalDate = const LocalDate(2026, 6, 17);
        tzService.zone = 'America/New_York';
        final resumeState = await container
            .read(appSyncControllerProvider.notifier)
            .triggerResumeSync();
        expect(resumeState.hasSucceeded, isTrue);
        expect(syncClock.currentTimezoneName(), 'America/New_York');
        expect(
          (await h.dailyRepo.getTaskById('today-sync-task'))?.status,
          DailyTaskStatus.missed,
        );
      },
    );
  });
}
