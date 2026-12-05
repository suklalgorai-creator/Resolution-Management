import '../../../../core/utils/local_date.dart';
import '../../../daily_accountability/domain/enums/activity_source_type.dart';
import '../../../daily_accountability/domain/enums/daily_task_status.dart';
import '../../../daily_accountability/domain/policies/generation_window_policy.dart';
import '../../../daily_accountability/domain/value_objects/daily_task_source_key.dart';

enum ProgressPeriod {
  daily,
  weekly,
  monthly;

  String get label => switch (this) {
    ProgressPeriod.daily => 'Daily',
    ProgressPeriod.weekly => 'Weekly',
    ProgressPeriod.monthly => 'Monthly',
  };

  String get badgeLabel => switch (this) {
    ProgressPeriod.daily => 'Daily Report',
    ProgressPeriod.weekly => 'Weekly Report',
    ProgressPeriod.monthly => 'Monthly Report',
  };

  BoundedDateRange currentRange(LocalDate today) => switch (this) {
    ProgressPeriod.daily => BoundedDateRange(
      fromDate: today,
      toDateInclusive: today,
    ),
    ProgressPeriod.weekly => BoundedDateRange(
      fromDate: GenerationWindowPolicy.weekStartMonday(today),
      toDateInclusive: GenerationWindowPolicy.weekEndSunday(today),
    ),
    ProgressPeriod.monthly => BoundedDateRange(
      fromDate: LocalDate(today.year, today.month, 1),
      toDateInclusive: _monthEnd(today),
    ),
  };

  BoundedDateRange previousRange(LocalDate today) => switch (this) {
    ProgressPeriod.daily => BoundedDateRange(
      fromDate: today.addDays(-1),
      toDateInclusive: today.addDays(-1),
    ),
    ProgressPeriod.weekly => BoundedDateRange(
      fromDate: GenerationWindowPolicy.weekStartMonday(today).addDays(-7),
      toDateInclusive: GenerationWindowPolicy.weekEndSunday(today).addDays(-7),
    ),
    ProgressPeriod.monthly => _previousMonthRange(today),
  };

  static LocalDate _monthEnd(LocalDate date) {
    final nextMonth = date.month == 12
        ? LocalDate(date.year + 1, 1, 1)
        : LocalDate(date.year, date.month + 1, 1);
    return nextMonth.addDays(-1);
  }

  static BoundedDateRange _previousMonthRange(LocalDate today) {
    final prevYear = today.month == 1 ? today.year - 1 : today.year;
    final prevMonth = today.month == 1 ? 12 : today.month - 1;
    final start = LocalDate(prevYear, prevMonth, 1);
    return BoundedDateRange(fromDate: start, toDateInclusive: _monthEnd(start));
  }
}

/// Aggregated task counts and strict completion ratio for a bounded period.
final class PeriodActivityStats {
  const PeriodActivityStats({
    required this.eligibleCount,
    required this.completedCount,
    required this.partialCount,
    required this.skippedCount,
    required this.missedCount,
    required this.remainingCount,
    required this.percent,
  });

  final int eligibleCount;
  final int completedCount;
  final int partialCount;
  final int skippedCount;
  final int missedCount;
  final int remainingCount;

  /// Null when `eligibleCount == 0` (no resolved/past scheduled items).
  final double? percent;
}

/// One calendar day cell inside the 30-day consistency heatmap.
final class HeatmapDaySummary {
  const HeatmapDaySummary({
    required this.date,
    required this.completedCount,
    required this.partialCount,
    required this.skippedCount,
    required this.missedCount,
    required this.eligibleCount,
    required this.ratio,
    required this.isToday,
  });

  final LocalDate date;
  final int completedCount;
  final int partialCount;
  final int skippedCount;
  final int missedCount;
  final int eligibleCount;
  final double? ratio;
  final bool isToday;
}

/// Per-goal or per-habit progress entry for active items in the period.
final class SourceProgressSummary {
  const SourceProgressSummary({
    required this.sourceId,
    required this.sourceType,
    required this.title,
    required this.completedCount,
    required this.eligibleCount,
    required this.percent,
    this.subtitle,
  });

  final String sourceId;
  final ActivitySourceType sourceType;
  final String title;
  final int completedCount;
  final int eligibleCount;
  final double? percent;
  final String? subtitle;
}

/// Recent resolved daily activity item for the 30-day history feed.
final class RecentActivityEntry {
  const RecentActivityEntry({
    required this.taskId,
    required this.title,
    required this.sourceType,
    required this.localDate,
    required this.status,
  });

  final String taskId;
  final String title;
  final ActivitySourceType sourceType;
  final LocalDate localDate;
  final DailyTaskStatus status;
}

/// Complete domain-calculated analytics view data for [ProgressScreen].
final class ProgressAnalyticsSummary {
  const ProgressAnalyticsSummary({
    required this.today,
    required this.period,
    required this.periodRange,
    required this.periodStats,
    required this.previousPeriodPercent,
    required this.deltaPercent,
    required this.dailyStats,
    required this.weeklyStats,
    required this.monthlyStats,
    required this.resolutionMilestonePercent,
    required this.completedMilestones,
    required this.totalMilestones,
    required this.habitConsistencyPercent,
    required this.habitCompletedCount,
    required this.habitEligibleCount,
    required this.flexibleWeeklyTargetTotal,
    required this.flexibleWeeklyCompletedTotal,
    required this.flexibleWeeklyPercent,
    required this.flexibleWeeklyItems,
    required this.goalItems,
    required this.habitItems,
    required this.heatmapDays,
    required this.recentActivities,
  });

  final LocalDate today;
  final ProgressPeriod period;
  final BoundedDateRange periodRange;
  final PeriodActivityStats periodStats;
  final double? previousPeriodPercent;
  final double? deltaPercent;
  final PeriodActivityStats dailyStats;
  final PeriodActivityStats weeklyStats;
  final PeriodActivityStats monthlyStats;
  final double? resolutionMilestonePercent;
  final int completedMilestones;
  final int totalMilestones;
  final double? habitConsistencyPercent;
  final int habitCompletedCount;
  final int habitEligibleCount;
  final int flexibleWeeklyTargetTotal;
  final int flexibleWeeklyCompletedTotal;
  final double? flexibleWeeklyPercent;
  final List<FlexibleWeeklyProgress> flexibleWeeklyItems;
  final List<SourceProgressSummary> goalItems;
  final List<SourceProgressSummary> habitItems;
  final List<HeatmapDaySummary> heatmapDays;
  final List<RecentActivityEntry> recentActivities;

  bool get hasAnyData =>
      periodStats.eligibleCount > 0 ||
      periodStats.remainingCount > 0 ||
      totalMilestones > 0 ||
      flexibleWeeklyItems.isNotEmpty ||
      goalItems.isNotEmpty ||
      habitItems.isNotEmpty ||
      recentActivities.isNotEmpty;
}
