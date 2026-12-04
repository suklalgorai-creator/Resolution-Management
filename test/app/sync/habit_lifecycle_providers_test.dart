import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/app/sync/app_sync_controller.dart';
import 'package:resolution_assistant/app/sync/habit_lifecycle_providers.dart';
import 'package:resolution_assistant/app/sync/rollover_source_eligibility_adapter.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/core/utils/timezone_service.dart';
import 'package:resolution_assistant/core/utils/weekday_mask.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/value_objects/daily_task_source_key.dart';
import 'package:resolution_assistant/features/daily_accountability/presentation/providers/daily_accountability_providers.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit_lifecycle_result.dart';
import 'package:resolution_assistant/features/habits/domain/ports/habit_schedule_sync_port.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/archive_habit.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/pause_habit.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/resume_habit.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/unarchive_habit.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

final class _FixedTzService implements AppTimezoneService {
  const _FixedTzService();

  @override
  Future<String> getLocalIanaTimezone() async => 'Asia/Kolkata';

  @override
  Future<TimezoneResolutionResult> resolveLocalIanaTimezone() async =>
      const TimezoneResolutionResult(
        ianaTimezone: 'Asia/Kolkata',
        isFallback: false,
      );
}

final class _FlakyPort implements HabitScheduleSyncPort {
  _FlakyPort(this._delegate);

  final HabitScheduleSyncPort _delegate;
  bool failNext = false;

  @override
  Future<T> runSerializedMutation<T>(Future<T> Function() action) =>
      _delegate.runSerializedMutation(action);

  @override
  Future<int> cancelFutureTasks({
    required String habitId,
    required LocalDate fromDate,
    required int nowUtcMillis,
  }) async {
    if (failNext) {
      failNext = false;
      throw StateError('Simulated port failure');
    }
    return _delegate.cancelFutureTasks(
      habitId: habitId,
      fromDate: fromDate,
      nowUtcMillis: nowUtcMillis,
    );
  }

  @override
  Future<HabitTaskSyncCounts> syncHabitFromDate({
    required Habit habit,
    required LocalDate fromDate,
    required int nowUtcMillis,
  }) => _delegate.syncHabitFromDate(
    habit: habit,
    fromDate: fromDate,
    nowUtcMillis: nowUtcMillis,
  );
}

