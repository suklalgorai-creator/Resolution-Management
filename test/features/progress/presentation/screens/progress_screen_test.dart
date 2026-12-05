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
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/value_objects/daily_task_source_key.dart';
import 'package:resolution_assistant/features/progress/domain/entities/progress_summary.dart';
import 'package:resolution_assistant/features/progress/presentation/providers/progress_providers.dart';
import 'package:resolution_assistant/features/progress/presentation/screens/progress_screen.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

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

ProgressAnalyticsSummary _populatedSummary(
  LocalDate today,
  ProgressPeriod period,
) {
  const stats = PeriodActivityStats(
    eligibleCount: 5,
    completedCount: 4,
    partialCount: 1,
    skippedCount: 0,
    missedCount: 0,
    remainingCount: 0,
    percent: 80.0,
  );
  return ProgressAnalyticsSummary(
    today: today,
    period: period,
    periodRange: period.currentRange(today),
    periodStats: stats,
    previousPeriodPercent: 70.0,
    deltaPercent: 10.0,
    dailyStats: stats,
    weeklyStats: stats,
    monthlyStats: stats,
    resolutionMilestonePercent: 50.0,
    completedMilestones: 2,
    totalMilestones: 4,
    habitConsistencyPercent: 80.0,
    habitCompletedCount: 4,
    habitEligibleCount: 5,
    flexibleWeeklyTargetTotal: 3,
    flexibleWeeklyCompletedTotal: 2,
    flexibleWeeklyPercent: 66.7,
    flexibleWeeklyItems: const [
      FlexibleWeeklyProgress(
        resolutionId: 'r1',
        title: 'Run 10K',
        weekStartMonday: LocalDate(2026, 12, 7),
        targetCount: 3,
        completedCount: 2,
      ),
    ],
    goalItems: const [
      SourceProgressSummary(
        sourceId: 'r1',
        sourceType: ActivitySourceType.resolution,
        title: 'Read 12 Books',
        completedCount: 2,
        eligibleCount: 2,
        percent: 50.0,
        subtitle: '2/4 milestones',
      ),
    ],
    habitItems: const [
      SourceProgressSummary(
        sourceId: 'h1',
        sourceType: ActivitySourceType.habit,
        title: 'Morning Walk',
        completedCount: 4,
        eligibleCount: 5,
        percent: 80.0,
        subtitle: '4/5 done',
      ),
    ],
    heatmapDays: List.generate(
      30,
      (i) => HeatmapDaySummary(
        date: today.addDays(i - 29),
        completedCount: 1,
        partialCount: 0,
        skippedCount: 0,
        missedCount: 0,
        eligibleCount: 1,
        ratio: 1.0,
        isToday: i == 29,
      ),
    ),
    recentActivities: [
      RecentActivityEntry(
        taskId: 't1',
        title: 'Morning Walk',
        sourceType: ActivitySourceType.habit,
        localDate: today,
        status: DailyTaskStatus.completed,
      ),
    ],
  );
}

void main() {
  testWidgets(
    'ProgressScreen handles loading, error/retry, and empty states cleanly',
    (WidgetTester tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _FixedClock(LocalDate(2026, 12, 10));
      final completer = Completer<ProgressAnalyticsSummary>();

      final loadingContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          progressAnalyticsProvider.overrideWith((ref) => completer.future),
        ],
      );
      addTearDown(() async {
        if (!completer.isCompleted) {
          completer.complete(
            _populatedSummary(clock.todayLocal(), ProgressPeriod.weekly),
          );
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
            home: const ProgressScreen(),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Error -> Retry -> Empty DB state.
      var shouldFail = true;
      final retryContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          progressAnalyticsProvider.overrideWith((ref) async {
            if (shouldFail) throw Exception('load_failed');
            return ProgressAnalyticsSummary(
              today: clock.todayLocal(),
              period: ProgressPeriod.weekly,
              periodRange: ProgressPeriod.weekly.currentRange(
                clock.todayLocal(),
              ),
              periodStats: const PeriodActivityStats(
                eligibleCount: 0,
                completedCount: 0,
                partialCount: 0,
                skippedCount: 0,
                missedCount: 0,
                remainingCount: 0,
                percent: null,
              ),
              previousPeriodPercent: null,
              deltaPercent: null,
              dailyStats: const PeriodActivityStats(
                eligibleCount: 0,
                completedCount: 0,
                partialCount: 0,
                skippedCount: 0,
                missedCount: 0,
                remainingCount: 0,
                percent: null,
              ),
              weeklyStats: const PeriodActivityStats(
                eligibleCount: 0,
                completedCount: 0,
                partialCount: 0,
                skippedCount: 0,
                missedCount: 0,
                remainingCount: 0,
                percent: null,
              ),
              monthlyStats: const PeriodActivityStats(
                eligibleCount: 0,
                completedCount: 0,
                partialCount: 0,
                skippedCount: 0,
                missedCount: 0,
                remainingCount: 0,
                percent: null,
              ),
              resolutionMilestonePercent: null,
              completedMilestones: 0,
              totalMilestones: 0,
              habitConsistencyPercent: null,
              habitCompletedCount: 0,
              habitEligibleCount: 0,
              flexibleWeeklyTargetTotal: 0,
              flexibleWeeklyCompletedTotal: 0,
              flexibleWeeklyPercent: null,
              flexibleWeeklyItems: const [],
              goalItems: const [],
              habitItems: const [],
              heatmapDays: List.generate(
                30,
                (i) => HeatmapDaySummary(
                  date: clock.todayLocal().addDays(i - 29),
                  completedCount: 0,
                  partialCount: 0,
                  skippedCount: 0,
                  missedCount: 0,
                  eligibleCount: 0,
                  ratio: null,
                  isToday: i == 29,
                ),
              ),
              recentActivities: const [],
            );
          }),
        ],
      );
      addTearDown(retryContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: retryContainer,
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.light,
            home: const ProgressScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Retry'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('No activity analytics yet'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    },
  );

  testWidgets(
    'ProgressScreen renders populated data on 360x800 at 2.0x text scaling '
    'and 840x900 tablet in Dark & Light themes with period switching',
    (WidgetTester tester) async {
      const today = LocalDate(2026, 12, 10);
      const clock = _FixedClock(today);

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          appClockProvider.overrideWithValue(clock),
          progressAnalyticsProvider.overrideWith((ref) async {
            final period = ref.watch(progressPeriodProvider);
            return _populatedSummary(today, period);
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
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2.0)),
              child: child!,
            ),
            home: const ProgressScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('80% this week'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('80% this week'), findsOneWidget);
      expect(find.text('+10% vs last'), findsOneWidget);
      expect(find.text('30-Day Consistency Calendar'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Resolution & Habit Breakdown'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Resolution & Habit Breakdown'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Recent Activity History'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Recent Activity History'), findsOneWidget);

      // Jump back to the top of the ListView so the period switcher is visible.
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(0.0);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Monthly').first);
      await tester.pumpAndSettle();
      expect(container.read(progressPeriodProvider), ProgressPeriod.monthly);
      await tester.scrollUntilVisible(
        find.text('80% this month'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('80% this month'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Larger tablet viewport in Light mode.
      tester.view.physicalSize = const Size(840, 900);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.light,
            home: const ProgressScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('80% this month'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
