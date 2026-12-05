import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/app/app.dart';
import 'package:resolution_assistant/app/router/app_router.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/preferences/app_preferences.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/presentation/providers/habit_action_controller.dart';
import 'package:resolution_assistant/features/habits/presentation/providers/habit_providers.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_preferences.dart';
import 'package:resolution_assistant/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/create_or_save_draft.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

final class _CleanupClock implements AppClock {
  const _CleanupClock(this.today);
  final LocalDate today;

  @override
  DateTime nowUtc() => DateTime.utc(today.year, today.month, today.day, 8);

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

final class _CleanupFailStore implements AppPreferencesStore {
  _CleanupFailStore({String? draftResId, String? draftHabitId})
    : _draftResId = draftResId,
      _draftHabitId = draftHabitId;

  bool throwOnCleanup = true;
  bool _completed = false;
  String? _draftResId;
  String? _draftHabitId;

  @override
  bool getOnboardingCompleted() => _completed;

  @override
  Future<void> setOnboardingCompleted(bool completed) async {
    _completed = completed;
    if (!completed) {
      _draftResId = null;
      _draftHabitId = null;
    }
  }

  @override
  String? getOnboardingDraftResolutionId() => _draftResId;

  @override
  Future<void> setOnboardingDraftResolutionId(String? id) async {
    _draftResId = id;
  }

  @override
  String? getOnboardingDraftHabitId() => _draftHabitId;

  @override
  Future<void> setOnboardingDraftHabitId(String? id) async {
    _draftHabitId = id;
  }

  @override
  Future<void> clearOnboardingDraftIds() async {
    if (throwOnCleanup) throw StateError('cleanup_failed');
    _draftResId = null;
    _draftHabitId = null;
  }

  @override
  ThemeMode getThemeMode() => ThemeMode.dark;

  @override
  Future<void> setThemeMode(ThemeMode mode) async {}

  @override
  NotificationPreferences getNotificationPreferences() =>
      NotificationPreferences.defaults();

  @override
  Future<void> setNotificationPreferences(
    NotificationPreferences preferences,
  ) async {}
}

void main() {
  testWidgets(
    'Cleanup failure after completion still enters /today, retry succeeds, stale IDs do not reopen onboarding, and restarted widget UI restores Step 7 summary',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _CleanupClock(LocalDate(2026, 12, 5));
      final failCleanupStore = _CleanupFailStore(
        draftResId: 'stale-res-id',
        draftHabitId: 'stale-habit-id',
      );

      final container1 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(failCleanupStore),
        ],
      );

      await container1.read(createOrSaveDraftProvider)(
        const CreateResolutionCommand(
          id: 'stale-res-id',
          title: 'Kept Goal After Skip',
          category: ResolutionCategory.personalDevelopment,
        ),
      );
      await container1
          .read(habitActionControllerProvider)
          .saveHabit(
            habitId: 'stale-habit-id',
            input: const HabitFormInput(
              title: 'Kept Habit After Skip',
              category: HabitCategory.healthFitness,
              recurrenceType: HabitRecurrenceType.daily,
            ),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container1,
          child: const ResolutionAssistantApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Skip succeeds & enters /today even when draft key cleanup fails.
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(container1.read(onboardingCompletedProvider), isTrue);
      expect(
        container1
            .read(onboardingCompletedProvider.notifier)
            .hasPendingDraftCleanup,
        isTrue,
      );
      expect(
        container1
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.today,
      );
      expect(failCleanupStore.getOnboardingDraftResolutionId(), 'stale-res-id');

      failCleanupStore.throwOnCleanup = false;
      expect(
        await container1
            .read(onboardingCompletedProvider.notifier)
            .retryDraftCleanup(),
        isTrue,
      );
      expect(failCleanupStore.getOnboardingDraftResolutionId(), isNull);
      expect(failCleanupStore.getOnboardingDraftHabitId(), isNull);

      // Resetting onboarding starts cleanly without stale draft IDs.
      await failCleanupStore.setOnboardingDraftResolutionId('leaked-id');
      await failCleanupStore.setOnboardingCompleted(false);
      expect(failCleanupStore.getOnboardingDraftResolutionId(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      container1.dispose();

      // Restart with saved drafts restores Step 3, 4 & 7 and cleans up cleanly.
      final store2 = InMemoryAppPreferencesStore(
        initialDraftResolutionId: 'stale-res-id',
        initialDraftHabitId: 'stale-habit-id',
      );
      final container2 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(store2),
        ],
      );
      addTearDown(() async {
        container2.dispose();
        await db.close();
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container2,
          child: const ResolutionAssistantApp(),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> scrollTap(Finder finder) async {
        await tester.scrollUntilVisible(
          finder,
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await scrollTap(find.text('Get Started'));
      await scrollTap(find.text('Continue')); // 1 -> 2
      await scrollTap(find.text('Continue')); // 2 -> 3
      expect(find.text('Kept Goal After Skip'), findsOneWidget);
      await scrollTap(find.text('Save & Continue')); // 3 -> 4
      expect(find.text('Kept Habit After Skip'), findsOneWidget);
      await scrollTap(find.text('Save & Continue')); // 4 -> 5
      await scrollTap(find.text('Continue')); // 5 -> 6
      await scrollTap(find.text('Continue')); // 6 -> 7

      expect(find.text('Kept Goal After Skip'), findsOneWidget);
      expect(find.text('Kept Habit After Skip'), findsOneWidget);

      await scrollTap(find.text('Go to Today'));
      expect(store2.getOnboardingCompleted(), isTrue);
      expect(store2.getOnboardingDraftResolutionId(), isNull);
      expect(store2.getOnboardingDraftHabitId(), isNull);
      expect(
        (await container2
                .read(resolutionRepositoryProvider)
                .getById('stale-res-id'))
            ?.title,
        'Kept Goal After Skip',
      );
      expect(
        (await container2
                .read(habitRepositoryProvider)
                .getHabitById('stale-habit-id'))
            ?.title,
        'Kept Habit After Skip',
      );
    },
  );
}
