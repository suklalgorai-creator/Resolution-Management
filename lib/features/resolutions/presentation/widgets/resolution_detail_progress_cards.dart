import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/glass_progress_bar.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../domain/entities/resolution.dart';
import '../providers/resolution_detail_provider.dart';
import '../utils/resolution_display_helpers.dart';

/// Independent progress dimensions card for [ResolutionDetailScreen].
class ResolutionDetailProgressCard extends StatelessWidget {
  const ResolutionDetailProgressCard({
    super.key,
    required this.data,
    required this.onLogTargetProgress,
  });

  final ResolutionDetailViewData data;
  final VoidCallback onLogTargetProgress;

  @override
  Widget build(BuildContext context) {
    final r = data.resolution;
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;
    final time = data.progress.timeProgress;
    final consistency = data.progress.consistency;
    final target = data.progress.targetProgress;
    final milestones = data.progress.milestoneProgress;

    return LiquidGlassCard(
      useGradientBorder: true,
      accent: GlassAccent.pink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Progress Dimensions', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          GlassProgressBar(
            label: 'Time Elapsed',
            valueText: time.isOngoing
                ? 'Day ${time.activeElapsedDays} (Ongoing)'
                : '${(time.percent ?? 0).round()}% • '
                      '${ResolutionDisplayHelpers.remainingDurationText(time)}',
            fraction: time.isOngoing ? 1.0 : (time.percent ?? 0) / 100.0,
            gradientColors: [glass.accentBlue, AppColors.accentBlueBright],
            caption: time.isOngoing
                ? 'Ongoing resolution without a fixed deadline.'
                : 'Time elapsed does not automatically complete a resolution.',
          ),
          const SizedBox(height: AppSpacing.md),
          GlassProgressBar(
            label: 'Activity Consistency',
            valueText: consistency.percent == null
                ? 'No scheduled sessions yet'
                : '${consistency.percent!.round()}% '
                      '(${consistency.completedCount}/${consistency.eligibleCount})',
            fraction: (consistency.percent ?? 0) / 100.0,
            gradientColors: [glass.accentPink, AppColors.accentPinkBright],
          ),
          if (target.hasTarget) ...[
            const SizedBox(height: AppSpacing.md),
            GlassProgressBar(
              label: 'Target Achievement',
              valueText: ResolutionDisplayHelpers.targetValueLabel(target),
              fraction: target.barFraction ?? 0.0,
              gradientColors: [
                glass.accentOrange,
                AppColors.accentOrangeBright,
              ],
              caption: target.isOvershot
                  ? 'Target exceeded! Mark complete whenever you are ready.'
                  : null,
            ),
            if (!r.status.isTerminal &&
                r.status != ResolutionStatus.archived) ...[
              const SizedBox(height: AppSpacing.xs),
              GlassPillButton(
                label: 'Log Target Progress',
                icon: Icons.add_chart_rounded,
                variant: GlassButtonVariant.secondary,
                onPressed: onLogTargetProgress,
              ),
            ],
          ],
          if (milestones.hasMilestones) ...[
            const SizedBox(height: AppSpacing.md),
            GlassProgressBar(
              label: 'Milestones',
              valueText:
                  '${milestones.completedCount} of '
                  '${milestones.totalCount} '
                  '(${(milestones.percent ?? 0).round()}%)',
              fraction: (milestones.percent ?? 0) / 100.0,
              gradientColors: [glass.accentBlue, glass.accentPink],
            ),
          ],
        ],
      ),
    );
  }
}

/// Interactive milestones card with Stitch-aligned Reached/Next/Pending status
/// pills while preserving full CheckboxListTile toggle semantics.
class ResolutionDetailMilestonesCard extends StatelessWidget {
  const ResolutionDetailMilestonesCard({
    super.key,
    required this.data,
    required this.onToggleMilestone,
  });

  final ResolutionDetailViewData data;
  final ValueChanged<String> onToggleMilestone;

  @override
  Widget build(BuildContext context) {
    final r = data.resolution;
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;
    final locked = r.status.isTerminal || r.status == ResolutionStatus.archived;
    final nextUncompletedIndex = data.milestones.indexWhere(
      (m) => !m.isCompleted,
    );

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Milestones', style: textTheme.titleLarge)),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  '${data.progress.milestoneProgress.completedCount} / '
                  '${data.milestones.length} reached',
                  textAlign: TextAlign.end,
                  style: textTheme.labelMedium?.copyWith(
                    color: glass.accentViolet,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (var i = 0; i < data.milestones.length; i++)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: data.milestones[i].isCompleted,
              title: Text(
                data.milestones[i].title,
                style: textTheme.bodyLarge?.copyWith(
                  decoration: data.milestones[i].isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
              subtitle: data.milestones[i].description == null
                  ? null
                  : Text(data.milestones[i].description!),
              secondary: _MilestoneStateLabel(
                isCompleted: data.milestones[i].isCompleted,
                isNext: i == nextUncompletedIndex,
              ),
              onChanged: locked
                  ? null
                  : (_) => onToggleMilestone(data.milestones[i].id),
            ),
        ],
      ),
    );
  }
}

class _MilestoneStateLabel extends StatelessWidget {
  const _MilestoneStateLabel({required this.isCompleted, required this.isNext});

  final bool isCompleted;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final (label, color) = switch ((isCompleted, isNext)) {
      (true, _) => ('Reached', glass.completedTone.foreground),
      (false, true) => ('Next', glass.accentOrange),
      (false, false) => ('Pending', glass.textMuted),
    };
    return Text(
      label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
    );
  }
}
