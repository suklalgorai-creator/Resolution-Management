import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/app/app.dart';
import 'package:resolution_assistant/app/sync/app_sync_controller.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/preferences/app_preferences.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/timezone_service.dart';
import 'package:resolution_assistant/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart';
import 'package:resolution_assistant/features/daily_accountability/data/repositories/drift_daily_accountability_repository.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/repositories/daily_accountability_repository.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/services/task_generation_coordinator.dart';
import 'package:resolution_assistant/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:resolution_assistant/features/habits/data/repositories/drift_habit_repository.dart';
import 'package:resolution_assistant/features/resolutions/data/datasources/resolution_local_datasource.dart';
import 'package:resolution_assistant/features/resolutions/data/repositories/drift_resolution_repository.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

final class _OrderedSpyTimezoneService implements AppTimezoneService {
  _OrderedSpyTimezoneService(this.events);

  final List<String> events;
  String zone = 'Asia/Kolkata';

  @override
  Future<String> getLocalIanaTimezone() async => zone;

  @override
  Future<TimezoneResolutionResult> resolveLocalIanaTimezone() async {
    events.add('tz:$zone');
    return TimezoneResolutionResult(ianaTimezone: zone, isFallback: false);
  }
}

final class _FailingOnceCoordinatorRepo
    extends DriftDailyAccountabilityRepository {
  _FailingOnceCoordinatorRepo(super.localDataSource, this.events);

  final List<String> events;
  bool shouldFail = false;

  @override
  Future<ReconcileAndPersistResult> reconcileAndPersistTasks({
    required List<SourceReconciliationScope> reconciliations,
    List<SourceFullCancellationScope> fullCancelSources = const [],
    required List<DailyTask> tasksToEnsure,
    required int nowUtcMillis,
  }) async {
    events.add('sync');
    if (shouldFail) {
      throw const DomainValidationException('Simulated sync failure');
    }
    return super.reconcileAndPersistTasks(
      reconciliations: reconciliations,
      fullCancelSources: fullCancelSources,
      tasksToEnsure: tasksToEnsure,
      nowUtcMillis: nowUtcMillis,
    );
  }
}

void main() {
  late AppDatabase db;
  late List<String> events;
  late _OrderedSpyTimezoneService tzService;
  late SystemAppClock clock;
  late _FailingOnceCoordinatorRepo dailyRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    events = [];
    tzService = _OrderedSpyTimezoneService(events);
    clock = SystemAppClock();
    dailyRepo = _FailingOnceCoordinatorRepo(
      DailyAccountabilityLocalDataSource(db),
      events,
    );
  });

  tearDown(() async {
    await db.close();
  });

  ProviderContainer buildContainer() {
    final coordinator = TaskGenerationCoordinator(
      resolutionRepository: DriftResolutionRepository(
        ResolutionLocalDataSource(db),
      ),
      habitRepository: DriftHabitRepository(HabitLocalDataSource(db)),
      dailyRepository: dailyRepo,
      clock: clock,
      idGenerator: () => 'id-${events.length}',
    );
    return ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        appPreferencesStoreProvider.overrideWithValue(
          InMemoryAppPreferencesStore(initialOnboardingCompleted: true),
        ),
        appTimezoneServiceProvider.overrideWithValue(tzService),
        systemAppClockProvider.overrideWithValue(clock),
        taskGenerationCoordinatorProvider.overrideWithValue(coordinator),
      ],
    );
  }

  group('P1-3: Startup & resume synchronization recovery & ordering', () {
    test(
      'initializes timezone before sync, recovers on retry after startup & resume failures, and reports errors',
      () async {
        final reportedErrors = <FlutterErrorDetails>[];
        final oldHandler = FlutterError.onError;
        FlutterError.onError = (details) {
          reportedErrors.add(details);
        };
        addTearDown(() => FlutterError.onError = oldHandler);

        final container = buildContainer();
        addTearDown(container.dispose);

        // 1. Startup failure does not crash and reports error without permanent AsyncError lock.
        dailyRepo.shouldFail = true;
        final failedStartup = await container
            .read(appSyncControllerProvider.notifier)
            .triggerStartupSync();
        expect(failedStartup.hasFailed, isTrue);
        expect(failedStartup.errorMessage, 'Simulated sync failure');
        expect(failedStartup.attemptCount, 1);
        expect(reportedErrors, hasLength(1));
        // Verify timezone ran strictly BEFORE sync.
        expect(events, ['tz:Asia/Kolkata', 'sync']);

        // 2. Retry after startup failure succeeds cleanly.
        dailyRepo.shouldFail = false;
        final retryStartup = await container
            .read(appSyncControllerProvider.notifier)
            .triggerStartupSync();
        expect(retryStartup.hasSucceeded, isTrue);
        expect(retryStartup.attemptCount, 2);
        expect(retryStartup.lastResult?.resolvedTimezone, 'Asia/Kolkata');

        // 3. Resume failure does not escape lifecycle callback.
        dailyRepo.shouldFail = true;
        tzService.zone = 'Europe/London';
        final failedResume = await container
            .read(appSyncControllerProvider.notifier)
            .triggerResumeSync();
        expect(failedResume.hasFailed, isTrue);
        expect(reportedErrors, hasLength(2));

        // 4. Subsequent resume succeeds and refreshes timezone cleanly.
        dailyRepo.shouldFail = false;
        final okResume = await container
            .read(appSyncControllerProvider.notifier)
            .triggerResumeSync();
        expect(okResume.hasSucceeded, isTrue);
        expect(okResume.lastResult?.resolvedTimezone, 'Europe/London');

        // 5. Concurrent startup & resume calls coalesce via single-flight deduplication.
        final callsBefore = events.where((e) => e == 'sync').length;
        await Future.wait([
          container
              .read(appSyncControllerProvider.notifier)
              .triggerStartupSync(),
          container
              .read(appSyncControllerProvider.notifier)
              .triggerResumeSync(),
        ]);
        final callsAfter = events.where((e) => e == 'sync').length;
        expect(callsAfter - callsBefore, 1);
      },
    );

    testWidgets(
      'ResolutionAssistantApp handles failing resume lifecycle safely without uncaught errors',
      (tester) async {
        final reportedErrors = <FlutterErrorDetails>[];
        final oldHandler = FlutterError.onError;
        FlutterError.onError = reportedErrors.add;

        try {
          final container = buildContainer();
          addTearDown(container.dispose);

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const ResolutionAssistantApp(),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            container.read(appSyncControllerProvider).status,
            AppSyncStatus.succeeded,
          );

          // Force resume failure and fire real AppLifecycleState.resumed.
          dailyRepo.shouldFail = true;
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
          await tester.pumpAndSettle();

          expect(
            container.read(appSyncControllerProvider).status,
            AppSyncStatus.failed,
          );
          expect(reportedErrors, hasLength(1));

          // Transition through valid AppLifecycleListener states back to resumed.
          dailyRepo.shouldFail = false;
          for (final state in const [
            AppLifecycleState.inactive,
            AppLifecycleState.hidden,
            AppLifecycleState.paused,
            AppLifecycleState.hidden,
            AppLifecycleState.inactive,
            AppLifecycleState.resumed,
          ]) {
            tester.binding.handleAppLifecycleStateChanged(state);
          }
          await tester.pumpAndSettle();

          expect(
            container.read(appSyncControllerProvider).status,
            AppSyncStatus.succeeded,
          );

          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(Duration.zero);
        } finally {
          FlutterError.onError = oldHandler;
        }
      },
    );
  });
}
