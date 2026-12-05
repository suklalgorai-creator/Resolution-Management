import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/preferences/app_preferences.dart';
import 'package:resolution_assistant/core/theme/app_theme.dart';
import 'package:resolution_assistant/core/theme/theme_mode_provider.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/profile/presentation/providers/profile_providers.dart';
import 'package:resolution_assistant/features/profile/presentation/screens/profile_screen.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _FixedClock implements AppClock {
  const _FixedClock(this.today);
  final LocalDate today;

  @override
  DateTime nowUtc() => DateTime.utc(today.year, today.month, today.day, 10);

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

void main() {
  testWidgets(
    'ProfileScreen displays local-first identity, IANA timezone, honest '
    'storage status, and updates persistent Dark/Light/System theme on 360x800 '
    'at 2.0x text scaling and 840x900 tablet',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = await SharedPreferencesAppPreferencesStore.create();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _FixedClock(LocalDate(2026, 12, 10));

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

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
          child: Consumer(
            builder: (context, ref, _) {
              final mode = ref.watch(themeModeProvider);
              return MaterialApp(
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: mode,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(2.0)),
                  child: child!,
                ),
                home: const ProfileScreen(),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify local-first identity & no fabricated claims.
      expect(find.text('Local Profile'), findsOneWidget);
      expect(find.text('Alex Rivera'), findsNothing);
      expect(find.text('Cloud synced'), findsNothing);
      expect(find.text('Local-first encrypted storage'), findsNothing);
      expect(find.text('Export personal history'), findsNothing);

      // Verify Appearance Dark / Light / System updates themeModeProvider & persists.
      await tester.scrollUntilVisible(
        find.text('Appearance'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(container.read(themeModeProvider), ThemeMode.dark);
      expect(store.getThemeMode(), ThemeMode.dark);

      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(container.read(themeModeProvider), ThemeMode.light);
      expect(store.getThemeMode(), ThemeMode.light);

      await tester.tap(find.text('System'));
      await tester.pumpAndSettle();
      expect(container.read(themeModeProvider), ThemeMode.system);
      expect(store.getThemeMode(), ThemeMode.system);

      // Verify Timezone IANA ID + human-readable label.
      await tester.scrollUntilVisible(
        find.text('IANA identifier: Asia/Kolkata'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Asia · Kolkata'), findsOneWidget);
      expect(find.text('IANA identifier: Asia/Kolkata'), findsOneWidget);
      expect(find.text('Detected'), findsOneWidget);

      // Verify honest Storage & Data + App Info sections.
      await tester.scrollUntilVisible(
        find.text('Storage & Data'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Ready (Local SQLite v4)'), findsOneWidget);
      expect(find.text('Not enabled (Offline-first)'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Local profile (No sign-in required)'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Local profile (No sign-in required)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('About App'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('1.0.0 (Build 1)'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Verify larger tablet viewport renders cleanly without overflow.
      tester.view.physicalSize = const Size(840, 900);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    },
  );

  testWidgets(
    'ProfileScreen handles fallback UTC timezone and storage error honestly',
    (WidgetTester tester) async {
      final fallbackClock = SystemAppClock(initialTimezone: null);

      final container = ProviderContainer(
        overrides: [
          appClockProvider.overrideWithValue(fallbackClock),
          profileStorageStatusProvider.overrideWith(
            (ref) async => const ProfileStorageStatus(
              isDatabaseReady: false,
              schemaVersion: null,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.dark,
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('UTC Fallback'), findsOneWidget);
      expect(find.text('IANA identifier: UTC'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Unavailable on device'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Unavailable on device'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
