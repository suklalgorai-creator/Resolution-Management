import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_status_badge.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../domain/entities/progress_summary.dart';

/// Consistency overview hero card with delta badge, period summary, and 30-day
/// calendar heatmap aligned with Stitch `progress_analytics_*`.
class ProgressConsistencyCard extends StatelessWidget {
  const ProgressConsistencyCard({super.key, required this.summary});

  final ProgressAnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;
    final stats = summary.periodStats;
    final periodSuffix = switch (summary.period) {
      ProgressPeriod.daily => 'today',
      ProgressPeriod.weekly => 'this week',
      ProgressPeriod.monthly => 'this month',
    };
    final headlineText = stats.percent == null
        ? 'No sessions $periodSuffix'
        : '${stats.percent!.round()}% $periodSuffix';

    return LiquidGlassCard(
      useGradientBorder: true,
      accent: GlassAccent.blue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.start,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Consistency Score',
                      style: textTheme.labelMedium?.copyWith(
                        color: glass.accentViolet,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(headlineText, style: textTheme.headlineMedium),
                  ],
                ),
                if (summary.deltaPercent != null)
                  _DeltaPill(deltaPercent: summary.deltaPercent!),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              GlassStatusBadge(
                label: '${stats.completedCount} Completed',
                icon: Icons.check_circle_outline_rounded,
                tone: glass.completedTone,
              ),
              if (stats.partialCount > 0)
                GlassStatusBadge(
                  label: '${stats.partialCount} Partial',
                  icon: Icons.timelapse_rounded,
                  tone: glass.pausedTone,
                ),
              if (stats.skippedCount > 0)
                GlassStatusBadge(
                  label: '${stats.skippedCount} Skipped',
                  icon: Icons.skip_next_rounded,
                  tone: glass.draftTone,
                ),
              if (stats.missedCount > 0)
                GlassStatusBadge(
                  label: '${stats.missedCount} Missed',
                  icon: Icons.cancel_outlined,
                  tone: glass.notAchievedTone,
                ),
              if (stats.remainingCount > 0)
                GlassStatusBadge(
                  label: '${stats.remainingCount} Remaining',
                  icon: Icons.schedule_rounded,
                  tone: glass.activeTone,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '30-Day Consistency Calendar',
            style: textTheme.labelMedium?.copyWith(color: glass.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xs),
          _ConsistencyHeatmapGrid(days: summary.heatmapDays),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              _MiniPeriodStat(label: 'Daily', stats: summary.dailyStats),
              _MiniPeriodStat(label: 'Weekly', stats: summary.weeklyStats),
              _MiniPeriodStat(label: 'Monthly', stats: summary.monthlyStats),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeltaPill extends StatelessWidget {
  const _DeltaPill({required this.deltaPercent});

  final double deltaPercent;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final rounded = deltaPercent.round();
    final isPositive = rounded >= 0;
    final tone = isPositive ? glass.completedTone : glass.notAchievedTone;
    final prefix = isPositive ? '+' : '';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: tone.border),
      ),
      child: Text(
        '$prefix$rounded% vs last',
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: tone.foreground),
      ),
    );
  }
}

class _ConsistencyHeatmapGrid extends StatelessWidget {
  const _ConsistencyHeatmapGrid({required this.days});

  final List<HeatmapDaySummary> days;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;

    return Column(
      children: [
        for (var row = 0; row < 3; row++) ...[
          if (row > 0) const SizedBox(height: 6),
          Row(
            children: [
              for (var col = 0; col < 10; col++) ...[
                if (col > 0) const SizedBox(width: 6),
                Expanded(
                  child: _HeatmapCell(day: days[row * 10 + col], glass: glass),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _HeatmapCell extends StatelessWidget {
  const _HeatmapCell({required this.day, required this.glass});

  final HeatmapDaySummary day;
  final LiquidGlassThemeExtension glass;

  @override
  Widget build(BuildContext context) {
    final Color cellColor;
    if (day.eligibleCount == 0) {
      cellColor = glass.trackBackground;
    } else if ((day.ratio ?? 0) >= 0.8) {
      cellColor = glass.completedTone.foreground.withValues(alpha: 0.85);
    } else if ((day.ratio ?? 0) >= 0.4) {
      cellColor = glass.completedTone.foreground.withValues(alpha: 0.45);
    } else if (day.partialCount > 0 || (day.ratio ?? 0) > 0) {
      cellColor = glass.accentOrange.withValues(alpha: 0.7);
    } else {
      cellColor = glass.notAchievedTone.foreground.withValues(alpha: 0.55);
    }

    return Semantics(
      label:
          '${day.date.toIsoString()}: ${day.completedCount} of '
          '${day.eligibleCount} completed',
      child: Container(
        height: 20,
        decoration: BoxDecoration(
          color: cellColor,
          borderRadius: BorderRadius.circular(4),
          border: day.isToday
              ? Border.all(color: glass.accentOrange, width: 1.5)
              : null,
        ),
      ),
    );
  }
}

class _MiniPeriodStat extends StatelessWidget {
  const _MiniPeriodStat({required this.label, required this.stats});

  final String label;
  final PeriodActivityStats stats;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final glass = context.glass;
    final valueText = stats.percent == null
        ? '—'
        : '${stats.percent!.round()}%';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelMedium?.copyWith(color: glass.textMuted),
        ),
        Text(valueText, style: textTheme.titleMedium),
      ],
    );
  }
}
