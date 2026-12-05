import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/preferences/app_preferences.dart';
import 'package:resolution_assistant/core/theme/app_theme.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/habits/presentation/providers/habit_providers.dart';
import 'package:resolution_assistant/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

final class _FixedOnboardingClock implements AppClock {
  const _FixedOnboardingClock(this.today);
  final LocalDate today;

  @override
  DateTime nowUtc() => DateTime.utc(today.year, today.month, today.day, 8, 30);

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

Future<void> _scrollAndTap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'OnboardingScreen walks Welcome + Steps 1..7 in order, preserves inputs across Back/Continue, saves Resolution & Habit safely, and avoids deferred controls at 360x800 (2.0x text scale)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final store = InMemoryAppPreferencesStore();
      const clock = _FixedOnboardingClock(LocalDate(2026, 12, 5));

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

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.dark,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2.0)),
              child: child!,
            ),
            home: const OnboardingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Welcome entry screen (no Restore backup CTA).
      expect(
        find.text('Attempt over expectations. Consistency over perfection.'),
        findsOneWidget,
      );
      expect(find.textContaining('Restore local backup'), findsNothing);
      await _scrollAndTap(tester, find.text('Get Started'));

      // Step 1 of 7: Product Intro
      expect(find.text('Step 1 of 7'), findsOneWidget);
      expect(find.text('Calm, focused accountability.'), findsOneWidget);
      await _scrollAndTap(tester, find.text('Continue'));

      // Step 2 of 7: Personalization (in-memory only)
      expect(find.text('Step 2 of 7'), findsOneWidget);
      await _scrollAndTap(tester, find.text('Deep Work'));
      await _scrollAndTap(tester, find.text('Direct & Structured'));
      await _scrollAndTap(tester, find.text('Continue'));

      // Step 3 of 7: First Resolution validation + CreateOrSaveDraft
      expect(find.text('Step 3 of 7'), findsOneWidget);
      await _scrollAndTap(tester, find.text('Save & Continue'));
      expect(find.textContaining('Enter a resolution title'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('onboarding_resolution_title_field')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.byKey(const Key('onboarding_resolution_title_field')),
        'Read 12 Architecture Books',
      );
      await tester.enterText(
        find.byKey(const Key('onboarding_resolution_motivation_field')),
        'Sharpen system design',
      );
      await _scrollAndTap(tester, find.text('Save & Continue'));

      // Step 4 of 7: First Habit (approved frequencies only; Weekly Target & Link omitted)
      expect(find.text('Step 4 of 7'), findsOneWidget);
      expect(find.text('Weekly Target'), findsNothing);
      expect(find.text('Link to Resolution'), findsNothing);
      expect(find.text('Every N Days'), findsOneWidget);

      // Navigate Back to Step 3 and verify entered values & single DB write.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Step 3 of 7'), findsOneWidget);
      expect(find.text('Read 12 Architecture Books'), findsOneWidget);
      await _scrollAndTap(tester, find.text('Save & Continue'));

      final resolutions = await container
          .read(resolutionRepositoryProvider)
          .getByStatuses({ResolutionStatus.active});
      expect(resolutions, hasLength(1));

      // Back to Step 2 preserves temporary selections too.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 7'), findsOneWidget);
      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, 'Deep Work'))
            .selected,
        isTrue,
      );
      await _scrollAndTap(tester, find.text('Continue'));
      await _scrollAndTap(tester, find.text('Save & Continue'));

      // Step 4 validation + Habit save
      expect(find.text('Step 4 of 7'), findsOneWidget);
      await _scrollAndTap(tester, find.text('Save & Continue'));
      expect(find.textContaining('Enter a habit name'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('onboarding_habit_title_field')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.byKey(const Key('onboarding_habit_title_field')),
        'Morning Reading',
      );
      await _scrollAndTap(tester, find.text('Specific Days'));
      await _scrollAndTap(tester, find.text('Save & Continue'));

      final habits = await container
          .read(habitRepositoryProvider)
          .getActiveHabits();
      expect(habits, hasLength(1));
      expect(habits.single.title, 'Morning Reading');

      // Step 5 of 7: Optional Schedule (informational only)
      expect(find.text('Step 5 of 7'), findsOneWidget);
      expect(find.text('Daily check-in rhythm'), findsOneWidget);
      await _scrollAndTap(tester, find.text('Continue'));

      // Step 6 of 7: Read-only IANA Timezone + deferred notifications
      expect(find.text('Step 6 of 7'), findsOneWidget);
      expect(find.text('IANA identifier: Asia/Kolkata'), findsOneWidget);
      expect(find.text('Change'), findsNothing);
      await _scrollAndTap(tester, find.text('Continue'));

      // Step 7 of 7: Setup Complete uses ONLY genuinely saved data
      expect(find.text('Step 7 of 7'), findsOneWidget);
      expect(find.text('Read 12 Architecture Books'), findsOneWidget);
      expect(find.text('Morning Reading'), findsOneWidget);
      expect(find.text('Asia/Kolkata'), findsOneWidget);
      expect(find.text('Evening Schedule'), findsNothing);
      expect(tester.takeException(), isNull);

      await _scrollAndTap(tester, find.text('Go to Today'));
      expect(store.getOnboardingCompleted(), isTrue);
    },
  );

  testWidgets(
    'OnboardingScreen allows skipping Resolution & Habit, renders Light theme & 840x900 tablet cleanly without faking saved items',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(840, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _FixedOnboardingClock(LocalDate(2026, 12, 5));
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.light,
            home: const OnboardingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Skip Step 3 & Step 4
      await tester.tap(find.text('Skip for now'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip for now'));
      await tester.pumpAndSettle();

      // Advance Steps 5 & 6
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Step 7 of 7'), findsOneWidget);
      expect(find.text('Skipped for now — add in Goals'), findsNWidgets(2));
      expect(find.text('1 Resolution'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
