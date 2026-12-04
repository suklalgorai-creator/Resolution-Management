import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/core/utils/weekday_mask.dart';
import 'package:resolution_assistant/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart';
import 'package:resolution_assistant/features/daily_accountability/data/repositories/drift_daily_accountability_repository.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/activity_log.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_log_event_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/repositories/daily_accountability_repository.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/services/flexible_weekly_progress_generator.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/services/task_generation_coordinator.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/value_objects/daily_task_source_key.dart';
import 'package:resolution_assistant/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:resolution_assistant/features/habits/data/repositories/drift_habit_repository.dart';
import 'package:resolution_assistant/features/resolutions/data/datasources/resolution_local_datasource.dart';
import 'package:resolution_assistant/features/resolutions/data/repositories/drift_resolution_repository.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_schedule.dart';
import 'package:uuid/uuid.dart';

final class _FakeClock implements AppClock {
  _FakeClock(this.today);

  LocalDate today;
  String timezone = 'Asia/Kolkata';

  @override
  DateTime nowUtc() => DateTime.utc(today.year, today.month, today.day, 9);

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => timezone;
}

DailyTask _dailyTask({
  required String id,
  required String resolutionId,
  required LocalDate date,
  DailyTaskStatus status = DailyTaskStatus.notStarted,
  double? plannedQuantity,
  int? completedAt,
}) {
  return DailyTask(
    id: id,
    sourceType: ActivitySourceType.resolution,
    sourceId: resolutionId,
    localDate: date,
    titleSnapshot: 'Task $id',
    plannedQuantity: plannedQuantity,
    status: status,
    timezone: 'Asia/Kolkata',
    createdAtUtcMillis: 1000,
    updatedAtUtcMillis: 1000,
    completedAtUtcMillis: completedAt,
  );
}

ActivityLog _completedLog({
  required String id,
  required String taskId,
  required String resolutionId,
  required LocalDate date,
  int occurredAt = 2000,
}) {
  return ActivityLog(
    id: id,
    dailyTaskId: taskId,
    sourceType: ActivitySourceType.resolution,
    sourceId: resolutionId,
    loggedLocalDate: date,
    eventType: ActivityLogEventType.completed,
    isCurrent: true,
    timezone: 'Asia/Kolkata',
    occurredAtUtcMillis: occurredAt,
    createdAtUtcMillis: occurredAt,
  );
}

