import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/utils/app_error_mapper.dart';
import '../../../../core/widgets/ambient_glass_scaffold.dart';
import '../../../../core/widgets/glass_status_badge.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../domain/entities/resolution.dart';
import '../providers/resolution_detail_provider.dart';
import '../providers/resolution_providers.dart';
import '../utils/resolution_display_helpers.dart';
import '../widgets/edit_resolution_sheet.dart';
import '../widgets/resolution_detail_actions.dart';
import '../widgets/resolution_detail_dialogs.dart';
import '../widgets/resolution_detail_info_cards.dart';
import '../widgets/resolution_detail_progress_cards.dart';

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
        ResolutionDetailOverviewCard(data: data),
        const SizedBox(height: AppSpacing.md),
        ResolutionDetailProgressCard(
          data: data,
          onLogTargetProgress: () => _logTargetProgress(context, ref, r),
        ),
        const SizedBox(height: AppSpacing.md),
        ResolutionDetailScheduleCard(data: data),
        const SizedBox(height: AppSpacing.md),
        if (data.milestones.isNotEmpty) ...[
          ResolutionDetailMilestonesCard(
            data: data,
            onToggleMilestone: (id) => _execute(
              context,
              ref,
              () => ref.read(toggleMilestoneProvider)(id),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        ResolutionDetailHistoryCard(data: data),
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
                Tooltip(
                  message: 'Edit Resolution',
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(
                        AppSizes.minTouchTarget,
                        AppSizes.minTouchTarget,
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit'),
                    onPressed: () => _editResolution(context, ref, r),
                  ),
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
          if (data.progress.targetProgress.hasTarget ||
              data.milestones.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (data.progress.targetProgress.hasTarget)
                  Expanded(
                    child: _HeroMetricTile(
                      label: 'Target Progress',
                      value:
                          '${ResolutionDisplayHelpers.formatNumber(data.progress.targetProgress.achievedValue)} / '
                                  '${ResolutionDisplayHelpers.formatNumber(data.progress.targetProgress.targetValue ?? 0)} '
                                  '${data.progress.targetProgress.targetUnit ?? ''}'
                              .trim(),
                    ),
                  ),
                if (data.progress.targetProgress.hasTarget &&
                    data.milestones.isNotEmpty)
                  const SizedBox(width: AppSpacing.xs),
                if (data.milestones.isNotEmpty)
                  Expanded(
                    child: _HeroMetricTile(
                      label: 'Milestones',
                      value:
                          '${data.progress.milestoneProgress.completedCount} / '
                          '${data.milestones.length} reached',
                      accentColor: glass.accentViolet,
                    ),
                  ),
              ],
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
    final command = await showEditResolutionSheet(context, data: data);
    if (command != null && context.mounted) {
      await _execute(
        context,
        ref,
        () => ref.read(editResolutionProvider)(command),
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

class _HeroMetricTile extends StatelessWidget {
  const _HeroMetricTile({
    required this.label,
    required this.value,
    this.accentColor,
  });

  final String label;
  final String value;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: glass.cardFillStart,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(
          color: glass.headerBorderColor,
          width: AppSizes.glassBorderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(color: glass.textMuted),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(color: accentColor),
          ),
        ],
      ),
    );
  }
}
