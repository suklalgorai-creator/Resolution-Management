import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/preferences/app_preferences.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/data/adapters/drift_daily_schedule_sync_adapter.dart';
import 'package:resolution_assistant/features/daily_accountability/presentation/providers/daily_accountability_providers.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/presentation/providers/habit_action_controller.dart';
import 'package:resolution_assistant/features/habits/presentation/providers/habit_providers.dart';
import 'package:resolution_assistant/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:resolution_assistant/features/resolutions/data/datasources/resolution_local_datasource.dart';
import 'package:resolution_assistant/features/resolutions/data/repositories/drift_resolution_repository.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_audit_event.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_milestone.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_schedule.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/target_progress_entry.dart';
import 'package:resolution_assistant/features/resolutions/domain/ports/daily_schedule_sync_port.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/create_or_save_draft.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

final class _IdempotencyClock implements AppClock {
  const _IdempotencyClock(this.today);
  final LocalDate today;

  @override
  DateTime nowUtc() => DateTime.utc(today.year, today.month, today.day, 8);

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

final class _ToggleFailResolutionRepo extends DriftResolutionRepository {
  _ToggleFailResolutionRepo(super.localDataSource);

  bool failSave = false;
  final List<String> saveIds = [];

  @override
  Future<void> saveResolution({
    required Resolution resolution,
    ResolutionSchedule? initialSchedule,
    List<ResolutionMilestone> milestones = const [],
    TargetProgressEntry? initialTargetProgress,
    ResolutionAuditEvent? auditEvent,
  }) async {
    saveIds.add(resolution.id);
    if (failSave) {
      throw StateError('simulated_pre_commit_db_failure');
    }
    return super.saveResolution(
      resolution: resolution,
      initialSchedule: initialSchedule,
      milestones: milestones,
      initialTargetProgress: initialTargetProgress,
      auditEvent: auditEvent,
    );
  }
}

final class _ToggleFailSyncPort implements DailyScheduleSyncPort {
  _ToggleFailSyncPort(this._inner);

  final DailyScheduleSyncPort _inner;
  bool failSync = false;
  int syncCalls = 0;

  @override
  Future<void> syncTasksForResolution({
    required Resolution resolution,
    required ResolutionSchedule schedule,
    required LocalDate fromDate,
    required LocalDate toDateInclusive,
  }) async {
    syncCalls += 1;
    if (failSync) {
      throw StateError('simulated_post_commit_sync_failure');
    }
    return _inner.syncTasksForResolution(
      resolution: resolution,
      schedule: schedule,
      fromDate: fromDate,
      toDateInclusive: toDateInclusive,
    );
  }

  @override
  Future<void> cancelFutureTasks({
    required String resolutionId,
    required LocalDate fromDate,
  }) =>
      _inner.cancelFutureTasks(resolutionId: resolutionId, fromDate: fromDate);