void main() {
  late AppDatabase db;
  late DriftResolutionRepository resolutionRepo;
  late DriftHabitRepository habitRepo;
  late DriftDailyAccountabilityRepository dailyRepo;
  late _FakeClock clock;
  late TaskGenerationCoordinator coordinator;
  late FlexibleWeeklyProgressGenerator weeklyGenerator;
  const uuid = Uuid();

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    resolutionRepo = DriftResolutionRepository(ResolutionLocalDataSource(db));
    habitRepo = DriftHabitRepository(HabitLocalDataSource(db));
    dailyRepo = DriftDailyAccountabilityRepository(
      DailyAccountabilityLocalDataSource(db),
    );
    clock = _FakeClock(const LocalDate(2026, 6, 15));
    coordinator = TaskGenerationCoordinator(
      resolutionRepository: resolutionRepo,
      habitRepository: habitRepo,
      dailyRepository: dailyRepo,
      clock: clock,
      idGenerator: uuid.v7,
    );
    weeklyGenerator = FlexibleWeeklyProgressGenerator(dailyRepo);
  });

  tearDown(() async {
    await db.close();
  });

  group('P1-1: Atomic reconciliation and task persistence', () {
    test(
      'rolls back obsolete cancellations completely when replacement upsert fails',
      () async {
        const resId = 'res-atomic-1';
        const dKeep = LocalDate(2026, 6, 15);
        const dObsolete = LocalDate(2026, 6, 16);
        const dDone = LocalDate(2026, 6, 17);

        final keepTask = _dailyTask(
          id: 'task-keep',
          resolutionId: resId,
          date: dKeep,
        );
        final obsoleteTask = _dailyTask(
          id: 'task-obsolete',
          resolutionId: resId,
          date: dObsolete,
        );
        final completedTask = _dailyTask(
          id: 'task-done',
          resolutionId: resId,
          date: dDone,
          status: DailyTaskStatus.completed,
          completedAt: 2000,
        );

        await dailyRepo.ensureTasksIdempotently([keepTask, obsoleteTask]);
        await dailyRepo.recordActivityAndTransitionTask(
          updatedTask: completedTask,
          newLog: _completedLog(
            id: 'log-done',
            taskId: completedTask.id,
            resolutionId: resId,
            date: dDone,
          ),
        );

        // Execute atomic reconcile + persist where the replacement task fails a
        // SQLite CHECK constraint (planned_quantity > 0).
        await expectLater(
          dailyRepo.reconcileAndPersistTasks(
            reconciliations: [
              SourceReconciliationScope(
                sourceType: ActivitySourceType.resolution,
                sourceId: resId,
                fromDate: const LocalDate(2026, 6, 15),
                toDateInclusive: const LocalDate(2026, 6, 20),
                validSlots: {(dKeep, 0)},
              ),
            ],
            tasksToEnsure: [
              _dailyTask(
                id: 'new-keep',
                resolutionId: resId,
                date: dKeep,
                plannedQuantity: 10,
              ),
              _dailyTask(
                id: 'invalid-replacement',
                resolutionId: resId,
                date: const LocalDate(2026, 6, 18),
                plannedQuantity: -5, // triggers SQLite CHECK failure mid-tx
              ),
            ],
            nowUtcMillis: 5000,
          ),
          throwsA(isA<SqliteException>()),
        );

        // Rollback proof: obsoleteTask was NOT cancelled, keepTask unchanged,
        // completedTask & ActivityLog untouched, invalid-replacement absent.
        final afterObsolete = await dailyRepo.getTaskById('task-obsolete');
        expect(afterObsolete, isNotNull);
        expect(afterObsolete?.isDeleted, isFalse);

        final afterKeep = await dailyRepo.getTaskById('task-keep');
        expect(afterKeep?.plannedQuantity, isNull);

        expect(
          (await dailyRepo.getTaskById('task-done'))?.status,
          DailyTaskStatus.completed,
        );
        expect(
          await dailyRepo.getActivityLogsForTask('task-done'),
          hasLength(1),
        );
        expect(await dailyRepo.getTaskById('invalid-replacement'), isNull);

        // Subsequent valid run commits cleanly and remains idempotent.
        final valid = await dailyRepo.reconcileAndPersistTasks(
          reconciliations: [
            SourceReconciliationScope(
              sourceType: ActivitySourceType.resolution,
              sourceId: resId,
              fromDate: const LocalDate(2026, 6, 15),
              toDateInclusive: const LocalDate(2026, 6, 20),
              validSlots: {(dKeep, 0)},
            ),
          ],
          tasksToEnsure: [
            _dailyTask(
              id: 'new-keep-2',
              resolutionId: resId,
              date: dKeep,
              plannedQuantity: 10,
            ),
          ],
          nowUtcMillis: 6000,
        );
        expect(valid.cancelledObsoleteCount, 1);
        expect(await dailyRepo.getTaskById('task-obsolete'), isNull);
        expect((await dailyRepo.getTaskById('task-keep'))?.plannedQuantity, 10);
        expect(
          (await dailyRepo.getTaskById('task-done'))?.status,
          DailyTaskStatus.completed,
        );
        expect(
          await dailyRepo.getActivityLogsForTask('task-done'),
          hasLength(1),
        );
      },
    );
  });

  group('P1-2: Flexible weekly progress scoping & mid-week transitions', () {
    Future<void> seedCompletedDay({
      required String resId,
      required LocalDate date,
      required String logId,
    }) async {
      final t = _dailyTask(
        id: 't-$logId',
        resolutionId: resId,
        date: date,
        status: DailyTaskStatus.completed,
        completedAt: 2000,
      );
      await dailyRepo.recordActivityAndTransitionTask(
        updatedTask: t,
        newLog: _completedLog(
          id: logId,
          taskId: t.id,
          resolutionId: resId,
          date: date,
        ),
      );
    }

    test(
      'fixed daily -> flexible weekly mid-week excludes prior fixed daily completions',
      () async {
        const resId = 'res-daily-to-flex';
        final res = const Resolution(
          id: resId,
          title: 'Midweek Switch To Flex',
          category: ResolutionCategory.healthFitness,
          status: ResolutionStatus.active,
          startDate: LocalDate(2026, 6, 15), // Mon
          firstActivatedLocalDate: LocalDate(2026, 6, 15),
          timezone: 'Asia/Kolkata',
          createdAtUtcMillis: 1000,
          updatedAtUtcMillis: 1000,
        );
        final schedDaily = const ResolutionSchedule(
          id: 's-daily',
          resolutionId: resId,
          recurrenceType: RecurrenceType.daily,
          selectedDaysMask: WeekdayMask.allDays,
          effectiveFrom: LocalDate(2026, 6, 15),
          effectiveTo: LocalDate(2026, 6, 17), // Mon-Wed
          createdAtUtcMillis: 1000,
        );

        await resolutionRepo.saveResolution(
          resolution: res,
          initialSchedule: schedDaily,
        );
        final coordResult = await coordinator.synchronizeWindow();
        expect(coordResult.insertedCount, 3);
        expect(coordResult.flexibleWeeklyItems, isEmpty);

        // Switch daily -> flex effective Thu June 18 and seed Monday (fixed) & Friday (flex).
        const res2Id = 'res-daily-to-flex-clean';
        const res2 = Resolution(
          id: res2Id,
          title: 'Switch Daily->Flex',
          category: ResolutionCategory.healthFitness,
          status: ResolutionStatus.active,
          startDate: LocalDate(2026, 6, 15),
          firstActivatedLocalDate: LocalDate(2026, 6, 15),
          timezone: 'Asia/Kolkata',
          createdAtUtcMillis: 1000,
          updatedAtUtcMillis: 1000,
        );
        // Seed Monday (fixed daily) & Friday (flexible) completions.
        await seedCompletedDay(
          resId: res2Id,
          date: const LocalDate(2026, 6, 15), // Mon fixed-daily
          logId: 'log-mon',
        );
        await seedCompletedDay(
          resId: res2Id,
          date: const LocalDate(2026, 6, 19), // Fri flexible
          logId: 'log-fri',
        );

        final weekly = await weeklyGenerator.buildForResolutions(
          sources: [
            (
              resolution: res2,
              schedules: [
                schedDaily.copyWith(),
                const ResolutionSchedule(
                  id: 's-flex-2',
                  resolutionId: res2Id,
                  recurrenceType: RecurrenceType.weekly,
                  selectedDaysMask: WeekdayMask.allDays,
                  weeklyTargetCount: 3,
                  effectiveFrom: LocalDate(2026, 6, 18),
                  createdAtUtcMillis: 2000,
                ),
              ],
              pauseHistory: const [],
            ),
          ],
          window: BoundedDateRange(
            fromDate: const LocalDate(2026, 6, 15),
            toDateInclusive: const LocalDate(2026, 6, 21),
          ),
          today: const LocalDate(2026, 6, 19),
        );

        expect(weekly, hasLength(1));
        expect(weekly.single.targetCount, 3);
        // Only Friday June 19 counted; Monday June 15 fixed-daily log excluded!
        expect(weekly.single.completedCount, 1);
        expect(
          weekly.single.summaryLabel,
          'Flexible this week — 1/3 completed',
        );
      },
    );

    test(
      'flexible weekly -> fixed daily mid-week removes stale flexible bucket while keeping previous week',
      () async {
        const resId = 'res-flex-to-daily';
        final res = const Resolution(
          id: resId,
          title: 'Flex Then Daily',
          category: ResolutionCategory.education,
          status: ResolutionStatus.active,
          startDate: LocalDate(2026, 6, 8), // Prev Mon
          firstActivatedLocalDate: LocalDate(2026, 6, 8),
          timezone: 'Asia/Kolkata',
          createdAtUtcMillis: 1000,
          updatedAtUtcMillis: 1000,
        );
        final schedules = [
          const ResolutionSchedule(
            id: 's-prev-flex',
            resolutionId: resId,
            recurrenceType: RecurrenceType.weekly,
            selectedDaysMask: WeekdayMask.allDays,
            weeklyTargetCount: 2,
            effectiveFrom: LocalDate(2026, 6, 8),
            effectiveTo: LocalDate(
              2026,
              6,
              17,
            ), // covers prev week + Mon-Wed of current week
            createdAtUtcMillis: 1000,
          ),
          const ResolutionSchedule(
            id: 's-curr-daily',
            resolutionId: resId,
            recurrenceType: RecurrenceType.daily,
            selectedDaysMask: WeekdayMask.allDays,
            effectiveFrom: LocalDate(2026, 6, 18), // Thu-Sun fixed daily
            createdAtUtcMillis: 2000,
          ),
        ];

        await seedCompletedDay(
          resId: resId,
          date: const LocalDate(2026, 6, 9), // Prev week Tue
          logId: 'prev-1',
        );
        await seedCompletedDay(
          resId: resId,
          date: const LocalDate(2026, 6, 12), // Prev week Fri
          logId: 'prev-2',
        );
        await seedCompletedDay(
          resId: resId,
          date: const LocalDate(2026, 6, 15), // Current week Mon
          logId: 'curr-mon',
        );

        final items = await weeklyGenerator.buildForResolutions(
          sources: [
            (resolution: res, schedules: schedules, pauseHistory: const []),
          ],
          window: BoundedDateRange(
            fromDate: const LocalDate(2026, 6, 8),
            toDateInclusive: const LocalDate(2026, 6, 21),
          ),
          today: const LocalDate(2026, 6, 19),
        );

        // Previous week June 8-14 retains 2/2; current week June 15-21 has NO stale flexible bucket!
        expect(items, hasLength(1));
        expect(items.single.weekStartMonday, const LocalDate(2026, 6, 8));
        expect(items.single.summaryLabel, 'Flexible this week — 2/2 completed');
      },
    );

    test(
      'handles mid-week activation, multiple flexible versions in one week, and repeated idempotent runs',
      () async {
        const resId = 'res-multi-ver';
        final res = const Resolution(
          id: resId,
          title: 'Midweek Activation + Multi Versions',
          category: ResolutionCategory.education,
          status: ResolutionStatus.active,
          startDate: LocalDate(2026, 6, 15),
          // Activated Wednesday June 17 -> Mon/Tue excluded even if logs exist
          firstActivatedLocalDate: LocalDate(2026, 6, 17),
          timezone: 'Asia/Kolkata',
          createdAtUtcMillis: 1000,
          updatedAtUtcMillis: 1000,
        );
        final schedules = [
          const ResolutionSchedule(
            id: 'v1-daily',
            resolutionId: resId,
            recurrenceType: RecurrenceType.daily,
            selectedDaysMask: WeekdayMask.allDays,
            effectiveFrom: LocalDate(2026, 6, 15),
            effectiveTo: LocalDate(2026, 6, 17), // Wed still daily
            createdAtUtcMillis: 1000,
          ),
          const ResolutionSchedule(
            id: 'v2-flex-2',
            resolutionId: resId,
            recurrenceType: RecurrenceType.weekly,
            selectedDaysMask: WeekdayMask.allDays,
            weeklyTargetCount: 2,
            effectiveFrom: LocalDate(2026, 6, 18),
            effectiveTo: LocalDate(2026, 6, 19), // Thu-Fri flex 2
            createdAtUtcMillis: 2000,
          ),
          const ResolutionSchedule(
            id: 'v3-flex-4',
            resolutionId: resId,
            recurrenceType: RecurrenceType.weekly,
            selectedDaysMask: WeekdayMask.allDays,
            weeklyTargetCount: 4,
            effectiveFrom: LocalDate(2026, 6, 20), // Sat-Sun flex 4
            createdAtUtcMillis: 3000,
          ),
        ];

        await seedCompletedDay(
          resId: resId,
          date: const LocalDate(
            2026,
            6,
            16,
          ), // Tue before activation -> excluded
          logId: 'mv-tue',
        );
        await seedCompletedDay(
          resId: resId,
          date: const LocalDate(
            2026,
            6,
            17,
          ), // Wed still fixed-daily -> excluded
          logId: 'mv-wed',
        );
        await seedCompletedDay(
          resId: resId,
          date: const LocalDate(2026, 6, 18), // Thu under flex-2 -> included
          logId: 'mv-thu',
        );
        await seedCompletedDay(
          resId: resId,
          date: const LocalDate(2026, 6, 20), // Sat under flex-4 -> included
          logId: 'mv-sat',
        );

        final range = BoundedDateRange(
          fromDate: const LocalDate(2026, 6, 15),
          toDateInclusive: const LocalDate(2026, 6, 21),
        );

        final first = await weeklyGenerator.buildForResolutions(
          sources: [
            (resolution: res, schedules: schedules, pauseHistory: const []),
          ],
          window: range,
          today: const LocalDate(2026, 6, 20),
        );
        final second = await weeklyGenerator.buildForResolutions(
          sources: [
            (resolution: res, schedules: schedules, pauseHistory: const []),
          ],
          window: range,
          today: const LocalDate(2026, 6, 20),
        );

        expect(first, hasLength(1));
        expect(second, hasLength(1));
        expect(first.single.targetCount, 4);
        expect(first.single.completedCount, 2); // Only Thu (6/18) + Sat (6/20)
        expect(
          second.single.summaryLabel,
          'Flexible this week — 2/4 completed',
        );

        // All 4 historical ActivityLogs remain preserved in the database.
        expect(
          await dailyRepo.getActivityLogsForTask('t-mv-tue'),
          hasLength(1),
        );
        expect(
          await dailyRepo.getActivityLogsForTask('t-mv-wed'),
          hasLength(1),
        );
        expect(
          await dailyRepo.getActivityLogsForTask('t-mv-thu'),
          hasLength(1),
        );
        expect(
          await dailyRepo.getActivityLogsForTask('t-mv-sat'),
          hasLength(1),
        );
      },
    );
  });
}
