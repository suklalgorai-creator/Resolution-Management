import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../providers/home_dashboard_providers.dart';

class HomeWeeklyPreviewCard extends StatelessWidget {
  const HomeWeeklyPreviewCard({
    super.key,
    required this.data,
    required this.onTapFullReport,
  });

  final HomeDashboardData data;
  final VoidCallback onTapFullReport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = context.glass;

    return LiquidGlassCard(
      useGradientBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Progress Preview',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: glass.accentPink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Steady rhythm this week',
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
                TextButton(
                  onPressed: onTapFullReport,
                  child: const Text('Full Report →'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              for (var i = 0; i < data.weekDays.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xs),
                Expanded(child: _WeekDayBar(day: data.weekDays[i])),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekDayBar extends StatelessWidget {
  const _WeekDayBar({required this.day});

  final HomeWeekDaySummary day;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final theme = Theme.of(context);
    final hasTasks = day.totalCount > 0;
    final isComplete = hasTasks && day.doneCount >= day.totalCount;
    final fillColor = isComplete
        ? glass.completedTone.foreground
        : glass.accentOrange;

    return Semantics(
      label: '${day.label}: ${day.doneCount} of ${day.totalCount}',
      child: Column(
        children: [
          Container(
            height: 48,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: hasTasks
                  ? fillColor.withValues(alpha: 0.16)
                  : glass.trackBackground,
              borderRadius: BorderRadius.circular(AppRadii.sm),
              border: Border.all(
                color: day.isToday
                    ? glass.accentOrange.withValues(alpha: 0.55)
                    : (hasTasks
                          ? fillColor.withValues(alpha: 0.35)
                          : glass.headerBorderColor),
              ),
            ),
            alignment: Alignment.bottomCenter,
            child: hasTasks && day.completionRatio > 0
                ? FractionallySizedBox(
                    heightFactor: day.completionRatio.clamp(0.15, 1.0),
                    widthFactor: 1.0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  )
                : const SizedBox.expand(),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            day.label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: day.isToday ? glass.accentOrange : glass.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class HomeEmptyStateCard extends StatelessWidget {
  const HomeEmptyStateCard({
    super.key,
    required this.onExploreGoals,
    required this.onOpenToday,
  });

  final VoidCallback onExploreGoals;
  final VoidCallback onOpenToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = context.glass;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: LiquidGlassCard(
          useGradientBorder: true,
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_awesome_outlined,
                size: 40,
                color: glass.accentOrange,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Welcome to your calm Home',
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Create a goal or activate a schedule to see your daily progress, priorities, and weekly rhythm here.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: glass.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                alignment: WrapAlignment.center,
                children: [
                  GlassPillButton(
                    label: 'Explore Goals',
                    icon: Icons.flag_rounded,
                    onPressed: onExploreGoals,
                  ),
                  GlassPillButton(
                    label: 'Open Today',
                    variant: GlassButtonVariant.secondary,
                    onPressed: onOpenToday,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeErrorStateCard extends StatelessWidget {
  const HomeErrorStateCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: LiquidGlassCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.sm),
              GlassPillButton(label: 'Retry', onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}