  @override
  Future<List<ActivityLogSummary>> getActivityHistory(
    String resolutionId, {
    LocalDate? fromDate,
    LocalDate? toDateInclusive,
    int limit = 500,
  }) => _inner.getActivityHistory(
    resolutionId,
    fromDate: fromDate,
    toDateInclusive: toDateInclusive,
    limit: limit,
  );
}

void main() {
  test(
    'Resolution save reuses stable pendingResolutionId on pre-commit failure, distinguishes post-commit sync failure, and retries without creating duplicate rows',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _IdempotencyClock(LocalDate(2026, 12, 5));
      final repo = _ToggleFailResolutionRepo(ResolutionLocalDataSource(db));
      late _ToggleFailSyncPort syncPort;

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(
            InMemoryAppPreferencesStore(),
          ),
          resolutionRepositoryProvider.overrideWithValue(repo),
          dailyScheduleSyncPortProvider.overrideWith((ref) {
            syncPort = _ToggleFailSyncPort(
              DriftDailyScheduleSyncAdapter(
                coordinator: ref.watch(taskGenerationCoordinatorProvider),
                dailyRepository: ref.watch(
                  dailyAccountabilityRepositoryProvider,
                ),
                clock: ref.watch(appClockProvider),
              ),
            );
            return syncPort;
          }),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final controller = container.read(onboardingFlowProvider.notifier);
      controller.nextStep(); // 1
      controller.nextStep(); // 2
      controller.nextStep(); // 3
      controller.setResolutionTitle('Practice Piano');
      controller.setResolutionTargetText('20');

      // 1. Pre-commit failure retains candidate ID and creates zero DB rows.
      repo.failSave = true;
      expect(await controller.saveResolutionAndContinue(), isFalse);
      final firstId = container
          .read(onboardingFlowProvider)
          .pendingResolutionId;
      expect(firstId, isNotNull);
      expect(repo.saveIds, [firstId]);
      expect(container.read(onboardingFlowProvider).savedResolutionId, isNull);
      expect(
        container.read(onboardingFlowProvider).resolutionError,
        contains('before committing'),
      );
      expect(await repo.getByStatuses({ResolutionStatus.active}), isEmpty);

      // 2. Next retry reuses same ID; commit succeeds, post-commit sync fails.
      repo.failSave = false;
      syncPort.failSync = true;
      expect(await controller.saveResolutionAndContinue(), isFalse);

      final afterSyncFail = container.read(onboardingFlowProvider);
      expect(afterSyncFail.pendingResolutionId, firstId);
      expect(afterSyncFail.savedResolutionId, firstId);
      expect(afterSyncFail.resolutionNeedsSyncRetry, isTrue);
      expect(afterSyncFail.currentStep, 3);
      expect(container.read(onboardingCompletedProvider), isFalse);
      expect(
        afterSyncFail.resolutionError,
        contains('scheduling daily tasks failed'),
      );
      expect(repo.saveIds, [firstId, firstId]);

      final rowsAfterFail = await repo.getByStatuses({ResolutionStatus.active});
      expect(rowsAfterFail.map((r) => r.id).toList(), [firstId]);
      final tasksBeforeRetry = await container
          .read(dailyAccountabilityRepositoryProvider)
          .getTasksForDate(const LocalDate(2026, 12, 5));
      expect(tasksBeforeRetry, isEmpty);

      // 3. Retry after sync recovery succeeds, syncs daily tasks, and keeps 1 row.
      syncPort.failSync = false;
      expect(await controller.saveResolutionAndContinue(), isTrue);

      final afterRetry = container.read(onboardingFlowProvider);
      expect(afterRetry.resolutionNeedsSyncRetry, isFalse);
      expect(afterRetry.savedResolutionId, firstId);
      expect(afterRetry.currentStep, 4);
      expect(repo.saveIds, hasLength(2));

      final finalRows = await repo.getByStatuses({ResolutionStatus.active});
      expect(finalRows.map((r) => r.id).toList(), [firstId]);
      final tasksAfterRetry = await container
          .read(dailyAccountabilityRepositoryProvider)
          .getTasksForDate(const LocalDate(2026, 12, 5));
      expect(tasksAfterRetry.where((t) => t.sourceId == firstId), isNotEmpty);

      // 4. Edited retry after post-commit sync failure also updates in place.
      controller.previousStep();
      syncPort.failSync = true;
      controller.setResolutionTitle('Practice Acoustic Guitar');
      expect(await controller.saveResolutionAndContinue(), isFalse);
      expect(
        container.read(onboardingFlowProvider).resolutionNeedsSyncRetry,
        isTrue,
      );

      syncPort.failSync = false;
      expect(await controller.saveResolutionAndContinue(), isTrue);
      final updatedRows = await repo.getByStatuses({ResolutionStatus.active});
      expect(updatedRows, hasLength(1));
      expect(updatedRows.single.id, firstId);
      expect(updatedRows.single.title, 'Practice Acoustic Guitar');
    },
  );

  test(
    'App restart after partial Resolution/Habit creation retains DB records without claiming them in summary or misidentifying pre-existing user records',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _IdempotencyClock(LocalDate(2026, 12, 5));
      final store1 = InMemoryAppPreferencesStore();

      final container1 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(store1),
        ],
      );

      // Pre-existing user records prior to onboarding session.
      await container1.read(createOrSaveDraftProvider)(
        const CreateResolutionCommand(
          id: 'pre-user-goal',
          title: 'Pre-existing User Resolution',
          category: ResolutionCategory.finance,
        ),
      );
      await container1
          .read(habitActionControllerProvider)
          .saveHabit(
            input: const HabitFormInput(
              title: 'Pre-existing User Habit',
              category: HabitCategory.mindfulness,
              recurrenceType: HabitRecurrenceType.daily,
            ),
          );

      // Partial onboarding: create 1 Resolution (Step 3) & 1 Habit (Step 4),
      // then exit/restart BEFORE completing onboarding.
      final flow1 = container1.read(onboardingFlowProvider.notifier);
      flow1.nextStep();
      flow1.nextStep();
      flow1.nextStep();
      flow1.setResolutionTitle('Onboarding Goal');
      expect(await flow1.saveResolutionAndContinue(), isTrue);
      flow1.setHabitTitle('Onboarding Habit');
      expect(await flow1.saveHabitAndContinue(), isTrue);
      container1.dispose();

      // Simulate restart with onboardingCompleted == false.
      final container2 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(store1),
        ],
      );
      addTearDown(() async {
        container2.dispose();
        await db.close();
      });

      await container2
          .read(onboardingFlowProvider.notifier)
          .restoreSavedDrafts();
      final onboardingOnRestart = container2.read(onboardingFlowProvider);
      expect(container2.read(onboardingCompletedProvider), isFalse);
      expect(onboardingOnRestart.currentStep, 0);
      // Restores exact onboarding-created Resolution & Habit while never
      // misidentifying pre-existing user records.
      expect(onboardingOnRestart.savedResolutionTitle, 'Onboarding Goal');
      expect(onboardingOnRestart.savedHabit?.title, 'Onboarding Habit');
      expect(onboardingOnRestart.savedResolutionId, isNot('pre-user-goal'));

      final allResolutions = await container2
          .read(resolutionRepositoryProvider)
          .getByStatuses({ResolutionStatus.draft, ResolutionStatus.active});
      expect(
        allResolutions.map((r) => r.title),
        containsAll(['Pre-existing User Resolution', 'Onboarding Goal']),
      );
      final allHabits = await container2
          .read(habitRepositoryProvider)
          .getByStatuses({HabitStatus.active});
      expect(
        allHabits.map((h) => h.title),
        containsAll(['Pre-existing User Habit', 'Onboarding Habit']),
      );
    },
  );
}
