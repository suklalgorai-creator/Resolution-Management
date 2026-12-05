import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_progress_bar.dart';
import '../../../../core/widgets/glass_status_badge.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../domain/entities/resolution.dart';
import '../../domain/entities/resolution_progress.dart';
import '../utils/resolution_display_helpers.dart';

/// Concise, non-crowded resolution summary card (`01-prd` / PRD §16).
class ResolutionListCard extends StatelessWidget {
  const ResolutionListCard({
    super.key,
    required this.resolution,
    required this.timeProgress,
    required this.targetProgress,
    required this.isTopPriority,
    required this.onTap,
  });

  final Resolution resolution;
  final TimeProgressResult timeProgress;
  final TargetProgressResult targetProgress;
  final bool isTopPriority;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;
    final statusTone = ResolutionDisplayHelpers.statusTone(
      resolution.status,
      glass,
    );
    final priorityTone = ResolutionDisplayHelpers.priorityTone(
      resolution.priority,
      glass,
    );

    return LiquidGlassCard(
      useGradientBorder: isTopPriority,
      accent: isTopPriority ? GlassAccent.blue : GlassAccent.neutral,
      semanticLabel:
          '${resolution.title}, ${ResolutionDisplayHelpers.statusLabel(resolution.status)}',
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isTopPriority) ...[
                      Text(
                        'TOP PRIORITY FOCUS',
                        style: textTheme.labelMedium?.copyWith(
                          color: glass.accentBlue,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                    ],
                    Text(resolution.title, style: textTheme.titleLarge),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(Icons.chevron_right_rounded, color: glass.textMuted),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GlassStatusBadge(
                label: ResolutionDisplayHelpers.statusLabel(resolution.status),
                icon: ResolutionDisplayHelpers.statusIcon(resolution.status),
                tone: statusTone,
              ),
              GlassStatusBadge(
                label: ResolutionDisplayHelpers.priorityLabel(
                  resolution.priority,
                ),
                icon: ResolutionDisplayHelpers.priorityIcon(
                  resolution.priority,
                ),
                tone: priorityTone,
              ),
              Text(
                ResolutionDisplayHelpers.categoryLabel(resolution.category),
                style: textTheme.bodyMedium?.copyWith(color: glass.textMuted),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (!timeProgress.isOngoing) ...[
            GlassProgressBar(
              label: 'Time Elapsed',
              valueText: '${(timeProgress.percent ?? 0).round()}%',
              fraction: (timeProgress.percent ?? 0) / 100.0,
              gradientColors: [glass.accentBlue, AppColors.accentBlueBright],
              caption: ResolutionDisplayHelpers.remainingDurationText(
                timeProgress,
              ),
            ),
          ] else ...[
            Text(
              ResolutionDisplayHelpers.remainingDurationText(timeProgress),
              style: textTheme.bodyMedium?.copyWith(
                color: glass.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (targetProgress.hasTarget) ...[
            const SizedBox(height: AppSpacing.sm),
            GlassProgressBar(
              label: 'Target Progress',
              valueText: ResolutionDisplayHelpers.targetValueLabel(
                targetProgress,
              ),
              fraction: targetProgress.barFraction ?? 0.0,
              gradientColors: [glass.accentPink, glass.accentOrange],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: glass.headerBorderColor,
                  width: AppSizes.glassBorderWidth,
                ),
              ),
            ),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Details & Milestones →',
                textAlign: TextAlign.end,
                style: textTheme.labelMedium?.copyWith(
                  color: glass.accentViolet,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
