import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_progress_bar.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../providers/home_dashboard_providers.dart';

class HomeAssistantNoteCard extends StatelessWidget {
  const HomeAssistantNoteCard({super.key, required this.data});

  final HomeDashboardData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = context.glass;

    final String headline;
    final String body;
    if (data.todayTotalCount == 0) {
      headline = 'Space to breathe today.';
      body = data.activeResolutionsCount > 0 || data.activeHabitsCount > 0
          ? 'No scheduled tasks for ${data.today}. Enjoy the rest day or review your goals.'
          : 'Activate a goal or habit schedule to build your daily accountability rhythm.';
    } else if (data.todayDoneCount >= data.todayTotalCount) {
      headline = 'Steady finish for today.';
      body =
          'All ${data.todayTotalCount} scheduled items on ${data.today} are completed.';
    } else {
      headline = 'Pace beats intensity.';
      body =
          'You have ${data.todayRemainingCount} of ${data.todayTotalCount} scheduled items left on ${data.today}.';
    }

    return LiquidGlassCard(
      useGradientBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: glass.accentOrange,
              ),
              Text(
                'Daily Assistant Note',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: glass.accentViolet,
                ),
              ),
              Text(
                '• ${data.timezoneLabel}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: glass.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(headline, style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: glass.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class HomeTodayOverviewCard extends StatelessWidget {
  const HomeTodayOverviewCard({
    super.key,
    required this.data,
    required this.onTapToday,
  });

  final HomeDashboardData data;
  final VoidCallback onTapToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = context.glass;
    final percent = (data.todayProgressFraction * 100).round();

    return LiquidGlassCard(
      onTap: onTapToday,
      semanticLabel: "Today's Overview, $percent%",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: glass.accentOrange.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  border: Border.all(
                    color: glass.accentOrange.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(Icons.today_rounded, color: glass.accentOrange),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's Overview",
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: glass.accentOrange,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.todayTotalCount == 0
                          ? 'No tasks scheduled today'
                          : '${data.todayDoneCount} of ${data.todayTotalCount} scheduled done',
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '$percent%',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          if (data.todayTotalCount > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            GlassProgressBar(
              label: 'Daily Completion',
              valueText: '${data.todayDoneCount}/${data.todayTotalCount}',
              fraction: data.todayProgressFraction,
              gradientColors: [glass.accentOrange, glass.accentViolet],
              barHeight: 6,
            ),
          ],
        ],
      ),
    );
  }
}

class HomeSummaryGrid extends StatelessWidget {
  const HomeSummaryGrid({
    super.key,
    required this.data,
    required this.onTapGoals,
  });

  final HomeDashboardData data;
  final VoidCallback onTapGoals;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= 320 && textScale < 1.4;
        final goalsCard = _MetricTileCard(
          icon: Icons.flag_rounded,
          label: 'Goals',
          accentColor: context.glass.accentViolet,
          headline: '${data.activeResolutionsCount} Active',
          subtitle: data.totalMilestones > 0
              ? '${data.completedMilestones} of ${data.totalMilestones} milestones'
              : (data.topPriorityGoalTitle ?? 'No active goals yet'),
          onTap: onTapGoals,
        );
        final habitsCard = _MetricTileCard(
          icon: Icons.repeat_rounded,
          label: 'Habits',
          accentColor: context.glass.accentBlue,
          headline: '${data.activeHabitsCount} Active',
          subtitle: data.activeHabitsCount == 0
              ? 'No active habits yet'
              : '${data.dailyHabitsCount} daily · ${data.otherHabitsCount} scheduled',
          onTap: onTapGoals,
        );

        if (!useTwoColumns) {
          return Column(
            children: [
              goalsCard,
              const SizedBox(height: AppSpacing.sm),
              habitsCard,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: goalsCard),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: habitsCard),
          ],
        );
      },
    );
  }
}

class _MetricTileCard extends StatelessWidget {
  const _MetricTileCard({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.headline,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accentColor;
  final String headline;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = context.glass;

    return LiquidGlassCard(
      onTap: onTap,
      semanticLabel: '$label: $headline',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 20, color: accentColor),
              const SizedBox(width: AppSpacing.xxs),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(headline, style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: glass.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
