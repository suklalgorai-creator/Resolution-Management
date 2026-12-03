import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/utils/app_error_mapper.dart';
import '../../../../core/widgets/ambient_glass_scaffold.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/glass_progress_bar.dart';
import '../../../../core/widgets/glass_status_badge.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../domain/entities/resolution.dart';
import '../../domain/usecases/edit_resolution.dart';
import '../providers/resolution_detail_provider.dart';
import '../providers/resolution_providers.dart';
import '../utils/resolution_display_helpers.dart';
import '../widgets/resolution_detail_actions.dart';
import '../widgets/resolution_detail_dialogs.dart';

/// Full Resolution Detail Screen (`01-prd-resolution-management.md` §10.1).
class ResolutionDetailScreen extends ConsumerWidget {
  const ResolutionDetailScreen({super.key, required this.resolutionId});

  final String resolutionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(resolutionDetailProvider(resolutionId));
    final glass = context.glass;

    return AmbientGlassScaffold(
      title: 'Resolution Details',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: detailAsync.when(
            data: (data) {
              if (data == null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text(
                      'Resolution not found.',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                );
              }
              return _DetailBody(data: data);
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  AppErrorMapper.toUserMessage(
                    err,
                    fallback: 'Unable to load resolution details.',
                  ),
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: glass.textSecondary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.data});

  final ResolutionDetailViewData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = data.resolution;
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _buildHeaderCard(context, ref, r, glass, textTheme),
        const SizedBox(height: AppSpacing.md),
        _buildOverviewCard(r, glass, textTheme),
        const SizedBox(height: AppSpacing.md),
        _buildProgressCard(context, ref, r, glass, textTheme),
        const SizedBox(height: AppSpacing.md),
        _buildScheduleCard(glass, textTheme),
        const SizedBox(height: AppSpacing.md),
        if (data.milestones.isNotEmpty) ...[
          _buildMilestonesCard(context, ref, r, textTheme),
          const SizedBox(height: AppSpacing.md),
        ],
        _buildHistoryCard(glass, textTheme),
        const SizedBox(height: AppSpacing.md),
        ResolutionDetailActionsCard(resolution: r),
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }

  Widget _buildHeaderCard(
    BuildContext context,
    WidgetRef ref,
    Resolution r,
    LiquidGlassThemeExtension glass,
    TextTheme textTheme,
  ) {
    return LiquidGlassCard(
      useGradientBorder: true,
      accent: GlassAccent.blue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(r.title, style: textTheme.headlineMedium)),
              if (!r.status.isTerminal && r.status != ResolutionStatus.archived)
                IconButton(
                  tooltip: 'Edit Resolution',
                  constraints: const BoxConstraints(
                    minWidth: AppSizes.minTouchTarget,
                    minHeight: AppSizes.minTouchTarget,
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editResolution(context, ref, r),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              GlassStatusBadge(
                label: ResolutionDisplayHelpers.statusLabel(r.status),
                icon: ResolutionDisplayHelpers.statusIcon(r.status),
                tone: ResolutionDisplayHelpers.statusTone(r.status, glass),
              ),
              GlassStatusBadge(
                label: ResolutionDisplayHelpers.priorityLabel(r.priority),
                icon: ResolutionDisplayHelpers.priorityIcon(r.priority),
                tone: ResolutionDisplayHelpers.priorityTone(r.priority, glass),
              ),
              GlassStatusBadge(
                label: ResolutionDisplayHelpers.categoryLabel(r.category),
                icon: Icons.category_outlined,
                tone: glass.draftTone,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(
    Resolution r,
    LiquidGlassThemeExtension glass,
    TextTheme textTheme,
  ) {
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

  Widget _buildProgressCard(
    BuildContext context,
    WidgetRef ref,
    Resolution r,
    LiquidGlassThemeExtension glass,
    TextTheme textTheme,
  ) {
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
                onPressed: () => _logTargetProgress(context, ref, r),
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

  Widget _buildScheduleCard(
    LiquidGlassThemeExtension glass,
    TextTheme textTheme,
  ) {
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

  Widget _buildMilestonesCard(
    BuildContext context,
    WidgetRef ref,
    Resolution r,
    TextTheme textTheme,
  ) {
    final locked = r.status.isTerminal || r.status == ResolutionStatus.archived;
    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Milestones', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          for (final milestone in data.milestones)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: milestone.isCompleted,
              title: Text(
                milestone.title,
                style: textTheme.bodyLarge?.copyWith(
                  decoration: milestone.isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
              subtitle: milestone.description == null
                  ? null
                  : Text(milestone.description!),
              onChanged: locked
                  ? null
                  : (_) => _execute(
                      context,
                      ref,
                      () => ref.read(toggleMilestoneProvider)(milestone.id),
                    ),
            ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(
    LiquidGlassThemeExtension glass,
    TextTheme textTheme,
  ) {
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

  Future<void> _editResolution(
    BuildContext context,
    WidgetRef ref,
    Resolution r,
  ) async {
    final result = await showEditResolutionDialog(context, r);
    if (result != null && context.mounted) {
      await _execute(
        context,
        ref,
        () => ref.read(editResolutionProvider)(
          EditResolutionCommand(
            resolutionId: r.id,
            title: result.title,
            priority: result.priority,
          ),
        ),
      );
    }
  }

  Future<void> _logTargetProgress(
    BuildContext context,
    WidgetRef ref,
    Resolution r,
  ) async {
    final delta = await showLogTargetDialog(context, r.targetUnit);
    if (delta != null && context.mounted) {
      await _execute(
        context,
        ref,
        () => ref
            .read(recordTargetProgressProvider)
            .logManual(resolutionId: r.id, deltaValue: delta),
      );
    }
  }

  Future<void> _execute(
    BuildContext context,
    WidgetRef ref,
    Future<Object?> Function() action,
  ) async {
    try {
      await action();
      ref.invalidate(resolutionDetailProvider(data.resolution.id));
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppErrorMapper.toUserMessage(e))),
        );
      }
    }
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
