import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../../daily_accountability/domain/enums/activity_source_type.dart';
import '../../../daily_accountability/domain/enums/daily_task_status.dart';
import '../../domain/entities/progress_summary.dart';

/// Recent 30-day resolved activity history card for [ProgressScreen].
class ProgressHistoryCard extends StatelessWidget {
  const ProgressHistoryCard({super.key, required this.entries});

  final List<RecentActivityEntry> entries;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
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
                Text('Recent Activity History', style: textTheme.titleLarge),
                Text(
                  'Last 30 days',
                  style: textTheme.labelMedium?.copyWith(
                    color: glass.accentViolet,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (entries.isEmpty)
            Text(
              'No completed, partial, skipped, or missed records in the last 30 days.',
              style: textTheme.bodyMedium?.copyWith(color: glass.textMuted),
            )
          else
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0)
                Divider(height: AppSpacing.sm, color: glass.headerBorderColor),
              _HistoryRow(entry: entries[i], glass: glass),
            ],
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.entry, required this.glass});

  final RecentActivityEntry entry;
  final LiquidGlassThemeExtension glass;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (statusLabel, color) = switch (entry.status) {
      DailyTaskStatus.completed => (
        'Completed',
        glass.completedTone.foreground,
      ),
      DailyTaskStatus.partiallyCompleted => (
        'Partial',
        glass.pausedTone.foreground,
      ),
      DailyTaskStatus.intentionallySkipped => ('Skipped', glass.textMuted),
      DailyTaskStatus.missed => ('Missed', glass.notAchievedTone.foreground),
      DailyTaskStatus.notStarted ||
      DailyTaskStatus.inProgress => ('Pending', glass.textMuted),
    };

    final sourceLabel = entry.sourceType == ActivitySourceType.resolution
        ? 'Goal'
        : 'Habit';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.title, style: textTheme.bodyLarge),
                Text(
                  '${entry.localDate.toIsoString()} • $sourceLabel',
                  style: textTheme.bodySmall?.copyWith(color: glass.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            statusLabel,
            style: textTheme.labelMedium?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
