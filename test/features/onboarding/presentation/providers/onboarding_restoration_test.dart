import 'package:drift/native.dart';
import 'package:flutter/material.dart';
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
import 'package:resolution_assistant/features/notifications/domain/entities/notification_preferences.dart';
import 'package:resolution_assistant/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_schedule.dart';
import 'package:resolution_assistant/features/resolutions/domain/ports/daily_schedule_sync_port.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/create_or_save_draft.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

final class _RestorationClock implements AppClock {
  const _RestorationClock(this.today);
  final LocalDate today;

  @override
  DateTime nowUtc() => DateTime.utc(today.year, today.month, today.day, 8);

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

final class _SelectivePrefsStore implements AppPreferencesStore {
  _SelectivePrefsStore({
    this.throwOnResWrite = false,
    this.throwOnHabitWrite = false,
    this.throwOnResRead = false,
    this.throwOnHabitRead = false,
    this.draftResId,
    this.draftHabitId,
  });

  bool throwOnResWrite;
  bool throwOnHabitWrite;
  bool throwOnResRead;
  bool throwOnHabitRead;
  String? draftResId;
  String? draftHabitId;
  bool completed = false;

  @override
  bool getOnboardingCompleted() => completed;
  @override
  Future<void> setOnboardingCompleted(bool value) async => completed = value;
  @override
  String? getOnboardingDraftResolutionId() {
    if (throwOnResRead) throw StateError('res_read_error');
    return draftResId;
  }

  @override
  Future<void> setOnboardingDraftResolutionId(String? id) async {
    if (throwOnResWrite) throw StateError('res_write_error');
    draftResId = id;
  }

  @override
  String? getOnboardingDraftHabitId() {
    if (throwOnHabitRead) throw StateError('habit_read_error');
    return draftHabitId;
  }

  @override
  Future<void> setOnboardingDraftHabitId(String? id) async {
    if (throwOnHabitWrite) throw StateError('habit_write_error');
    draftHabitId = id;
  }

  @override
  Future<void> clearOnboardingDraftIds() async {
    draftResId = null;
    draftHabitId = null;
  }

  @override
  ThemeMode getThemeMode() => ThemeMode.dark;
  @override
  Future<void> setThemeMode(ThemeMode mode) async {}
  @override
  NotificationPreferences getNotificationPreferences() =>
      NotificationPreferences.defaults();
  @override
  Future<void> setNotificationPreferences(NotificationPreferences p) async {}
}

final class _SwitchableSyncPort implements DailyScheduleSyncPort {
  _SwitchableSyncPort(this._inner);

  final DailyScheduleSyncPort _inner;
  bool failSync = false;

  @override
  Future<void> syncTasksForResolution({
    required Resolution resolution,
    required ResolutionSchedule schedule,
    required LocalDate fromDate,
    required LocalDate toDateInclusive,
  }) {
    if (failSync) throw StateError('sync_failed');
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
    'Draft preference write failures prevent unsafe DB writes for Resolution and Habit and allow safe retry',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _RestorationClock(LocalDate(2026, 12, 5));
      final prefs = _SelectivePrefsStore(
        throwOnResWrite: true,
        throwOnHabitWrite: true,
      );

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final flow = container.read(onboardingFlowProvider.notifier);
      flow.nextStep();
      flow.nextStep();
      flow.nextStep(); // Step 3
      flow.setResolutionTitle('Persist First Goal');

      expect(await flow.saveResolutionAndContinue(), isFalse);
      expect(container.read(onboardingFlowProvider).currentStep, 3);
      expect(
        await container.read(resolutionRepositoryProvider).getByStatuses({
          ResolutionStatus.active,
          ResolutionStatus.draft,
        }),
        isEmpty,
      );

      prefs.throwOnResWrite = false;
      expect(await flow.saveResolutionAndContinue(), isTrue);
      final savedResId = container
          .read(onboardingFlowProvider)
          .savedResolutionId;
      expect(savedResId, isNotNull);
      expect(prefs.draftResId, savedResId);

      flow.setHabitTitle('Persist First Habit');
      expect(await flow.saveHabitAndContinue(), isFalse);
      expect(container.read(onboardingFlowProvider).currentStep, 4);
      expect(
        await container.read(habitRepositoryProvider).getActiveHabits(),
        isEmpty,
      );

      prefs.throwOnHabitWrite = false;
      expect(await flow.saveHabitAndContinue(), isTrue);
      final savedHabit = container.read(onboardingFlowProvider).savedHabit;
      expect(savedHabit, isNotNull);
      expect(prefs.draftHabitId, savedHabit!.id);
    },
  );

