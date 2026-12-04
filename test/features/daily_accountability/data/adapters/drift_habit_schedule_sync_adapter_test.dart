import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/core/utils/weekday_mask.dart';
import 'package:resolution_assistant/features/daily_accountability/data/adapters/drift_habit_schedule_sync_adapter.dart';
import 'package:resolution_assistant/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart';
import 'package:resolution_assistant/features/daily_accountability/data/repositories/drift_daily_accountability_repository.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/repositories/daily_accountability_repository.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/services/task_generation_coordinator.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/value_objects/daily_task_source_key.dart';
import 'package:resolution_assistant/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:resolution_assistant/features/habits/data/repositories/drift_habit_repository.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/pause_habit.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/resume_habit.dart';
import 'package:resolution_assistant/features/resolutions/data/datasources/resolution_local_datasource.dart';
import 'package:resolution_assistant/features/resolutions/data/repositories/drift_resolution_repository.dart';
import 'package:uuid/uuid.dart';

final class _TestClock implements AppClock {
  _TestClock({required this.today, required this.utcNow});

  LocalDate today;
  DateTime utcNow;

  @override
  DateTime nowUtc() => utcNow.toUtc();

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

/// Real Drift repository subclass adding optional post-write fault injection
/// inside the active SQLite transaction zone.
final class _FaultInjectingDailyRepo
    extends DriftDailyAccountabilityRepository {
  _FaultInjectingDailyRepo(super.localDataSource);

  bool failAfterCancel = false;
  bool failAfterReconcile = false;

  @override
  Future<int> cancelUnfinishedFutureTasks({
    required ActivitySourceType sourceType,
    required String sourceId,
    required LocalDate fromDate,
    required int nowUtcMillis,
  }) async {
    final count = await super.cancelUnfinishedFutureTasks(
      sourceType: sourceType,
      sourceId: sourceId,
      fromDate: fromDate,
      nowUtcMillis: nowUtcMillis,
    );
    if (failAfterCancel) throw StateError('Injected failure after cancel');
    return count;
  }

  @override
  Future<ReconcileAndPersistResult> reconcileAndPersistTasks({
    required List<SourceReconciliationScope> reconciliations,
    List<SourceFullCancellationScope> fullCancelSources = const [],
    required List<DailyTask> tasksToEnsure,
    required int nowUtcMillis,
  }) async {
    final res = await super.reconcileAndPersistTasks(
      reconciliations: reconciliations,
      fullCancelSources: fullCancelSources,
      tasksToEnsure: tasksToEnsure,
      nowUtcMillis: nowUtcMillis,
    );
    if (failAfterReconcile) {
      throw StateError('Injected failure after reconcile');
    }
    return res;
  }
}

Habit _buildHabit(String id) => Habit(
  id: id,
  title: 'Morning Walk',
  category: HabitCategory.healthFitness,
  status: HabitStatus.active,
  startDate: const LocalDate(2026, 6, 1),
  recurrenceType: HabitRecurrenceType.daily,
  selectedDaysMask: WeekdayMask.allDays,
  timezone: 'Asia/Kolkata',
  createdAtUtcMillis: 1000,
  updatedAtUtcMillis: 1000,
);

void main() {
  late AppDatabase db;
  late DriftHabitRepository habitRepo;
  late _FaultInjectingDailyRepo dailyRepo;
  late _TestClock clock;
  late TaskGenerationCoordinator coordinator;
  late DriftHabitScheduleSyncAdapter adapter;
  late PauseHabit pauseHabit;
  late ResumeHabit resumeHabit;
  const uuid = Uuid();

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    habitRepo = DriftHabitRepository(HabitLocalDataSource(db));
    dailyRepo = _FaultInjectingDailyRepo(
      DailyAccountabilityLocalDataSource(db),
    );
    clock = _TestClock(
      today: const LocalDate(2026, 6, 15),
      utcNow: DateTime.utc(2026, 6, 15, 9),
    );
    coordinator = TaskGenerationCoordinator(
      resolutionRepository: DriftResolutionRepository(
        ResolutionLocalDataSource(db),
      ),
      habitRepository: habitRepo,
      dailyRepository: dailyRepo,
      clock: clock,
      idGenerator: uuid.v7,
    );
    adapter = DriftHabitScheduleSyncAdapter(coordinator: coordinator);
    pauseHabit = PauseHabit(
      habitRepository: habitRepo,
      scheduleSyncPort: adapter,
      clock: clock,
      idGenerator: uuid.v7,
    );
    resumeHabit = ResumeHabit(
      habitRepository: habitRepo,
      scheduleSyncPort: adapter,
      clock: clock,
    );
  });

  tearDown(() => db.close());

  group('Phase 5.4 Batch 3 — Coordinator & DriftHabitScheduleSyncAdapter', () {
    test(
      '[B1-2] enforces single serialized lock ownership, FIFO ordering, failure recovery, and re-entrancy rejection',
      () async {
        final habit = _buildHabit('hab-lock');

        await expectLater(
          () => coordinator.cancelHabitFutureTasksUnserialized(
            habitId: habit.id,
            fromDate: const LocalDate(2026, 6, 15),
            nowUtcMillis: 1000,
          ),
          throwsStateError,
        );
        await expectLater(
          () => adapter.syncHabitFromDate(
            habit: habit,
            fromDate: const LocalDate(2026, 6, 15),
            nowUtcMillis: 1000,
          ),
          throwsStateError,
        );

        expect(coordinator.isHoldingSerializedLock, isFalse);
        await expectLater(
          adapter.runSerializedMutation(() async {
            expect(coordinator.isHoldingSerializedLock, isTrue);
            return coordinator.synchronizeWindow();
          }),
          throwsStateError,
        );
        expect(coordinator.isHoldingSerializedLock, isFalse);

        final order = <String>[];
        final f1 = adapter.runSerializedMutation<void>(() async {
          order.add('1-start');
          await Future<void>.delayed(const Duration(milliseconds: 10));
          order.add('1-fail');
          throw StateError('transient failure');
        });
        final f2 = adapter.runSerializedMutation<int>(() async {
          order.add('2-run');
          return 42;
        });

        await expectLater(f1, throwsStateError);
        expect(await f2, 42);
        expect(order, ['1-start', '1-fail', '2-run']);
      },
    );

    test(
      'executes concurrent window sync + PauseHabit + ResumeHabit cleanly, preserves completed tasks, and rolls back on real DB failure',
      () async {
        final habit = _buildHabit('hab-sync');
        await habitRepo.saveHabit(habit);
        await coordinator.synchronizeWindow(horizonDays: 5);

        final todayTask = await dailyRepo.findTaskBySourceKey(
          const DailyTaskSourceKey(
            sourceType: ActivitySourceType.habit,
            sourceId: 'hab-sync',
            localDate: LocalDate(2026, 6, 15),
          ),
        );
        expect(todayTask, isNotNull);
        await dailyRepo.saveOrUpdateTask(
          todayTask!.copyWith(
            status: DailyTaskStatus.completed,
            completedAtUtcMillis: 1500,
            updatedAtUtcMillis: 1500,
          ),
        );

        final pauseRes = await pauseHabit(
          const PauseHabitCommand(habitId: 'hab-sync'),
        );
        expect(pauseRes.cancelledTaskCount, 4);
        expect(
          (await dailyRepo.getTaskById(todayTask.id))?.status,
          DailyTaskStatus.completed,
        );

        // Failed PauseHabit / ResumeHabit sync rolls back real SQLite mutations cleanly.
        dailyRepo.failAfterCancel = true;
        await expectLater(
          pauseHabit(
            const PauseHabitCommand(habitId: 'hab-sync', idempotent: true),
          ),
          throwsStateError,
        );
        dailyRepo.failAfterCancel = false;

        clock.today = const LocalDate(2026, 6, 17);
        clock.utcNow = DateTime.utc(2026, 6, 17, 9);
        dailyRepo.failAfterReconcile = true;
        await expectLater(
          resumeHabit(const ResumeHabitCommand(habitId: 'hab-sync')),
          throwsStateError,
        );
        dailyRepo.failAfterReconcile = false;
        expect(
          (await habitRepo.getHabitById('hab-sync'))?.status,
          HabitStatus.paused,
        );
        expect(await habitRepo.getOpenPause('hab-sync'), isNotNull);
        expect(
          await dailyRepo.getTasksForSourceInRange(
            sourceType: ActivitySourceType.habit,
            sourceId: 'hab-sync',
            range: BoundedDateRange(
              fromDate: const LocalDate(2026, 6, 17),
              toDateInclusive: const LocalDate(2026, 6, 30),
            ),
          ),
          isEmpty,
        );

        await Future.wait([
          coordinator.synchronizeWindow(horizonDays: 4),
          resumeHabit(const ResumeHabitCommand(habitId: 'hab-sync')),
          pauseHabit(const PauseHabitCommand(habitId: 'hab-sync')),
          resumeHabit(const ResumeHabitCommand(habitId: 'hab-sync')),
        ]);
        expect(
          (await habitRepo.getHabitById('hab-sync'))?.status,
          HabitStatus.active,
        );
        final activeTasks = await dailyRepo.getTasksForSourceInRange(
          sourceType: ActivitySourceType.habit,
          sourceId: 'hab-sync',
          range: BoundedDateRange(
            fromDate: const LocalDate(2026, 6, 17),
            toDateInclusive: const LocalDate(2026, 6, 30),
          ),
        );
        expect(activeTasks.length, 14);
      },
    );
  });
}
