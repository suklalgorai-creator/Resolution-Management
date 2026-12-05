import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/theme/app_theme.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/presentation/providers/daily_accountability_providers.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/presentation/providers/habit_providers.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';
import 'package:resolution_assistant/features/resolutions/presentation/screens/resolution_list_screen.dart';

final class _FixedClock implements AppClock {
  const _FixedClock(this.today);
  final LocalDate today;

  @override
  DateTime nowUtc() => DateTime.utc(today.year, today.month, today.day, 9);

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

void main() {
  testWidgets('Habits subsection creates, validates, edits, pauses, resumes, '
      'archives, and unarchives habits atomically with task sync', (
    WidgetTester tester,
  ) async {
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
            ).copyWith(textScaler: const TextScaler.linear(1.2)),
            child: child!,
          ),
          home: const ResolutionListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();

    // Create Habit with validation checks first.
    await tester.tap(find.text('Create Habit'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Habit title is required.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Habit Title *'),
      'Morning reading',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Target Qty (optional)'),
      '20',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Unit is required when target quantity is set.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Unit (if Qty set)'),
      'pages',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Expected Duration (minutes, optional)'),
      '20',
    );
    await tester.ensureVisible(find.text('Create Habit').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Habit').last);
    await tester.pumpAndSettle();

    expect(find.text('Morning reading'), findsOneWidget);
    expect(find.text('Daily • 20m • 20 pages'), findsOneWidget);

    // Verify DailyTask was synced for today via HabitScheduleSyncPort.
    final tasksBeforePause = await tester.runAsync(
      () => container
          .read(dailyAccountabilityRepositoryProvider)
          .getTasksForDate(clock.todayLocal()),
    );
    expect(tasksBeforePause?.length, 1);
    expect(tasksBeforePause?.first.titleSnapshot, 'Morning reading');

    // Edit Schedule -> change title & frequency to Every N Days.
    await tester.tap(find.text('Edit Schedule'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Habit Title *'),
      'Evening reading',
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Every N Days'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Every N Days'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save Habit Changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Habit Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Evening reading'), findsOneWidget);
    expect(find.text('Every 2 days • 20m • 20 pages'), findsOneWidget);

    // Pause -> today's unfinished task soft-cancelled.
    await tester.ensureVisible(find.text('Pause'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();
    expect(find.text('Resume'), findsOneWidget);

    final tasksWhilePaused = await tester.runAsync(
      () => container
          .read(dailyAccountabilityRepositoryProvider)
          .getTasksForDate(clock.todayLocal()),
    );
    expect(tasksWhilePaused, isEmpty);

    // Resume -> back to Active.
    await tester.ensureVisible(find.text('Resume'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resume'));
    await tester.pumpAndSettle();
    expect(find.text('Pause'), findsOneWidget);

    // Archive -> confirmation -> Unarchive.
    await tester.ensureVisible(find.text('Archive'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Archive'));
    await tester.pumpAndSettle();
    expect(find.text('Unarchive'), findsOneWidget);

    final archived = await tester.runAsync(
      () => container.read(habitRepositoryProvider).getByStatuses({
        HabitStatus.archived,
      }),
    );
    expect(archived?.single.archivedLocalDate, clock.todayLocal());

    await tester.ensureVisible(find.text('Unarchive'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unarchive'));
    await tester.pumpAndSettle();
    expect(find.text('Resume'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
