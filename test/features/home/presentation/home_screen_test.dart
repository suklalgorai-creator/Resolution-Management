import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/theme/app_theme.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/home/presentation/providers/home_dashboard_providers.dart';
import 'package:resolution_assistant/features/home/presentation/screens/home_screen.dart';

HomeDashboardData _emptyData() {
  const today = LocalDate(2026, 12, 4);
  return HomeDashboardData(
    today: today,
    timezoneLabel: 'Kolkata · Assistant',
    todayDoneCount: 0,
    todayPartialCount: 0,
    todayTotalCount: 0,
    activeResolutionsCount: 0,
    completedMilestones: 0,
    totalMilestones: 0,
    topPriorityGoalTitle: null,
    activeHabitsCount: 0,
    dailyHabitsCount: 0,
    otherHabitsCount: 0,
    weekDays: List.generate(
      7,
      (i) => HomeWeekDaySummary(
        label: const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][i],
        date: const LocalDate(2026, 11, 30).addDays(i),
        doneCount: 0,
        totalCount: 0,
        isToday: i == 4,
        isFuture: i > 4,
      ),
    ),
  );
}

HomeDashboardData _populatedData() {
  return const HomeDashboardData(
    today: LocalDate(2026, 12, 4),
    timezoneLabel: 'Kolkata · Assistant',
    todayDoneCount: 1,
    todayPartialCount: 0,
    todayTotalCount: 2,
    activeResolutionsCount: 2,
    completedMilestones: 3,
    totalMilestones: 5,
    topPriorityGoalTitle: 'Read 12 Books',
    activeHabitsCount: 3,
    dailyHabitsCount: 2,
    otherHabitsCount: 1,
    weekDays: [
      HomeWeekDaySummary(
        label: 'M',
        date: LocalDate(2026, 11, 30),
        doneCount: 2,
        totalCount: 2,
        isToday: false,
        isFuture: false,
      ),
      HomeWeekDaySummary(
        label: 'T',
        date: LocalDate(2026, 12, 1),
        doneCount: 1,
        totalCount: 2,
        isToday: false,
        isFuture: false,
      ),
      HomeWeekDaySummary(
        label: 'W',
        date: LocalDate(2026, 12, 2),
        doneCount: 2,
        totalCount: 2,
        isToday: false,
        isFuture: false,
      ),
      HomeWeekDaySummary(
        label: 'T',
        date: LocalDate(2026, 12, 3),
        doneCount: 0,
        totalCount: 1,
        isToday: false,
        isFuture: false,
      ),
      HomeWeekDaySummary(
        label: 'F',
        date: LocalDate(2026, 12, 4),
        doneCount: 1,
        totalCount: 2,
        isToday: true,
        isFuture: false,
      ),
      HomeWeekDaySummary(
        label: 'S',
        date: LocalDate(2026, 12, 5),
        doneCount: 0,
        totalCount: 0,
        isToday: false,
        isFuture: true,
      ),
      HomeWeekDaySummary(
        label: 'S',
        date: LocalDate(2026, 12, 6),
        doneCount: 0,
        totalCount: 0,
        isToday: false,
        isFuture: true,
      ),
    ],
  );
}

Widget _wrapHome({
  Key? key,
  required FutureOr<HomeDashboardData> Function() builder,
  ThemeMode themeMode = ThemeMode.dark,
  double textScale = 1.0,
}) {
  return ProviderScope(
    key: key,
    overrides: [homeDashboardProvider.overrideWith((ref) => builder())],
    child: MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: const HomeScreen(),
    ),
  );
}

void main() {
  testWidgets('HomeScreen renders loading state', (tester) async {
    final completer = Completer<HomeDashboardData>();
    await tester.pumpWidget(_wrapHome(builder: () => completer.future));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('HomeScreen renders empty state cleanly', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_wrapHome(builder: _emptyData));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to your calm Home'), findsOneWidget);
    expect(find.text('Explore Goals'), findsOneWidget);
    expect(find.text('Open Today'), findsOneWidget);
  });

  testWidgets('HomeScreen renders error state and Retry button', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapHome(builder: () => throw StateError('Database unavailable')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets(
    'HomeScreen renders populated Stitch dashboard in Dark & Light at 360x800 and 840x900',
    (tester) async {
      for (final size in [const Size(360, 800), const Size(840, 900)]) {
        await tester.binding.setSurfaceSize(size);
        for (final mode in [ThemeMode.dark, ThemeMode.light]) {
          await tester.pumpWidget(
            _wrapHome(
              key: ValueKey('${size.width}-${mode.name}'),
              builder: _populatedData,
              themeMode: mode,
              textScale: size.width == 360 ? 1.5 : 1.0,
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Pace beats intensity.'), findsOneWidget);
          expect(find.text("Today's Overview"), findsOneWidget);
          expect(find.text('1 of 2 scheduled done'), findsOneWidget);
          expect(find.text('50%'), findsOneWidget);
          await tester.scrollUntilVisible(find.text('2 Active'), 200);
          expect(find.text('2 Active'), findsOneWidget);
          expect(find.text('3 of 5 milestones'), findsOneWidget);
          expect(find.text('3 Active'), findsOneWidget);
          expect(find.text('2 daily · 1 scheduled'), findsOneWidget);

          await tester.scrollUntilVisible(
            find.text('Weekly Progress Preview'),
            200,
          );
          expect(find.text('Weekly Progress Preview'), findsOneWidget);
          expect(find.text('Full Report →'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
      await tester.binding.setSurfaceSize(null);
    },
  );
}
