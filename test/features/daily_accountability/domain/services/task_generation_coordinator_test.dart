import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/core/utils/weekday_mask.dart';
import 'package:resolution_assistant/features/daily_accountability/data/adapters/drift_daily_schedule_sync_adapter.dart';
import 'package:resolution_assistant/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart';
import 'package:resolution_assistant/features/daily_accountability/data/repositories/drift_daily_accountability_repository.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/activity_log.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_log_event_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/services/task_generation_coordinator.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/value_objects/daily_task_source_key.dart';
import 'package:resolution_assistant/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:resolution_assistant/features/habits/data/repositories/drift_habit_repository.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/resolutions/data/datasources/resolution_local_datasource.dart';
import 'package:resolution_assistant/features/resolutions/data/repositories/drift_resolution_repository.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_pause_record.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_schedule.dart';
import 'package:resolution_assistant/features/resolutions/domain/ports/resolution_reminder_port.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/create_or_save_draft.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/edit_resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/pause_resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/resume_resolution.dart';
import 'package:uuid/uuid.dart';

final class _MutableClock implements AppClock {
  _MutableClock({required this.today, required this.timezone});

  LocalDate today;
  String timezone;
  DateTime utcNow = DateTime.utc(2026, 6, 15, 9, 0);

  @override
  DateTime nowUtc() => utcNow;

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => timezone;
}

final class _NoopReminderPort implements ResolutionReminderPort {
  const _NoopReminderPort();

  @override
  Future<void> cancelAllReminders(String resolutionId) async {}

  @override
  Future<void> rescheduleRemindersForResolution({
    required Resolution resolution,
    ResolutionSchedule? schedule,
  }) async {}

  @override
  Future<void> scheduleResumeNudge({
    required String resolutionId,
    required DateTime triggerAtUtc,
  }) async {}
}

