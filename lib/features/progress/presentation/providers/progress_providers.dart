import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../daily_accountability/domain/value_objects/daily_task_source_key.dart';
import '../../../daily_accountability/presentation/providers/daily_accountability_providers.dart';
import '../../../habits/domain/entities/habit.dart';
import '../../../habits/presentation/providers/habit_providers.dart';
import '../../../resolutions/domain/entities/resolution.dart';
import '../../../resolutions/domain/entities/resolution_milestone.dart';
import '../../../resolutions/domain/entities/resolution_pause_record.dart';
import '../../../resolutions/domain/entities/resolution_schedule.dart';
import '../../../resolutions/presentation/providers/resolution_providers.dart';
import '../../domain/calculators/progress_analytics_calculator.dart';
import '../../domain/entities/progress_summary.dart';

final class ProgressPeriodNotifier extends Notifier<ProgressPeriod> {
  @override
  ProgressPeriod build() => ProgressPeriod.weekly;

  void select(ProgressPeriod period) => state = period;
}

final progressPeriodProvider =
    NotifierProvider<ProgressPeriodNotifier, ProgressPeriod>(
      ProgressPeriodNotifier.new,
    );

final progressAnalyticsCalculatorProvider =
    Provider<ProgressAnalyticsCalculator>(
      (ref) => const ProgressAnalyticsCalculator(),
    );

final _progressActiveHabitsProvider = StreamProvider.autoDispose<List<Habit>>(
  (ref) =>
      ref.watch(habitRepositoryProvider).watchByStatuses({HabitStatus.active}),
);

final _progressTodayTasksWatchProvider = StreamProvider.autoDispose(
  (ref) => ref
      .watch(dailyAccountabilityRepositoryProvider)
      .watchTasksForDate(ref.watch(appClockProvider).todayLocal()),
);

/// Bounded, Drift-backed analytics summary for the Progress screen.
final progressAnalyticsProvider = FutureProvider.autoDispose<ProgressAnalyticsSummary>((
  ref,
) async {
  final today = ref.watch(appClockProvider).todayLocal();
  final period = ref.watch(progressPeriodProvider);
  final calculator = ref.watch(progressAnalyticsCalculatorProvider);

  // Recompute whenever active resolutions, active habits, or today's tasks change.
  ref.watch(activeResolutionsProvider);
  ref.watch(_progressActiveHabitsProvider);
  ref.watch(_progressTodayTasksWatchProvider);

  final dailyRepo = ref.watch(dailyAccountabilityRepositoryProvider);
  final resRepo = ref.watch(resolutionRepositoryProvider);
  final habitRepo = ref.watch(habitRepositoryProvider);

  final activeResolutions = await resRepo.getByStatuses({
    ResolutionStatus.active,
  });
  final activeHabits = await habitRepo.getByStatuses({HabitStatus.active});

  // Compute single bounded query range covering current + previous period and 30d heatmap.
  final prevRange = period.previousRange(today);
  final heatmapStart = today.addDays(-30);
  final queryFrom = prevRange.fromDate < heatmapStart
      ? prevRange.fromDate
      : heatmapStart;

  final tasks = await dailyRepo.getTasksInRange(
    BoundedDateRange(fromDate: queryFrom, toDateInclusive: today),
  );

  final milestonesByResolution = <String, List<ResolutionMilestone>>{};
  final flexSources =
      <
        ({
          Resolution resolution,
          List<ResolutionSchedule> schedules,
          List<ResolutionPauseRecord> pauseHistory,
        })
      >[];

  await Future.wait(
    activeResolutions.map((r) async {
      final milestones = await resRepo.getMilestones(r.id);
      milestonesByResolution[r.id] = milestones;
      final schedules = await resRepo.getSchedules(r.id);
      final pauses = await resRepo.getPauseHistory(r.id);
      flexSources.add((
        resolution: r,
        schedules: schedules,
        pauseHistory: pauses,
      ));
    }),
  );

  final flexGenerator = ref.watch(flexibleWeeklyProgressGeneratorProvider);
  final flexRange = period == ProgressPeriod.daily
      ? ProgressPeriod.weekly.currentRange(today)
      : period.currentRange(today);
  final flexItems = activeResolutions.isEmpty
      ? const <FlexibleWeeklyProgress>[]
      : await flexGenerator.buildForResolutions(
          sources: flexSources,
          window: flexRange,
          today: today,
        );

  return calculator.calculate(
    today: today,
    period: period,
    tasks: tasks,
    activeResolutions: activeResolutions,
    milestonesByResolution: milestonesByResolution,
    activeHabits: activeHabits,
    flexibleWeeklyItems: flexItems,
  );
});
