import '../../../daily_accountability/domain/entities/daily_task.dart';
import '../../../daily_accountability/domain/enums/activity_source_type.dart';
import '../../../daily_accountability/domain/enums/daily_task_status.dart';
import '../../../daily_accountability/domain/value_objects/daily_task_source_key.dart';
import '../../../habits/domain/entities/habit.dart';
import '../../../resolutions/domain/calculators/milestone_progress_calculator.dart';
import '../../../resolutions/domain/entities/resolution.dart';
import '../../../resolutions/domain/entities/resolution_milestone.dart';
import '../../../../core/utils/local_date.dart';
import '../entities/progress_summary.dart';

/// Pure deterministic calculator for Phase 5.6 Progress Analytics.
///
/// Enforces `08-daily-accountability-architecture.md` §8 & `BR-08`:
/// - `partiallyCompleted` and `intentionallySkipped` are counted separately and
///   NEVER treated as `completed`.
/// - On `today`, unresolved (`notStarted` / `inProgress`) tasks do not count as
///   `missed` and are excluded from historical consistency denominators, while
///   `Daily` today-overview reports `scheduledToday` (`completed + ... + remaining`).
/// - Past unfinished tasks (`localDate < today`) are counted as `missed` even
///   if rollover has not persisted yet.
final class ProgressAnalyticsCalculator {
  const ProgressAnalyticsCalculator({
    this.milestoneCalculator = const MilestoneProgressCalculator(),
  });

  final MilestoneProgressCalculator milestoneCalculator;

  ProgressAnalyticsSummary calculate({
    required LocalDate today,
    required ProgressPeriod period,
    required List<DailyTask> tasks,
    required List<Resolution> activeResolutions,
    required Map<String, List<ResolutionMilestone>> milestonesByResolution,
    required List<Habit> activeHabits,
    required List<FlexibleWeeklyProgress> flexibleWeeklyItems,
  }) {
    final activeTasks = tasks
        .where((t) => t.deletedAtUtcMillis == null)
        .toList(growable: false);

    final weeklyRange = ProgressPeriod.weekly.currentRange(today);
    final monthlyRange = ProgressPeriod.monthly.currentRange(today);

    final dailyStats = computeDailyStats(activeTasks, today: today);
    final weeklyStats = computeHistoricalStats(
      activeTasks,
      range: weeklyRange,
      today: today,
    );
    final monthlyStats = computeHistoricalStats(
      activeTasks,
      range: monthlyRange,
      today: today,
    );

    final periodRange = period.currentRange(today);
    final periodStats = switch (period) {
      ProgressPeriod.daily => dailyStats,
      ProgressPeriod.weekly => weeklyStats,
      ProgressPeriod.monthly => monthlyStats,
    };

    final prevRange = period.previousRange(today);
    final prevStats = computeHistoricalStats(
      activeTasks,
      range: prevRange,
      today: today,
    );
    final deltaPercent =
        (periodStats.percent != null && prevStats.percent != null)
        ? periodStats.percent! - prevStats.percent!
        : null;

    // Active Resolution milestone totals.
    var completedMilestones = 0;
    var totalMilestones = 0;
    for (final r in activeResolutions) {
      final list = milestonesByResolution[r.id] ?? const [];
      final res = milestoneCalculator.calculate(list);
      if (res.hasMilestones) {
        totalMilestones += res.totalCount;
        completedMilestones += res.completedCount;
      }
    }
    final milestonePercent = totalMilestones == 0
        ? null
        : (completedMilestones / totalMilestones) * 100.0;

    // Habit consistency in the selected period.
    final periodHabitTasks = activeTasks
        .where(
          (t) =>
              t.sourceType == ActivitySourceType.habit &&
              _inRange(t.localDate, periodRange),
        )
        .toList(growable: false);
    final habitStats = period == ProgressPeriod.daily
        ? computeDailyStats(periodHabitTasks, today: today)
        : computeHistoricalStats(
            periodHabitTasks,
            range: periodRange,
            today: today,
          );

    // Flexible weekly target aggregation (active Resolutions only).
    var flexTarget = 0;
    var flexCompleted = 0;
    for (final item in flexibleWeeklyItems) {
      flexTarget += item.targetCount;
      flexCompleted += item.completedCount.clamp(0, item.targetCount);
    }
    final flexPercent = flexTarget == 0
        ? null
        : (flexCompleted / flexTarget) * 100.0;

    final goalItems = _buildGoalItems(
      activeResolutions: activeResolutions,
      milestonesByResolution: milestonesByResolution,
      tasks: activeTasks,
      range: periodRange,
      today: today,
      isDaily: period == ProgressPeriod.daily,
    );

    final habitItems = _buildHabitItems(
      activeHabits: activeHabits,
      tasks: activeTasks,
      range: periodRange,
      today: today,
      isDaily: period == ProgressPeriod.daily,
    );

    final heatmapDays = _buildHeatmap(activeTasks, today: today);
    final recentActivities = _buildRecentHistory(activeTasks, today: today);

    return ProgressAnalyticsSummary(
      today: today,
      period: period,
      periodRange: periodRange,
      periodStats: periodStats,
      previousPeriodPercent: prevStats.percent,
      deltaPercent: deltaPercent,
      dailyStats: dailyStats,
      weeklyStats: weeklyStats,
      monthlyStats: monthlyStats,
      resolutionMilestonePercent: milestonePercent,
      completedMilestones: completedMilestones,
      totalMilestones: totalMilestones,
      habitConsistencyPercent: habitStats.percent,
      habitCompletedCount: habitStats.completedCount,
      habitEligibleCount: habitStats.eligibleCount,
      flexibleWeeklyTargetTotal: flexTarget,
      flexibleWeeklyCompletedTotal: flexCompleted,
      flexibleWeeklyPercent: flexPercent,
      flexibleWeeklyItems: List<FlexibleWeeklyProgress>.unmodifiable(
        flexibleWeeklyItems,
      ),
      goalItems: goalItems,
      habitItems: habitItems,
      heatmapDays: heatmapDays,
      recentActivities: recentActivities,
    );
  }

