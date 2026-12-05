import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/app/app.dart';
import 'package:resolution_assistant/app/router/app_router.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/preferences/app_preferences.dart';
import 'package:resolution_assistant/core/theme/design_tokens.dart';

void main() {
  testWidgets(
    'ResolutionAssistantApp boots on /today and navigates 5-tab GlassBottomNavBar with semantics',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appPreferencesStoreProvider.overrideWithValue(
            InMemoryAppPreferencesStore(initialOnboardingCompleted: true),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const ResolutionAssistantApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Default landing route is /today, with Today selected in semantics.
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.today,
      );
      for (final label in ['Home', 'Goals', 'Today', 'Progress', 'Profile']) {
        final finder = find.bySemanticsLabel(label);
        expect(finder, findsWidgets);
        final size = tester.getSize(finder.last);
        expect(size.height, greaterThanOrEqualTo(AppSizes.minTouchTarget));
      }

      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              w.properties.label == 'Today' &&
              w.properties.selected == true,
        ),
        findsOneWidget,
      );

      // Navigate through each tab.
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.home,
      );
      expect(find.text('Welcome to your calm Home'), findsOneWidget);

      await tester.tap(find.text('Goals'));
      await tester.pumpAndSettle();
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.resolutions,
      );
      expect(find.text('Resolutions'), findsOneWidget);

      await tester.tap(find.text('Progress'));
      await tester.pumpAndSettle();
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.progress,
      );
      expect(find.text('No activity analytics yet'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.profile,
      );
      expect(find.text('Local Profile'), findsOneWidget);

      // Verify /design-showcase route resolves cleanly.
      container.read(appRouterProvider).go(AppRoutes.designShowcase);
      await tester.pumpAndSettle();
      expect(find.text('Liquid Glass System'), findsOneWidget);

      expect(tester.takeException(), isNull);

      // Unmount and flush Drift's zero-duration stream cleanup timer.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    },
  );
}