Habit _buildHabit(String id) => Habit(
  id: id,
  title: 'Read Book',
  category: HabitCategory.learning,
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
  late DateTime currentUtc;
  late LocalDate currentToday;
  late SystemAppClock clock;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    currentUtc = DateTime.utc(2026, 6, 15, 9);
    currentToday = const LocalDate(2026, 6, 15);
    clock = SystemAppClock(
      initialTimezone: 'Asia/Kolkata',
      nowUtcBuilder: () => currentUtc,
      localDateBuilder: () => currentToday,
    );
  });

  tearDown(() => db.close());

  ProviderContainer makeContainer({List<Object> extraOverrides = const []}) {
    return ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        appTimezoneServiceProvider.overrideWithValue(const _FixedTzService()),
        systemAppClockProvider.overrideWithValue(clock),
        ...extraOverrides.cast(),
      ],
    );
  }

  group('Phase 5.4 Batch 4 — Habit lifecycle & rollover providers', () {
    test(
      'resolves singletons lazily with zero DB writes at construction and supports overrides',
      () async {
        final container = makeContainer();
        addTearDown(container.dispose);

        final pause = container.read(pauseHabitProvider);
        final resume = container.read(resumeHabitProvider);
        final archive = container.read(archiveHabitProvider);
        final unarchive = container.read(unarchiveHabitProvider);
        final syncPort = container.read(habitScheduleSyncPortProvider);
        final syncAdapter = container.read(
          driftHabitScheduleSyncAdapterProvider,
        );
        final eligibilityPort = container.read(
          rolloverSourceEligibilityPortProvider,
        );

        expect(pause, isA<PauseHabit>());
        expect(resume, isA<ResumeHabit>());
        expect(archive, isA<ArchiveHabit>());
        expect(unarchive, isA<UnarchiveHabit>());
        expect(identical(syncPort, syncAdapter), isTrue);
        expect(eligibilityPort, isA<RolloverSourceEligibilityAdapter>());

        expect(
          identical(
            container.read(habitRepositoryProvider),
            container.read(habitRepositoryProvider),
          ),
          isTrue,
        );
        expect(
          identical(
            container.read(taskGenerationCoordinatorProvider),
            container.read(taskGenerationCoordinatorProvider),
          ),
          isTrue,
        );
        expect(identical(container.read(appDatabaseProvider), db), isTrue);

        // Construction must be side-effect free.
        expect(await db.select(db.habits).get(), isEmpty);
        expect(await db.select(db.dailyTasks).get(), isEmpty);

        // Override check: overriding habitScheduleSyncPortProvider flows cleanly.
        final customContainer = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            habitScheduleSyncPortProvider.overrideWithValue(syncPort),
          ],
        );
        addTearDown(customContainer.dispose);
        expect(
          identical(
            customContainer.read(habitScheduleSyncPortProvider),
            syncPort,
          ),
          isTrue,
        );
      },
    );

    test(
      'executes Pause -> Archive -> Unarchive -> Resume and production AppSyncController rollover through providers',
      () async {
        final container = makeContainer();
        addTearDown(container.dispose);

        final habitRepo = container.read(habitRepositoryProvider);
        final dailyRepo = container.read(dailyAccountabilityRepositoryProvider);
        await habitRepo.saveHabit(_buildHabit('hab-p'));

        // Startup sync generates 14-day tasks for active Habit cleanly.
        final startupState = await container
            .read(appSyncControllerProvider.notifier)
            .triggerStartupSync();
        expect(startupState.hasSucceeded, isTrue);

        // Pause via provider cancels 14 future tasks cleanly.
        final pauseRes = await container.read(pauseHabitProvider)(
          const PauseHabitCommand(habitId: 'hab-p'),
        );
        expect(pauseRes.habit.status, HabitStatus.paused);
        expect(pauseRes.cancelledTaskCount, 14);

        // Seed overdue tasks to verify production RolloverMissedTasks adapter wiring:
        // June 14 (pre-pause) -> missed; June 15 (paused) -> soft-cancelled;
        // Resolution June 14 -> missed.
        await dailyRepo.ensureTasksIdempotently([
          const DailyTask(
            id: 'dt-pre-pause',
            sourceType: ActivitySourceType.habit,
            sourceId: 'hab-p',
            localDate: LocalDate(2026, 6, 14),
            slotIndex: 0,
            titleSnapshot: 'Read Book',
            status: DailyTaskStatus.notStarted,
            timezone: 'Asia/Kolkata',
            createdAtUtcMillis: 1000,
            updatedAtUtcMillis: 1000,
          ),
          const DailyTask(
            id: 'dt-in-pause',
            sourceType: ActivitySourceType.habit,
            sourceId: 'hab-p',
            localDate: LocalDate(2026, 6, 15),
            slotIndex: 0,
            titleSnapshot: 'Read Book',
            status: DailyTaskStatus.notStarted,
            timezone: 'Asia/Kolkata',
            createdAtUtcMillis: 1000,
            updatedAtUtcMillis: 1000,
          ),
          const DailyTask(
            id: 'dt-res-overdue',
            sourceType: ActivitySourceType.resolution,
            sourceId: 'res-1',
            localDate: LocalDate(2026, 6, 14),
            slotIndex: 0,
            titleSnapshot: 'Resolution Task',
            status: DailyTaskStatus.notStarted,
            timezone: 'Asia/Kolkata',
            createdAtUtcMillis: 1000,
            updatedAtUtcMillis: 1000,
          ),
        ]);

        // Advance day to June 16 and trigger resume sync via AppSyncController.
        currentUtc = DateTime.utc(2026, 6, 16, 9);
        currentToday = const LocalDate(2026, 6, 16);
        final resumeSync = await container
            .read(appSyncControllerProvider.notifier)
            .triggerResumeSync();
        expect(resumeSync.hasSucceeded, isTrue);

        expect(
          (await dailyRepo.getTaskById('dt-pre-pause'))?.status,
          DailyTaskStatus.missed,
        );
        expect(await dailyRepo.getTaskById('dt-in-pause'), isNull);
        expect(
          (await dailyRepo.getTaskById('dt-res-overdue'))?.status,
          DailyTaskStatus.missed,
        );

        // Archive -> Unarchive -> Resume via providers (`[F-3]`).
        final arch = await container.read(archiveHabitProvider)(
          const ArchiveHabitCommand(habitId: 'hab-p'),
        );
        expect(arch.habit.archivedLocalDate, const LocalDate(2026, 6, 16));

        final unarch = await container.read(unarchiveHabitProvider)(
          const UnarchiveHabitCommand(habitId: 'hab-p'),
        );
        expect(unarch.habit.status, HabitStatus.paused);
        expect(unarch.habit.archivedLocalDate, isNull);
        expect(unarch.pauseRecord, isNull);

        final resumed = await container.read(resumeHabitProvider)(
          const ResumeHabitCommand(habitId: 'hab-p'),
        );
        expect(resumed.habit.status, HabitStatus.active);
        expect(resumed.generatedTaskCount, 14);
        final regeneratedToday = await dailyRepo.findTaskBySourceKey(
          const DailyTaskSourceKey(
            sourceType: ActivitySourceType.habit,
            sourceId: 'hab-p',
            localDate: LocalDate(2026, 6, 16),
          ),
        );
        expect(regeneratedToday, isNotNull);
      },
    );

    test(
      'propagates dependency failure cleanly without leaving partial state or poisoning later calls',
      () async {
        late _FlakyPort flakyPort;
        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            appTimezoneServiceProvider.overrideWithValue(
              const _FixedTzService(),
            ),
            systemAppClockProvider.overrideWithValue(clock),
            habitScheduleSyncPortProvider.overrideWith((ref) {
              flakyPort = _FlakyPort(
                ref.watch(driftHabitScheduleSyncAdapterProvider),
              );
              return flakyPort;
            }),
          ],
        );
        addTearDown(container.dispose);

        final habitRepo = container.read(habitRepositoryProvider);
        await habitRepo.saveHabit(_buildHabit('hab-fail'));

        final pauseUseCase = container.read(pauseHabitProvider);
        flakyPort.failNext = true;
        await expectLater(
          pauseUseCase(const PauseHabitCommand(habitId: 'hab-fail')),
          throwsStateError,
        );
        expect(
          (await habitRepo.getHabitById('hab-fail'))?.status,
          HabitStatus.active,
        );
        expect(await habitRepo.getOpenPause('hab-fail'), isNull);

        // Subsequent execution succeeds cleanly.
        final recovered = await container.read(pauseHabitProvider)(
          const PauseHabitCommand(habitId: 'hab-fail'),
        );
        expect(recovered.habit.status, HabitStatus.paused);
      },
    );
  });
}