  /// Today's strict daily summary (`BR-08`: `missed == 0`, denominator is all
  /// non-deleted tasks scheduled for `today`).
  PeriodActivityStats computeDailyStats(
    List<DailyTask> tasks, {
    required LocalDate today,
  }) {
    var completed = 0;
    var partial = 0;
    var skipped = 0;
    var remaining = 0;

    for (final task in tasks) {
      if (task.deletedAtUtcMillis != null || task.localDate != today) continue;
      switch (task.status) {
        case DailyTaskStatus.completed:
          completed++;
        case DailyTaskStatus.partiallyCompleted:
          partial++;
        case DailyTaskStatus.intentionallySkipped:
          skipped++;
        case DailyTaskStatus.notStarted:
        case DailyTaskStatus.inProgress:
        case DailyTaskStatus.missed:
          remaining++;
      }
    }

    final total = completed + partial + skipped + remaining;
    return PeriodActivityStats(
      eligibleCount: total,
      completedCount: completed,
      partialCount: partial,
      skippedCount: skipped,
      missedCount: 0,
      remainingCount: remaining,
      percent: total == 0 ? null : (completed / total) * 100.0,
    );
  }

  /// Weekly / Monthly / Historical consistency (`BR-08`: unresolved `today`
  /// tasks are excluded from denominator; past unresolved tasks count as missed).
  PeriodActivityStats computeHistoricalStats(
    List<DailyTask> tasks, {
    required BoundedDateRange range,
    required LocalDate today,
  }) {
    var completed = 0;
    var partial = 0;
    var skipped = 0;
    var missed = 0;
    var remainingToday = 0;

    for (final task in tasks) {
      if (task.deletedAtUtcMillis != null || !_inRange(task.localDate, range)) {
        continue;
      }
      if (task.localDate > today) continue;

      switch (task.status) {
        case DailyTaskStatus.completed:
          completed++;
        case DailyTaskStatus.partiallyCompleted:
          partial++;
        case DailyTaskStatus.intentionallySkipped:
          skipped++;
        case DailyTaskStatus.missed:
          missed++;
        case DailyTaskStatus.notStarted:
        case DailyTaskStatus.inProgress:
          if (task.localDate < today) {
            missed++;
          } else {
            remainingToday++;
          }
      }
    }

    final eligible = completed + partial + skipped + missed;
    return PeriodActivityStats(
      eligibleCount: eligible,
      completedCount: completed,
      partialCount: partial,
      skippedCount: skipped,
      missedCount: missed,
      remainingCount: remainingToday,
      percent: eligible == 0 ? null : (completed / eligible) * 100.0,
    );
  }

