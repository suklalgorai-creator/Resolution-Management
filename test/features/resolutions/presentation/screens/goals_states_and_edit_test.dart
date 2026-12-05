import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/theme/app_theme.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/habits/presentation/providers/habits_list_provider.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/create_or_save_draft.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';
import 'package:resolution_assistant/features/resolutions/presentation/screens/resolution_detail_screen.dart';
import 'package:resolution_assistant/features/resolutions/presentation/screens/resolution_list_screen.dart';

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
    'Goals screen handles loading and error/retry states in Dark & Light themes',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _FixedClock(LocalDate(2026, 12, 10));
      final loadingCompleter = Completer<List<ResolutionListItemViewModel>>();

      // 1. Verify initial loading state cleanly completes to empty state.
      final loadingContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          filteredResolutionsProvider.overrideWith(
            (ref) => Stream.fromFuture(loadingCompleter.future),
          ),
        ],
      );
      addTearDown(() async {
        if (!loadingCompleter.isCompleted) {
          loadingCompleter.complete(const []);
        }
        loadingContainer.dispose();
        await db.close();
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: loadingContainer,
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.dark,
            home: const ResolutionListScreen(),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      loadingCompleter.complete(const []);
      await tester.pumpAndSettle();
      expect(find.text('Start a meaningful resolution'), findsOneWidget);

      // 2. Verify error + Retry recovery on Resolutions list in Dark theme.
      var failResolutions = true;
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          filteredResolutionsProvider.overrideWith((ref) {
            if (failResolutions) {
              return Stream<List<ResolutionListItemViewModel>>.error(
                Exception('network_unavailable'),
              );
            }
            return Stream.value(const []);
          }),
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
            home: const ResolutionListScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Retry'), findsOneWidget);
      failResolutions = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Start a meaningful resolution'), findsOneWidget);

      // Verify Habits loading -> empty state in Light theme as well.
      await tester.tap(find.text('Habits'));
      await tester.pumpAndSettle();
      expect(find.text('Build a supportive recurring habit'), findsOneWidget);

      // Test Habits error + retry override in light mode.
      var failHabits = true;
      final lightContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          filteredHabitsProvider.overrideWith((ref) {
            if (failHabits) {
              return Stream.error(Exception('habit_load_error'));
            }
            return Stream.value(const []);
          }),
        ],
      );
      addTearDown(lightContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: lightContainer,
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.light,
            home: const ResolutionListScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Habits'));
      await tester.pumpAndSettle();
      expect(find.text('Retry'), findsOneWidget);

      failHabits = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Build a supportive recurring habit'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    },
  );

  testWidgets(
    'ResolutionDetailScreen Edit flow validates inputs, supports cancel, '
    'and persists full updates via EditResolution',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _FixedClock(LocalDate(2026, 12, 10));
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

      final create = container.read(createOrSaveDraftProvider);
      await create(
        const CreateResolutionCommand(
          id: 'res-edit-1',
          title: 'Read 12 Books',
          description: 'Original scope',
          category: ResolutionCategory.education,
          priority: ResolutionPriority.medium,
          startDate: LocalDate(2026, 12, 1),
          endDate: LocalDate(2026, 12, 31),
          targetValue: 12,
          targetUnit: 'books',
          activateImmediately: true,
        ),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.dark,
            home: const ResolutionDetailScreen(resolutionId: 'res-edit-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open Edit sheet and verify validation errors + Cancel.
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Resolution'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Resolution Title *'),
        '',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Resolution title is required.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Resolution Title *'),
        'Temporary Change',
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Read 12 Books'), findsOneWidget);

      // Re-open Edit sheet, validate target errors, then submit valid changes.
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.widgetWithText(TextField, 'Target Value *'),
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Target Value *'),
        '-5',
      );
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        find.text('Target value must be a positive number.'),
        findsOneWidget,
      );

      await tester.ensureVisible(
        find.widgetWithText(TextField, 'Resolution Title *'),
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Resolution Title *'),
        'Read 24 Books',
      );
      await tester.ensureVisible(
        find.widgetWithText(TextField, 'Target Value *'),
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Target Value *'),
        '24',
      );
      await tester.ensureVisible(find.text('High Priority').last);
      await tester.tap(find.text('High Priority').last);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Read 24 Books'), findsOneWidget);
      expect(find.text('0 / 24 books'), findsOneWidget);

      final updated = await tester.runAsync(
        () =>
            container.read(resolutionRepositoryProvider).getById('res-edit-1'),
      );
      expect(updated?.title, 'Read 24 Books');
      expect(updated?.priority, ResolutionPriority.high);
      expect(updated?.targetValue, 24);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    },
  );
}