void main() {
  late AppDatabase db;
  late DriftResolutionRepository resolutionRepo;
  late DriftHabitRepository habitRepo;
  late DriftDailyAccountabilityRepository dailyRepo;
  late _MutableClock clock;
  late TaskGenerationCoordinator coordinator;
  late DriftDailyScheduleSyncAdapter syncAdapter;
  const uuid = Uuid();

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    resolutionRepo = DriftResolutionRepository(ResolutionLocalDataSource(db));
    habitRepo = DriftHabitRepository(HabitLocalDataSource(db));
    dailyRepo = DriftDailyAccountabilityRepository(
      DailyAccountabilityLocalDataSource(db),
    );
    clock = _MutableClock(
      today: const LocalDate(2026, 6, 15),
      timezone: 'Asia/Kolkata',
    );
    coordinator = TaskGenerationCoordinator(
      resolutionRepository: resolutionRepo,
      habitRepository: habitRepo,
      dailyRepository: dailyRepo,
      clock: clock,
      idGenerator: uuid.v7,
    );
    syncAdapter = DriftDailyScheduleSyncAdapter(
      coordinator: coordinator,
      dailyRepository: dailyRepo,
      clock: clock,
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('Flexible weekly progress maintenance', () {
    test(
      'maintains weekly buckets across 14-day window without fake daily tasks and preserves progress',
      () async {
        final createUseCase = CreateOrSaveDraft(
          repository: resolutionRepo,
          scheduleSyncPort: syncAdapter,
          reminderPort: const _NoopReminderPort(),
          clock: clock,
          idGenerator: uuid.v7,
        );
        final editUseCase = EditResolution(
          repository: resolutionRepo,
          scheduleSyncPort: syncAdapter,
          reminderPort: const _NoopReminderPort(),
          clock: clock,
          idGenerator: uuid.v7,
        );

        final created = await createUseCase(
          CreateResolutionCommand(
            id: uuid.v7(),
            title: 'Gym 3x/week',
            category: ResolutionCategory.healthFitness,
            startDate: const LocalDate(2026, 6, 15),
            activateImmediately: true,
            schedule: const ScheduleInput(
              recurrenceType: RecurrenceType.weekly,
              selectedDaysMask: WeekdayMask.allDays,
              weeklyTargetCount: 3,
            ),
          ),
        );

        // Zero daily_tasks created for flexible weekly target.
        expect(
          await dailyRepo.getTasksForSourceInRange(
            sourceType: ActivitySourceType.resolution,
            sourceId: created.id,
            range: BoundedDateRange(
              fromDate: const LocalDate(2026, 6, 15),
              toDateInclusive: const LocalDate(2026, 6, 28),
            ),
          ),
          isEmpty,
        );

        // Record an existing completed weekly ActivityLog manually in week June 15..21.
        const taskDate = LocalDate(2026, 6, 16);
        final logTask = DailyTask(
          id: uuid.v7(),
          sourceType: ActivitySourceType.resolution,
          sourceId: created.id,
          localDate: taskDate,
          titleSnapshot: created.title,
          status: DailyTaskStatus.completed,
          timezone: 'Asia/Kolkata',
          createdAtUtcMillis: 1000,
          updatedAtUtcMillis: 2000,
          completedAtUtcMillis: 2000,
        );
        await dailyRepo.recordActivityAndTransitionTask(
          updatedTask: logTask,
          newLog: ActivityLog(
            id: uuid.v7(),
            dailyTaskId: logTask.id,
            sourceType: ActivitySourceType.resolution,
            sourceId: created.id,
            loggedLocalDate: taskDate,
            eventType: ActivityLogEventType.completed,
            isCurrent: true,
            timezone: 'Asia/Kolkata',
            occurredAtUtcMillis: 2000,
            createdAtUtcMillis: 2000,
          ),
        );

        final firstRun = await coordinator.synchronizeWindow();
        final secondRun = await coordinator.synchronizeWindow();

        // June 15..28 spans two ISO weeks: June 15 & June 22 (no duplicates).
        expect(firstRun.flexibleWeeklyItems, hasLength(2));
        expect(secondRun.flexibleWeeklyItems, hasLength(2));
        expect(
          firstRun.flexibleWeeklyItems[0].weekStartMonday,
          const LocalDate(2026, 6, 15),
        );
        expect(
          firstRun.flexibleWeeklyItems[0].summaryLabel,
          'Flexible this week — 1/3 completed',
        );
        expect(
          firstRun.flexibleWeeklyItems[1].weekStartMonday,
          const LocalDate(2026, 6, 22),
        );
        expect(
          firstRun.flexibleWeeklyItems[1].summaryLabel,
          'Flexible this week — 0/3 completed',
        );

        // Update weekly target 3 -> 5 and confirm existing completion 1/5 preserved.
        await editUseCase(
          EditResolutionCommand(
            resolutionId: created.id,
            schedule: const ScheduleInput(
              recurrenceType: RecurrenceType.weekly,
              selectedDaysMask: WeekdayMask.allDays,
              weeklyTargetCount: 5,
            ),
          ),
        );
        final afterEdit = await coordinator.synchronizeWindow();
        expect(
          afterEdit.flexibleWeeklyItems.first.summaryLabel,
          'Flexible this week — 1/5 completed',
        );
      },
    );
  });

  group('Idempotency, concurrency & safe reconciliation', () {
    test(
      'is idempotent across repeated & concurrent syncs and protects completed history',
      () async {
        final createUseCase = CreateOrSaveDraft(
          repository: resolutionRepo,
          scheduleSyncPort: syncAdapter,
          reminderPort: const _NoopReminderPort(),
          clock: clock,
          idGenerator: uuid.v7,
        );

        final res = await createUseCase(
          CreateResolutionCommand(
            id: uuid.v7(),
            title: 'Read Daily',
            category: ResolutionCategory.education,
            startDate: const LocalDate(2026, 6, 15),
            activateImmediately: true,
            schedule: const ScheduleInput(
              recurrenceType: RecurrenceType.daily,
              selectedDaysMask: WeekdayMask.allDays,
            ),
          ),
        );

        await habitRepo.saveHabit(
          const Habit(
            id: 'hab-daily-1',
            title: 'Meditate',
            category: HabitCategory.mindfulness,
            status: HabitStatus.active,
            startDate: LocalDate(2026, 6, 15),
            recurrenceType: HabitRecurrenceType.daily,
            selectedDaysMask: WeekdayMask.allDays,
            timezone: 'Asia/Kolkata',
            createdAtUtcMillis: 1000,
            updatedAtUtcMillis: 1000,
          ),
        );

        final initialResTask = await dailyRepo.findTaskBySourceKey(
          DailyTaskSourceKey(
            sourceType: ActivitySourceType.resolution,
            sourceId: res.id,
            localDate: const LocalDate(2026, 6, 15),
          ),
        );
        expect(initialResTask, isNotNull);

        // Mark today's resolution task as completed with ActivityLog.
        await dailyRepo.recordActivityAndTransitionTask(
          updatedTask: initialResTask!.copyWith(
            status: DailyTaskStatus.completed,
            completedAtUtcMillis: 5000,
            updatedAtUtcMillis: 5000,
          ),
          newLog: ActivityLog(
            id: 'log-res-day1',
            dailyTaskId: initialResTask.id,
            sourceType: ActivitySourceType.resolution,
            sourceId: res.id,
            loggedLocalDate: const LocalDate(2026, 6, 15),
            eventType: ActivityLogEventType.completed,
            isCurrent: true,
            timezone: 'Asia/Kolkata',
            occurredAtUtcMillis: 5000,
            createdAtUtcMillis: 5000,
          ),
        );

        // Concurrent synchronization bursts serialize cleanly without duplicates.
        final results = await Future.wait([
          coordinator.synchronizeWindow(),
          coordinator.synchronizeWindow(),
          coordinator.synchronizeWindow(),
        ]);

        expect(
          results[0].insertedCount,
          14,
        ); // 14 habit tasks inserted on first sync
        expect(results[1].insertedCount, 0);
        expect(results[2].insertedCount, 0);

        final afterTask = await dailyRepo.getTaskById(initialResTask.id);
        expect(afterTask?.status, DailyTaskStatus.completed);
        expect(
          await dailyRepo.getActivityLogsForTask(initialResTask.id),
          hasLength(1),
        );

        // Adapter getActivityHistory maps real ActivityLog into ActivityLogSummary.
        final summaries = await syncAdapter.getActivityHistory(res.id);
        expect(summaries, hasLength(1));
        expect(summaries.single.status, DailyTaskStatus.completed);
      },
    );

    test(
      'reconciles schedule edits, pauses, resumes, deadline cuts, and habit pauses without deleting completed tasks',
      () async {
        final createUseCase = CreateOrSaveDraft(
          repository: resolutionRepo,
          scheduleSyncPort: syncAdapter,
          reminderPort: const _NoopReminderPort(),
          clock: clock,
          idGenerator: uuid.v7,
        );
        final editUseCase = EditResolution(
          repository: resolutionRepo,
          scheduleSyncPort: syncAdapter,
          reminderPort: const _NoopReminderPort(),
          clock: clock,
          idGenerator: uuid.v7,
        );
        final pauseUseCase = PauseResolution(
          repository: resolutionRepo,
          scheduleSyncPort: syncAdapter,
          reminderPort: const _NoopReminderPort(),
          clock: clock,
          idGenerator: uuid.v7,
        );
        final resumeUseCase = ResumeResolution(
          repository: resolutionRepo,
          scheduleSyncPort: syncAdapter,
          reminderPort: const _NoopReminderPort(),
          clock: clock,
          idGenerator: uuid.v7,
        );

        final res = await createUseCase(
          CreateResolutionCommand(
            id: uuid.v7(),
            title: 'Workout',
            category: ResolutionCategory.healthFitness,
            startDate: const LocalDate(2026, 6, 15),
            activateImmediately: true,
            schedule: const ScheduleInput(
              recurrenceType: RecurrenceType.daily,
              selectedDaysMask: WeekdayMask.allDays,
            ),
          ),
        );

        // Complete June 16 (future relative to June 15) and verify schedule edit keeps it!
        final june16 = (await dailyRepo.findTaskBySourceKey(
          DailyTaskSourceKey(
            sourceType: ActivitySourceType.resolution,
            sourceId: res.id,
            localDate: const LocalDate(2026, 6, 16), // Tuesday
          ),
        ))!;
        await dailyRepo.recordActivityAndTransitionTask(
          updatedTask: june16.copyWith(
            status: DailyTaskStatus.completed,
            completedAtUtcMillis: 6000,
            updatedAtUtcMillis: 6000,
          ),
          newLog: ActivityLog(
            id: 'log-june16',
            dailyTaskId: june16.id,
            sourceType: ActivitySourceType.resolution,
            sourceId: res.id,
            loggedLocalDate: const LocalDate(2026, 6, 16),
            eventType: ActivityLogEventType.completed,
            isCurrent: true,
            timezone: 'Asia/Kolkata',
            occurredAtUtcMillis: 6000,
            createdAtUtcMillis: 6000,
          ),
        );

        // Edit schedule from daily -> Mon/Wed/Fri (Tuesday June 16 & Thursday June 18 dropped).
        await editUseCase(
          EditResolutionCommand(
            resolutionId: res.id,
            schedule: const ScheduleInput(
              recurrenceType: RecurrenceType.selectedWeekdays,
              selectedDaysMask:
                  WeekdayMask.monday |
                  WeekdayMask.wednesday |
                  WeekdayMask.friday,
            ),
          ),
        );

        // Completed Tuesday June 16 + its log MUST survive; unfinished Thursday June 18 MUST be soft-cancelled!
        expect(await dailyRepo.getTaskById(june16.id), isNotNull);
        expect(await dailyRepo.getActivityLogsForTask(june16.id), hasLength(1));
        expect(
          await dailyRepo.findTaskBySourceKey(
            DailyTaskSourceKey(
              sourceType: ActivitySourceType.resolution,
              sourceId: res.id,
              localDate: const LocalDate(2026, 6, 18),
            ),
          ),
          isNull,
        );

        // Pause on June 15 cancels unfinished June 15..28 while preserving completed June 16.
        await pauseUseCase(
          PauseResolutionCommand(
            resolutionId: res.id,
            pausePolicy: PausePolicy.keepDeadline,
          ),
        );
        expect(
          await dailyRepo.findTaskBySourceKey(
            DailyTaskSourceKey(
              sourceType: ActivitySourceType.resolution,
              sourceId: res.id,
              localDate: const LocalDate(2026, 6, 17), // Wed
            ),
          ),
          isNull,
        );
        expect(await dailyRepo.getTaskById(june16.id), isNotNull);

        // Advance clock to June 17 and resume: tasks generate for June 17, 19... cleanly.
        clock.today = const LocalDate(2026, 6, 17);
        clock.utcNow = DateTime.utc(2026, 6, 17, 9, 0);
        await resumeUseCase(ResumeResolutionCommand(resolutionId: res.id));

        expect(
          await dailyRepo.findTaskBySourceKey(
            DailyTaskSourceKey(
              sourceType: ActivitySourceType.resolution,
              sourceId: res.id,
              localDate: const LocalDate(2026, 6, 17),
            ),
          ),
          isNotNull,
        );

        // Active habit edited / paused is also reconciled on synchronizeWindow.
        const habit = Habit(
          id: 'hab-rec-1',
          title: 'Walk',
          category: HabitCategory.healthFitness,
          status: HabitStatus.active,
          startDate: LocalDate(2026, 6, 17),
          recurrenceType: HabitRecurrenceType.daily,
          selectedDaysMask: WeekdayMask.allDays,
          timezone: 'Asia/Kolkata',
          createdAtUtcMillis: 1000,
          updatedAtUtcMillis: 1000,
        );
        await habitRepo.saveHabit(habit);
        await coordinator.synchronizeWindow();
        expect(
          await dailyRepo.findTaskBySourceKey(
            const DailyTaskSourceKey(
              sourceType: ActivitySourceType.habit,
              sourceId: 'hab-rec-1',
              localDate: LocalDate(2026, 6, 18),
            ),
          ),
          isNotNull,
        );

        await habitRepo.saveHabit(
          habit.copyWith(
            status: HabitStatus.archived,
            archivedAtUtcMillis: 9000,
          ),
        );
        final afterArchive = await coordinator.synchronizeWindow();
        expect(afterArchive.cancelledObsoleteCount, greaterThanOrEqualTo(14));
        expect(
          await dailyRepo.findTaskBySourceKey(
            const DailyTaskSourceKey(
              sourceType: ActivitySourceType.habit,
              sourceId: 'hab-rec-1',
              localDate: LocalDate(2026, 6, 18),
            ),
          ),
          isNull,
        );
      },
    );
  });

  group('Timezone, DST, month & year boundary generation', () {
    test(
      'handles year boundary, DST week, and timezone switches preserving history',
      () async {
        // Year boundary: Dec 25 .. Jan 7 (14 days) in America/New_York.
        clock.today = const LocalDate(2025, 12, 25);
        clock.timezone = 'America/New_York';
        clock.utcNow = DateTime.utc(2025, 12, 25, 14, 0);

        await habitRepo.saveHabit(
          const Habit(
            id: 'hab-ny',
            title: 'Journal',
            category: HabitCategory.mindfulness,
            status: HabitStatus.active,
            startDate: LocalDate(2025, 12, 25),
            recurrenceType: HabitRecurrenceType.daily,
            selectedDaysMask: WeekdayMask.allDays,
            timezone: 'America/New_York',
            createdAtUtcMillis: 1000,
            updatedAtUtcMillis: 1000,
          ),
        );

        final yearRes = await coordinator.synchronizeWindow();
        expect(yearRes.window.fromDate, const LocalDate(2025, 12, 25));
        expect(yearRes.window.toDateInclusive, const LocalDate(2026, 1, 7));
        expect(yearRes.expectedDailyTaskCount, 14);

        // Mark Dec 25 completed, then shift timezone to Asia/Kolkata & advance to DST March window.
        final dec25 = (await dailyRepo.findTaskBySourceKey(
          const DailyTaskSourceKey(
            sourceType: ActivitySourceType.habit,
            sourceId: 'hab-ny',
            localDate: LocalDate(2025, 12, 25),
          ),
        ))!;
        await dailyRepo.recordActivityAndTransitionTask(
          updatedTask: dec25.copyWith(
            status: DailyTaskStatus.completed,
            completedAtUtcMillis: 2000,
            updatedAtUtcMillis: 2000,
          ),
          newLog: ActivityLog(
            id: 'log-dec25',
            dailyTaskId: dec25.id,
            sourceType: ActivitySourceType.habit,
            sourceId: 'hab-ny',
            loggedLocalDate: const LocalDate(2025, 12, 25),
            eventType: ActivityLogEventType.completed,
            isCurrent: true,
            timezone: 'America/New_York',
            occurredAtUtcMillis: 2000,
            createdAtUtcMillis: 2000,
          ),
        );

        // US DST spring-forward week (2026-03-01 .. 2026-03-14 includes March 8).
        clock.today = const LocalDate(2026, 3, 1);
        clock.timezone = 'Asia/Kolkata';
        final dstResult = await coordinator.synchronizeWindow();
        expect(dstResult.window.dayCount, 14);
        expect(dstResult.window.toDateInclusive, const LocalDate(2026, 3, 14));
        expect(dstResult.resolvedTimezone, 'Asia/Kolkata');

        // Verify Dec 25 historical completed task kept its original timezone & status.
        final persistedDec25 = await dailyRepo.getTaskById(dec25.id);
        expect(persistedDec25?.status, DailyTaskStatus.completed);
        expect(persistedDec25?.timezone, 'America/New_York');

        // New March tasks stamped with refreshed IANA timezone.
        final march8 = await dailyRepo.findTaskBySourceKey(
          const DailyTaskSourceKey(
            sourceType: ActivitySourceType.habit,
            sourceId: 'hab-ny',
            localDate: LocalDate(2026, 3, 8),
          ),
        );
        expect(march8?.timezone, 'Asia/Kolkata');
      },
    );
  });
}