  List<SourceProgressSummary> _buildGoalItems({
    required List<Resolution> activeResolutions,
    required Map<String, List<ResolutionMilestone>> milestonesByResolution,
    required List<DailyTask> tasks,
    required BoundedDateRange range,
    required LocalDate today,
    required bool isDaily,
  }) {
    return activeResolutions
        .map((r) {
          final sourceTasks = tasks
              .where(
                (t) =>
                    t.sourceType == ActivitySourceType.resolution &&
                    t.sourceId == r.id &&
                    _inRange(t.localDate, range),
              )
              .toList(growable: false);
          final stats = isDaily
              ? computeDailyStats(sourceTasks, today: today)
              : computeHistoricalStats(sourceTasks, range: range, today: today);
          final milestones = milestonesByResolution[r.id] ?? const [];
          final mRes = milestoneCalculator.calculate(milestones);
          final subtitle = mRes.hasMilestones
              ? '${mRes.completedCount}/${mRes.totalCount} milestones'
              : (stats.eligibleCount > 0
                    ? '${stats.completedCount}/${stats.eligibleCount} sessions'
                    : 'No sessions in period');
          return SourceProgressSummary(
            sourceId: r.id,
            sourceType: ActivitySourceType.resolution,
            title: r.title,
            completedCount: stats.completedCount,
            eligibleCount: stats.eligibleCount,
            percent: stats.percent ?? mRes.percent,
            subtitle: subtitle,
          );
        })
        .toList(growable: false);
  }

  List<SourceProgressSummary> _buildHabitItems({
    required List<Habit> activeHabits,
    required List<DailyTask> tasks,
    required BoundedDateRange range,
    required LocalDate today,
    required bool isDaily,
  }) {
    return activeHabits
        .map((h) {
          final sourceTasks = tasks
              .where(
                (t) =>
                    t.sourceType == ActivitySourceType.habit &&
                    t.sourceId == h.id &&
                    _inRange(t.localDate, range),
              )
              .toList(growable: false);
          final stats = isDaily
              ? computeDailyStats(sourceTasks, today: today)
              : computeHistoricalStats(sourceTasks, range: range, today: today);
          return SourceProgressSummary(
            sourceId: h.id,
            sourceType: ActivitySourceType.habit,
            title: h.title,
            completedCount: stats.completedCount,
            eligibleCount: stats.eligibleCount,
            percent: stats.percent,
            subtitle: stats.eligibleCount > 0
                ? '${stats.completedCount}/${stats.eligibleCount} done'
                : 'No sessions in period',
          );
        })
        .toList(growable: false);
  }

  List<HeatmapDaySummary> _buildHeatmap(
    List<DailyTask> tasks, {
    required LocalDate today,
  }) {
    final start = today.addDays(-29);
    return List<HeatmapDaySummary>.generate(30, (index) {
      final date = start.addDays(index);
      final dayRange = BoundedDateRange(fromDate: date, toDateInclusive: date);
      final stats = computeHistoricalStats(
        tasks,
        range: dayRange,
        today: today,
      );
      return HeatmapDaySummary(
        date: date,
        completedCount: stats.completedCount,
        partialCount: stats.partialCount,
        skippedCount: stats.skippedCount,
        missedCount: stats.missedCount,
        eligibleCount: stats.eligibleCount,
        ratio: stats.percent == null ? null : stats.percent! / 100.0,
        isToday: date == today,
      );
    }, growable: false);
  }

  List<RecentActivityEntry> _buildRecentHistory(
    List<DailyTask> tasks, {
    required LocalDate today,
  }) {
    final cutoff = today.addDays(-30);
    final resolved = tasks
        .where(
          (t) =>
              t.deletedAtUtcMillis == null &&
              t.localDate >= cutoff &&
              t.localDate <= today &&
              t.status.isResolved,
        )
        .toList(growable: false);

    resolved.sort((a, b) {
      final dateCmp = b.localDate.compareTo(a.localDate);
      if (dateCmp != 0) return dateCmp;
      return b.updatedAtUtcMillis.compareTo(a.updatedAtUtcMillis);
    });

    return resolved
        .take(15)
        .map(
          (t) => RecentActivityEntry(
            taskId: t.id,
            title: t.titleSnapshot,
            sourceType: t.sourceType,
            localDate: t.localDate,
            status: t.status,
          ),
        )
        .toList(growable: false);
  }

  static bool _inRange(LocalDate date, BoundedDateRange range) =>
      date >= range.fromDate && date <= range.toDateInclusive;
}
