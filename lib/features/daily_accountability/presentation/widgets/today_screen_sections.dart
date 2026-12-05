import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/glass_progress_bar.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../domain/policies/historical_correction_policy.dart';
import '../providers/today_screen_providers.dart';

class TodayDateSwitcherHeader extends StatelessWidget {
  const TodayDateSwitcherHeader({
    super.key,
    required this.selectedDate,
    required this.today,
    required this.onPreviousDay,
    required this.onNextDay,
    required this.onGoToToday,
    required this.onPickDate,
  });

  final LocalDate selectedDate;
  final LocalDate today;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;
  final VoidCallback onGoToToday;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = context.glass;
    final isToday = selectedDate == today;
    final label = isToday ? 'Today ($selectedDate)' : '$selectedDate';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: LiquidGlassCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs + 2,
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Previous day',
              constraints: const BoxConstraints(
                minWidth: AppSizes.minTouchTarget,
                minHeight: AppSizes.minTouchTarget,
              ),
              onPressed: onPreviousDay,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (!isToday)
              TextButton(onPressed: onGoToToday, child: const Text('Today')),
            IconButton(
              tooltip: 'Select date',
              constraints: const BoxConstraints(
                minWidth: AppSizes.minTouchTarget,
                minHeight: AppSizes.minTouchTarget,
              ),
              onPressed: onPickDate,
              icon: Icon(
                Icons.calendar_month_outlined,
                size: 20,
                color: glass.textSecondary,
              ),
            ),
            IconButton(
              tooltip: 'Next day',
              constraints: const BoxConstraints(
                minWidth: AppSizes.minTouchTarget,
                minHeight: AppSizes.minTouchTarget,
              ),
              onPressed: onNextDay,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class ReadOnlyDateBanner extends StatelessWidget {
  const ReadOnlyDateBanner({super.key, required this.isFuture});

  final bool isFuture;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = context.glass;
    final tone = isFuture ? glass.activeTone : glass.pausedTone;
    final message = isFuture
        ? 'Future schedule preview — tasks cannot be completed early.'
        : 'Read-only archive — records older than ${HistoricalCorrectionPolicy.correctionWindowDays} days cannot be edited.';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: LiquidGlassCard(
        accent: isFuture ? GlassAccent.blue : GlassAccent.orange,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs + 2,
        ),
        child: Row(
          children: [
            Icon(
              isFuture ? Icons.schedule_rounded : Icons.lock_outline_rounded,
              size: 18,
              color: tone.foreground,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: glass.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TodaySummaryCard extends StatelessWidget {
  const TodaySummaryCard({super.key, required this.summary});

  final TodaySummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = context.glass;
    final allDone =
        summary.totalCount > 0 && summary.completedCount >= summary.totalCount;

    return LiquidGlassCard(
      useGradientBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily Momentum',
            style: theme.textTheme.labelMedium?.copyWith(
              color: glass.accentViolet,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            '${summary.completedCount} of ${summary.totalCount} scheduled',
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            allDone
                ? 'Steady finish. Every scheduled item is accounted for.'
                : 'Consistency over perfection. Keep going.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: glass.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          GlassProgressBar(
            label: 'Daily Progress',
            valueText: '${summary.completedCount}/${summary.totalCount} done',
            fraction: summary.completionRatio,
            gradientColors: [
              glass.accentOrange,
              glass.accentPink,
              glass.accentViolet,
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xxs,
            children: [
              Text(
                'Remaining: ${summary.remainingCount}',
                style: theme.textTheme.bodySmall,
              ),
              if (summary.partialCount > 0)
                Text(
                  'Partial: ${summary.partialCount}',
                  style: theme.textTheme.bodySmall,
                ),
              if (summary.skippedCount > 0)
                Text(
                  'Skipped: ${summary.skippedCount}',
                  style: theme.textTheme.bodySmall,
                ),
              if (summary.missedCount > 0)
                Text(
                  'Missed: ${summary.missedCount}',
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class TodayEmptyState extends StatelessWidget {
  const TodayEmptyState({
    super.key,
    required this.isToday,
    required this.onViewGoals,
  });

  final bool isToday;
  final VoidCallback onViewGoals;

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
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: glass.accentOrange.withValues(alpha: 0.14),
                  border: Border.all(
                    color: glass.accentOrange.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(Icons.spa_outlined, color: glass.accentOrange),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                isToday
                    ? 'Nothing scheduled for today'
                    : 'No tasks on this day',
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Enjoy the breathing room, or activate a goal or habit schedule when ready.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: glass.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              GlassPillButton(
                label: 'View Goals',
                icon: Icons.flag_rounded,
                onPressed: onViewGoals,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TodayErrorState extends StatelessWidget {
  const TodayErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = context.glass;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: LiquidGlassCard(
          accent: GlassAccent.pink,
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 32,
                color: glass.notAchievedTone.foreground,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              GlassPillButton(
                label: 'Retry',
                variant: GlassButtonVariant.secondary,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
