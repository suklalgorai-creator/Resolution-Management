import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/preferences/app_preferences.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/core/utils/weekday_mask.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/presentation/providers/habit_providers.dart';
import 'package:resolution_assistant/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

final class _HardeningClock implements AppClock {
  const _HardeningClock(this.today);
  final LocalDate today;

  @override
  DateTime nowUtc() => DateTime.utc(today.year, today.month, today.day, 9);

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

Future<void> _seedResolution(
  ProviderContainer container, {
  required String id,
  required ResolutionStatus status,
  required String title,
}) {
  const today = LocalDate(2026, 12, 5);
  return container
      .read(resolutionRepositoryProvider)
      .saveResolution(
        resolution: Resolution(
          id: id,
          title: title,
          category: ResolutionCategory.education,
          status: status,
          startDate: today,
          timezone: 'Asia/Kolkata',
          targetValue: 10,
          targetUnit: 'items',
          createdAtUtcMillis: 1000,
          updatedAtUtcMillis: 1000,
          completedAtUtcMillis: status == ResolutionStatus.completed
              ? 2000
              : null,
          closedAtUtcMillis: status == ResolutionStatus.notAchieved
              ? 2000
              : null,
          archivedAtUtcMillis: status == ResolutionStatus.archived
              ? 2000
              : null,
        ),
      );
}

Future<void> _seedHabit(
  ProviderContainer container, {
  required String id,
  required HabitStatus status,
  required String title,
}) {
  const today = LocalDate(2026, 12, 5);
  return container
      .read(habitRepositoryProvider)
      .saveHabit(
        Habit(
          id: id,
          title: title,
          category: HabitCategory.mindfulness,
          status: status,
          startDate: today,
          recurrenceType: HabitRecurrenceType.daily,
          selectedDaysMask: WeekdayMask.allDays,
          timezone: 'Asia/Kolkata',
          createdAtUtcMillis: 1000,
          updatedAtUtcMillis: 1000,
          archivedAtUtcMillis: status == HabitStatus.archived ? 2000 : null,
          archivedLocalDate: status == HabitStatus.archived ? today : null,
        ),
      );
}

void main() {
  test(
    'Defect 1: Repeated or late restoreSavedDrafts() calls never overwrite user edits after initial startup restore',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _HardeningClock(LocalDate(2026, 12, 5));
      final store = InMemoryAppPreferencesStore(
        initialDraftResolutionId: 'res-active-1',
      );
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      await _seedResolution(
        container,
        id: 'res-active-1',
        status: ResolutionStatus.active,
        title: 'Initial Restored Goal',
      );

      final flow = container.read(onboardingFlowProvider.notifier);
      await flow.restoreSavedDrafts();
      expect(
        container.read(onboardingFlowProvider).resolutionTitle,
        'Initial Restored Goal',
      );

      // User interacts: moves to Step 3 and edits title + Habit name.
      flow.nextStep();
      flow.nextStep();
      flow.nextStep();
      flow.setResolutionTitle('User Edited Goal Title');
      flow.setHabitTitle('User Edited Habit Title');

      // Calling restoreSavedDrafts() again must not overwrite user edits.
      await flow.restoreSavedDrafts();
      final current = container.read(onboardingFlowProvider);
      expect(current.currentStep, 3);
      expect(current.resolutionTitle, 'User Edited Goal Title');
      expect(current.habitTitle, 'User Edited Habit Title');

      // Fresh install (no initial drafts) also ignores late restore calls.
      final freshStore = InMemoryAppPreferencesStore();
      final c2 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(freshStore),
        ],
      );
      addTearDown(c2.dispose);
      final f2 = c2.read(onboardingFlowProvider.notifier);
      f2.setResolutionTitle('Brand New User Input');
      await freshStore.setOnboardingDraftResolutionId('res-active-1');
      await f2.restoreSavedDrafts();
      expect(
        c2.read(onboardingFlowProvider).resolutionTitle,
        'Brand New User Input',
      );
      expect(c2.read(onboardingFlowProvider).savedResolutionId, isNull);
    },
  );

  test(
    'Defect 2: Restoration rejects archived/terminal Resolutions and archived Habits without deleting DB rows while keeping valid sibling drafts independent',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _HardeningClock(LocalDate(2026, 12, 5));

      final seed = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
        ],
      );
      await _seedResolution(
        seed,
        id: 'res-active',
        status: ResolutionStatus.active,
        title: 'Valid Active Goal',
      );
      await _seedResolution(
        seed,
        id: 'res-archived',
        status: ResolutionStatus.archived,
        title: 'Archived Goal',
      );
      await _seedResolution(
        seed,
        id: 'res-completed',
        status: ResolutionStatus.completed,
        title: 'Completed Goal',
      );
      await _seedResolution(
        seed,
        id: 'res-not-achieved',
        status: ResolutionStatus.notAchieved,
        title: 'Not Achieved Goal',
      );
      await _seedHabit(
        seed,
        id: 'habit-active',
        status: HabitStatus.active,
        title: 'Valid Active Habit',
      );
      await _seedHabit(
        seed,
        id: 'habit-archived',
        status: HabitStatus.archived,
        title: 'Archived Habit',
      );
      seed.dispose();

      // Test all 3 rejected Resolution statuses paired with a valid active Habit.
      for (final rejectedId in [
        'res-archived',
        'res-completed',
        'res-not-achieved',
      ]) {
        final store = InMemoryAppPreferencesStore(
          initialDraftResolutionId: rejectedId,
          initialDraftHabitId: 'habit-active',
        );
        final c = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            appClockProvider.overrideWithValue(clock),
            appPreferencesStoreProvider.overrideWithValue(store),
          ],
        );
        await c.read(onboardingFlowProvider.notifier).restoreSavedDrafts();
        final s = c.read(onboardingFlowProvider);
        expect(s.savedResolutionId, isNull, reason: 'Reject $rejectedId');
        expect(store.getOnboardingDraftResolutionId(), isNull);
        expect(s.savedHabit?.id, 'habit-active');
        // DB row must remain untouched!
        expect(
          await c.read(resolutionRepositoryProvider).getById(rejectedId),
          isNotNull,
        );
        c.dispose();
      }

      // Test archived Habit paired with valid active Resolution.
      final storeArchivedHabit = InMemoryAppPreferencesStore(
        initialDraftResolutionId: 'res-active',
        initialDraftHabitId: 'habit-archived',
      );
      final cHabit = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(storeArchivedHabit),
        ],
      );
      addTearDown(() async {
        cHabit.dispose();
        await db.close();
      });

      await cHabit.read(onboardingFlowProvider.notifier).restoreSavedDrafts();
      final sHabit = cHabit.read(onboardingFlowProvider);
      expect(sHabit.savedHabit, isNull);
      expect(storeArchivedHabit.getOnboardingDraftHabitId(), isNull);
      expect(sHabit.savedResolutionId, 'res-active');
      expect(
        await cHabit
            .read(habitRepositoryProvider)
            .getHabitById('habit-archived'),
        isNotNull,
      );
    },
  );
}
