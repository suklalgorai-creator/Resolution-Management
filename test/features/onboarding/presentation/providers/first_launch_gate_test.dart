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
import 'package:resolution_assistant/features/notifications/domain/entities/notification_preferences.dart';
import 'package:resolution_assistant/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/create_or_save_draft.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _GateTestClock implements AppClock {
  const _GateTestClock(this.today);
  final LocalDate today;

  @override
  DateTime nowUtc() => DateTime.utc(today.year, today.month, today.day, 9);

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

final class _FaultyReadWriteStore implements AppPreferencesStore {
  _FaultyReadWriteStore({
    this.throwOnRead = false,
    this.throwOnWrite = false,
    bool initialCompleted = false,
  }) : _completed = initialCompleted;

  final bool throwOnRead;
  bool throwOnWrite;
  bool _completed;
  String? _draftResId;
  String? _draftHabitId;
  int writeAttempts = 0;

  @override
  bool getOnboardingCompleted() {
    if (throwOnRead) throw StateError('simulated read failure');
    return _completed;
  }

  @override
  Future<void> setOnboardingCompleted(bool completed) async {
    writeAttempts += 1;
    if (throwOnWrite) throw StateError('simulated write failure');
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
    if (throwOnWrite) throw StateError('simulated draft write failure');
    _draftResId = id;
  }

  @override
  String? getOnboardingDraftHabitId() => _draftHabitId;

  @override
  Future<void> setOnboardingDraftHabitId(String? id) async {
    if (throwOnWrite) throw StateError('simulated draft write failure');
    _draftHabitId = id;
  }

  @override
  Future<void> clearOnboardingDraftIds() async {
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
    'First-launch gate opens /onboarding on new install, blocks /today & /profile until Skip, persists before navigating, and boots to /today on restart',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final store1 = await SharedPreferencesAppPreferencesStore.create();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _GateTestClock(LocalDate(2026, 12, 5));

      final container1 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(store1),
        ],
      );

      // Seed existing user resolution in DB to verify onboarding never wipes DB.
      await container1.read(createOrSaveDraftProvider)(
        const CreateResolutionCommand(
          id: 'existing-goal-1',
          title: 'Pre-existing Goal',
          category: ResolutionCategory.personalDevelopment,
        ),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container1,
          child: const ResolutionAssistantApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Fresh install opens directly on /onboarding.
      expect(
        container1
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.onboarding,
      );
      expect(find.text('Get Started'), findsOneWidget);

      // Direct navigation to all protected routes redirects back to /onboarding.
      for (final protectedRoute in [
        AppRoutes.home,
        AppRoutes.resolutions,
        AppRoutes.today,
        AppRoutes.progress,
        AppRoutes.profile,
        AppRoutes.createResolution,
        AppRoutes.resolutionDetail('existing-goal-1'),
        AppRoutes.designShowcase,
      ]) {
        container1.read(appRouterProvider).go(protectedRoute);
        await tester.pumpAndSettle();
        expect(
          container1
              .read(appRouterProvider)
              .routeInformationProvider
              .value
              .uri
              .path,
          AppRoutes.onboarding,
          reason: '$protectedRoute must redirect to /onboarding pre-completion',
        );
      }

      // Tapping Skip persists completion then opens /today without wiping DB.
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(store1.getOnboardingCompleted(), isTrue);
      expect(
        container1
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.today,
      );
      final preserved = await container1
          .read(resolutionRepositoryProvider)
          .getById('existing-goal-1');
      expect(preserved?.title, 'Pre-existing Goal');

      await tester.pumpWidget(const SizedBox.shrink());
      container1.dispose();

      // Simulated app restart reads persisted completion flag -> boots /today.
      final store2 = await SharedPreferencesAppPreferencesStore.create();
      expect(store2.getOnboardingCompleted(), isTrue);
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

      expect(
        container2
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.today,
      );
      expect(find.text('Get Started'), findsNothing);

      // Post-completion: /onboarding redirects to /today and protected subroutes work.
      container2.read(appRouterProvider).go(AppRoutes.onboarding);
      await tester.pumpAndSettle();
      expect(
        container2
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.today,
      );

      container2
          .read(appRouterProvider)
          .go(AppRoutes.resolutionDetail('existing-goal-1'));
      await tester.pumpAndSettle();
      expect(
        container2
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.resolutionDetail('existing-goal-1'),
      );
      expect(find.text('Pre-existing Goal'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    },
  );

  testWidgets(
    'Failed preference reads fall back safely to /onboarding, failed completion writes do not falsely navigate, and repeated completion writes deduplicate',
    (WidgetTester tester) async {
      final faultyStore = _FaultyReadWriteStore(
        throwOnRead: true,
        throwOnWrite: true,
      );
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _GateTestClock(LocalDate(2026, 12, 5));

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(faultyStore),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const ResolutionAssistantApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Failed read does not trap user on a blank screen.
      expect(find.text('Get Started'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Failed completion write stays on /onboarding and surfaces an error.
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(container.read(onboardingCompletedProvider), isFalse);
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.onboarding,
      );
      expect(
        find.textContaining('Could not save onboarding completion locally'),
        findsOneWidget,
      );

      // Allow persistence write to succeed and verify single-flight completion.
      faultyStore.throwOnWrite = false;
      final beforeWrites = faultyStore.writeAttempts;
      final controller = container.read(onboardingFlowProvider.notifier);
      final results = await Future.wait([
        controller.finishOnboarding(),
        controller.finishOnboarding(),
      ]);
      await tester.pumpAndSettle();

      expect(results.where((r) => r), hasLength(1));
      expect(faultyStore.writeAttempts - beforeWrites, 1);
      expect(container.read(onboardingCompletedProvider), isTrue);
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.today,
      );
    },
  );
}
