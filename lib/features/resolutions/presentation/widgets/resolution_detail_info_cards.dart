import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../providers/resolution_detail_provider.dart';
import '../utils/resolution_display_helpers.dart';

/// Overview card for [ResolutionDetailScreen].
class ResolutionDetailOverviewCard extends StatelessWidget {
  const ResolutionDetailOverviewCard({super.key, required this.data});

  final ResolutionDetailViewData data;

  @override
  Widget build(BuildContext context) {
    final r = data.resolution;
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Overview', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          if (r.description != null && r.description!.isNotEmpty) ...[
            Text(r.description!, style: textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (r.motivation != null && r.motivation!.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: glass.activeTone.background,
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Why it matters',
                    style: textTheme.labelMedium?.copyWith(
                      color: glass.accentBlue,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(r.motivation!, style: textTheme.bodyLarge),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          _InfoRow(
            label: 'Start Date',
            value: r.startDate?.toIsoString() ?? 'Not set yet',
          ),
          _InfoRow(
            label: 'Deadline',
            value: r.endDate?.toIsoString() ?? 'Ongoing (No deadline)',
          ),
          _InfoRow(
            label: 'Remaining',
            value: ResolutionDisplayHelpers.remainingDurationText(
              data.progress.timeProgress,
            ),
          ),
        ],
      ),
    );
  }
}

/// Schedule summary card for [ResolutionDetailScreen].
class ResolutionDetailScheduleCard extends StatelessWidget {
  const ResolutionDetailScheduleCard({super.key, required this.data});

  final ResolutionDetailViewData data;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Schedule', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            data.currentSchedule == null
                ? 'No recurring schedule configured.'
                : ResolutionDisplayHelpers.scheduleSummary(
                    data.currentSchedule!,
                  ),
            style: textTheme.bodyLarge,
          ),
          if (data.currentSchedule != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              data.currentSchedule!.remindersEnabled
                  ? 'Local reminders enabled'
                  : 'Reminders off',
              style: textTheme.bodyMedium?.copyWith(color: glass.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

/// Activity, pauses, and audit history summary card for [ResolutionDetailScreen].
class ResolutionDetailHistoryCard extends StatelessWidget {
  const ResolutionDetailHistoryCard({super.key, required this.data});

  final ResolutionDetailViewData data;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Activity & History', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          if (data.activityHistory.isEmpty)
            Text(
              'No daily activity records yet. Scheduled tasks from Daily '
              'Accountability will appear here.',
              style: textTheme.bodyMedium?.copyWith(color: glass.textMuted),
            )
          else
            Text(
              'Completed: ${data.progress.consistency.completedCount} • '
              'Partial: ${data.progress.consistency.partialCount} • '
              'Skipped: ${data.progress.consistency.skippedCount} • '
              'Missed: ${data.progress.consistency.missedCount}',
              style: textTheme.bodyLarge,
            ),
          if (data.pauseHistory.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Pause windows recorded: ${data.pauseHistory.length}',
              style: textTheme.bodyMedium,
            ),
          ],
          if (data.auditEvents.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Audit events recorded: ${data.auditEvents.length}',
              style: textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: textTheme.bodyMedium)),
          Expanded(child: Text(value, style: textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