  test(
    'Post-commit Resolution sync failure followed by restart restores same ID and retries sync cleanly without duplicate rows',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _RestorationClock(LocalDate(2026, 12, 5));
      final prefs = _SelectivePrefsStore();

      final container1 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(prefs),
          dailyScheduleSyncPortProvider.overrideWith(
            (ref) => _SwitchableSyncPort(
              DriftDailyScheduleSyncAdapter(
                coordinator: ref.watch(taskGenerationCoordinatorProvider),
                dailyRepository: ref.watch(
                  dailyAccountabilityRepositoryProvider,
                ),
                clock: ref.watch(appClockProvider),
              ),
            )..failSync = true,
          ),
        ],
      );

      final flow1 = container1.read(onboardingFlowProvider.notifier);
      flow1.nextStep();
      flow1.nextStep();
      flow1.nextStep();
      flow1.setResolutionTitle('Sync Recovery Goal');
      expect(await flow1.saveResolutionAndContinue(), isFalse);
      final committedId = container1
          .read(onboardingFlowProvider)
          .savedResolutionId!;
      container1.dispose();

      final container2 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(() async {
        container2.dispose();
        await db.close();
      });

      final flow2 = container2.read(onboardingFlowProvider.notifier);
      await flow2.restoreSavedDrafts();
      final restored = container2.read(onboardingFlowProvider);
      expect(restored.savedResolutionId, committedId);
      expect(restored.resolutionNeedsSyncRetry, isTrue);

      flow2.nextStep();
      flow2.nextStep();
      flow2.nextStep();
      expect(await flow2.saveResolutionAndContinue(), isTrue);
      expect(
        container2.read(onboardingFlowProvider).resolutionNeedsSyncRetry,
        isFalse,
      );
      final allRes = await container2
          .read(resolutionRepositoryProvider)
          .getByStatuses({ResolutionStatus.active});
      expect(allRes.map((r) => r.id).toList(), [committedId]);
      final tasks = await container2
          .read(dailyAccountabilityRepositoryProvider)
          .getTasksForDate(const LocalDate(2026, 12, 5));
      expect(tasks.where((t) => t.sourceId == committedId), isNotEmpty);
    },
  );

  test(
    'Independent restoration handles missing IDs, single-record states, partial read failures, and existing users without misattribution',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _RestorationClock(LocalDate(2026, 12, 5));

      final seedContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
        ],
      );
      await seedContainer.read(createOrSaveDraftProvider)(
        const CreateResolutionCommand(
          id: 'existing-user-res',
          title: 'Existing User Goal',
          category: ResolutionCategory.career,
        ),
      );
      await seedContainer.read(createOrSaveDraftProvider)(
        const CreateResolutionCommand(
          id: 'onb-res-1',
          title: 'Onboarding Goal Only',
          category: ResolutionCategory.education,
        ),
      );
      await seedContainer
          .read(habitActionControllerProvider)
          .saveHabit(
            habitId: 'onb-habit-1',
            input: const HabitFormInput(
              title: 'Onboarding Habit Only',
              category: HabitCategory.mindfulness,
              recurrenceType: HabitRecurrenceType.customInterval,
              intervalDays: 3,
            ),
          );
      seedContainer.dispose();

      // Case A: Resolution read throws while Habit read succeeds.
      final c1 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(
            _SelectivePrefsStore(
              throwOnResRead: true,
              draftHabitId: 'onb-habit-1',
            ),
          ),
        ],
      );
      await c1.read(onboardingFlowProvider.notifier).restoreSavedDrafts();
      expect(c1.read(onboardingFlowProvider).savedResolutionId, isNull);
      expect(c1.read(onboardingFlowProvider).savedHabit?.id, 'onb-habit-1');
      c1.dispose();

      // Case B: Habit read throws while Resolution read succeeds.
      final c2 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(
            _SelectivePrefsStore(
              draftResId: 'onb-res-1',
              throwOnHabitRead: true,
            ),
          ),
        ],
      );
      await c2.read(onboardingFlowProvider.notifier).restoreSavedDrafts();
      expect(c2.read(onboardingFlowProvider).savedResolutionId, 'onb-res-1');
      expect(c2.read(onboardingFlowProvider).savedHabit, isNull);
      c2.dispose();

      // Case C: Missing IDs clear stale refs safely and retry with new IDs.
      final prefsMissing = _SelectivePrefsStore(
        draftResId: 'deleted-res',
        draftHabitId: 'deleted-habit',
      );
      final c3 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(prefsMissing),
        ],
      );
      final f3 = c3.read(onboardingFlowProvider.notifier);
      await f3.restoreSavedDrafts();
      expect(prefsMissing.draftResId, isNull);
      expect(prefsMissing.draftHabitId, isNull);

      f3.nextStep();
      f3.nextStep();
      f3.nextStep();
      f3.setResolutionTitle('Fresh After Stale');
      expect(await f3.saveResolutionAndContinue(), isTrue);
      expect(prefsMissing.draftResId, isNot('deleted-res'));
      expect(prefsMissing.draftResId, isNotNull);

      f3.setHabitTitle('Fresh Habit After Stale');
      expect(await f3.saveHabitAndContinue(), isTrue);
      expect(prefsMissing.draftHabitId, isNot('deleted-habit'));
      expect(prefsMissing.draftHabitId, isNotNull);
      expect(
        (await c3
                .read(resolutionRepositoryProvider)
                .getById('existing-user-res'))
            ?.title,
        'Existing User Goal',
      );
      c3.dispose();
      await db.close();
    },
  );
}
