import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_progress_bar.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../domain/entities/progress_summary.dart';

/// Breakdown of active Resolutions (Milestones), Habits, and Flexible Weekly
/// Targets aligned with Stitch `progress_analytics_*`.
class ProgressBreakdownCard extends StatelessWidget {
  const ProgressBreakdownCard({super.key, required this.summary});

  final ProgressAnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Resolution & Habit Breakdown', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          GlassProgressBar(
            label: 'Resolutions (Milestones)',
            valueText: summary.resolutionMilestonePercent == null
                ? 'No milestones'
                : '${summary.resolutionMilestonePercent!.round()}% '
                      '(${summary.completedMilestones}/${summary.totalMilestones})',
            fraction: (summary.resolutionMilestonePercent ?? 0) / 100.0,
            gradientColors: [glass.accentOrange, AppColors.accentOrangeBright],
          ),
          const SizedBox(height: AppSpacing.md),
          GlassProgressBar(
            label: 'Daily Habits',
            valueText: summary.habitConsistencyPercent == null
                ? 'No habit sessions'
                : '${summary.habitConsistencyPercent!.round()}% '
                      '(${summary.habitCompletedCount}/${summary.habitEligibleCount})',
            fraction: (summary.habitConsistencyPercent ?? 0) / 100.0,
            gradientColors: [glass.accentBlue, glass.accentViolet],
          ),
          const SizedBox(height: AppSpacing.md),
          GlassProgressBar(
            label: 'Flexible Weekly Targets',
            valueText: summary.flexibleWeeklyPercent == null
                ? 'None active'
                : '${summary.flexibleWeeklyPercent!.round()}% '
                      '(${summary.flexibleWeeklyCompletedTotal}/'
                      '${summary.flexibleWeeklyTargetTotal})',
            fraction: (summary.flexibleWeeklyPercent ?? 0) / 100.0,
            gradientColors: [glass.accentPink, AppColors.accentPinkBright],
          ),
          if (summary.flexibleWeeklyItems.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            for (final item in summary.flexibleWeeklyItems)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxs),
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    children: [
                      Text(
                        item.title,
                        style: textTheme.bodyMedium?.copyWith(
                          color: glass.textSecondary,
                        ),
                      ),
                      Text(
                        '${item.completedCount}/${item.targetCount} '
                        '(${(item.targetCount - item.completedCount).clamp(0, item.targetCount)} left)',
                        style: textTheme.labelMedium?.copyWith(
                          color: glass.accentPink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          if (summary.goalItems.isNotEmpty) ...[
            const Divider(height: AppSpacing.lg),
            Text('Active Goals', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            for (final goal in summary.goalItems)
              _SourceProgressRow(item: goal, accentColor: glass.accentOrange),
          ],
          if (summary.habitItems.isNotEmpty) ...[
            const Divider(height: AppSpacing.lg),
            Text('Active Habits', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            for (final habit in summary.habitItems)
              _SourceProgressRow(item: habit, accentColor: glass.accentBlue),
          ],
        ],
      ),
    );
  }
}

class _SourceProgressRow extends StatelessWidget {
  const _SourceProgressRow({required this.item, required this.accentColor});

  final SourceProgressSummary item;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final glass = context.glass;
    final pct = item.percent == null ? '—' : '${item.percent!.round()}%';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: textTheme.bodyLarge),
                if (item.subtitle != null)
                  Text(
                    item.subtitle!,
                    style: textTheme.bodySmall?.copyWith(
                      color: glass.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(pct, style: textTheme.labelLarge?.copyWith(color: accentColor)),
        ],
      ),
    );
  }
}
