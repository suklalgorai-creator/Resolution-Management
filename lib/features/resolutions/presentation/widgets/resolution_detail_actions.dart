import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/app_error_mapper.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../domain/entities/resolution.dart';
import '../../domain/exceptions/domain_exceptions.dart';
import '../../domain/usecases/extend_deadline.dart';
import '../../domain/usecases/pause_resolution.dart';
import '../../domain/usecases/resume_resolution.dart';
import '../providers/resolution_detail_provider.dart';
import '../providers/resolution_providers.dart';
import 'resolution_detail_dialogs.dart';

/// Contextual lifecycle actions card for [ResolutionDetailScreen].
class ResolutionDetailActionsCard extends ConsumerWidget {
  const ResolutionDetailActionsCard({super.key, required this.resolution});

  final Resolution resolution;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Actions', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: _buildButtons(context, ref, resolution),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildButtons(
    BuildContext context,
    WidgetRef ref,
    Resolution r,
  ) {
    switch (r.status) {
      case ResolutionStatus.draft:
        return [
          GlassPillButton(
            label: 'Activate',
            icon: Icons.play_arrow_rounded,
            onPressed: () => _runAction(
              context,
              ref,
              () => ref.read(activateResolutionProvider)(r.id),
            ),
          ),
          GlassPillButton(
            label: 'Archive',
            icon: Icons.archive_outlined,
            variant: GlassButtonVariant.secondary,
            onPressed: () => _runAction(
              context,
              ref,
              () => ref.read(archiveResolutionProvider)(r.id),
            ),
          ),
          GlassPillButton(
            label: 'Delete Draft',
            icon: Icons.delete_outline_rounded,
            variant: GlassButtonVariant.destructive,
            onPressed: () => _confirmDelete(context, ref, r.id),
          ),
        ];

      case ResolutionStatus.active:
        return [
          GlassPillButton(
            label: 'Complete',
            icon: Icons.check_circle_outline_rounded,
            onPressed: () => _confirmComplete(context, ref, r.id),
          ),
          GlassPillButton(
            label: 'Pause',
            icon: Icons.pause_rounded,
            variant: GlassButtonVariant.secondary,
            onPressed: () => _pause(context, ref, r.id),
          ),
          GlassPillButton(
            label: 'Extend Deadline',
            icon: Icons.event_repeat_rounded,
            variant: GlassButtonVariant.secondary,
            onPressed: () => _extend(context, ref, r),
          ),
          GlassPillButton(
            label: 'Close Not Achieved',
            icon: Icons.flag_outlined,
            variant: GlassButtonVariant.destructive,
            onPressed: () => _closeNotAchieved(context, ref, r.id),
          ),
          GlassPillButton(
            label: 'Archive',
            icon: Icons.archive_outlined,
            variant: GlassButtonVariant.secondary,
            onPressed: () =>
                _confirmArchive(context, ref, r.id, isActive: true),
          ),
        ];

      case ResolutionStatus.paused:
        return [
          GlassPillButton(
            label: 'Resume',
            icon: Icons.play_arrow_rounded,
            onPressed: () => _resume(context, ref, r.id),
          ),
          GlassPillButton(
            label: 'Extend Deadline',
            icon: Icons.event_repeat_rounded,
            variant: GlassButtonVariant.secondary,
            onPressed: () => _extend(context, ref, r),
          ),
          GlassPillButton(
            label: 'Complete',
            icon: Icons.check_circle_outline_rounded,
            variant: GlassButtonVariant.secondary,
            onPressed: () => _confirmComplete(context, ref, r.id),
          ),
          GlassPillButton(
            label: 'Close Not Achieved',
            icon: Icons.flag_outlined,
            variant: GlassButtonVariant.destructive,
            onPressed: () => _closeNotAchieved(context, ref, r.id),
          ),
          GlassPillButton(
            label: 'Archive',
            icon: Icons.archive_outlined,
            variant: GlassButtonVariant.secondary,
            onPressed: () =>
                _confirmArchive(context, ref, r.id, isActive: false),
          ),
        ];

      case ResolutionStatus.completed:
      case ResolutionStatus.notAchieved:
        return [
          GlassPillButton(
            label: 'Archive',
            icon: Icons.archive_outlined,
            variant: GlassButtonVariant.secondary,
            onPressed: () => _runAction(
              context,
              ref,
              () => ref.read(archiveResolutionProvider)(r.id),
            ),
          ),
        ];

      case ResolutionStatus.archived:
        return [
          GlassPillButton(
            label: 'Restore',
            icon: Icons.unarchive_outlined,
            onPressed: () => _runAction(
              context,
              ref,
              () => ref.read(unarchiveResolutionProvider)(r.id),
            ),
          ),
          GlassPillButton(
            label: 'Delete Permanently',
            icon: Icons.delete_forever_outlined,
            variant: GlassButtonVariant.destructive,
            onPressed: () => _confirmDelete(context, ref, r.id),
          ),
        ];
    }
  }

  Future<void> _runAction(
    BuildContext context,
    WidgetRef ref,
    Future<Object?> Function() action,
  ) async {
    try {
      await action();
      ref.invalidate(resolutionDetailProvider(resolution.id));
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppErrorMapper.toUserMessage(e))),
        );
      }
    }
  }

  Future<void> _pause(BuildContext context, WidgetRef ref, String id) async {
    final result = await showPauseResolutionDialog(context);
    if (result != null && context.mounted) {
      await _runAction(
        context,
        ref,
        () => ref.read(pauseResolutionProvider)(
          PauseResolutionCommand(
            resolutionId: id,
            pausePolicy: result.policy,
            reason: result.reason,
          ),
        ),
      );
    }
  }

  Future<void> _resume(BuildContext context, WidgetRef ref, String id) async {
    try {
      await ref.read(resumeResolutionProvider)(
        ResumeResolutionCommand(resolutionId: id),
      );
      ref.invalidate(resolutionDetailProvider(id));
    } on DomainValidationException catch (e) {
      if (!context.mounted) return;
      final choice = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Original Deadline Passed'),
          content: Text(e.message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop('cancel'),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop('ongoing'),
              child: const Text('Make Ongoing'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop('extend'),
              child: const Text('Pick New Date'),
            ),
          ],
        ),
      );
      if (choice == 'ongoing' && context.mounted) {
        await _runAction(
          context,
          ref,
          () => ref.read(resumeResolutionProvider)(
            ResumeResolutionCommand(resolutionId: id, convertToOngoing: true),
          ),
        );
      } else if (choice == 'extend' && context.mounted) {
        final today = ref.read(appClockProvider).todayLocal();
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime(
            today.year,
            today.month,
            today.day,
          ).add(const Duration(days: 14)),
          firstDate: DateTime(today.year, today.month, today.day),
          lastDate: DateTime(2035),
        );
        if (picked != null && context.mounted) {
          await _runAction(
            context,
            ref,
            () => ref.read(resumeResolutionProvider)(
              ResumeResolutionCommand(
                resolutionId: id,
                newEndDate: LocalDate.fromDateTime(picked),
              ),
            ),
          );
        }
      }
    }
  }

  Future<void> _extend(
    BuildContext context,
    WidgetRef ref,
    Resolution r,
  ) async {
    final today = ref.read(appClockProvider).todayLocal();
    final base = (r.endDate != null && r.endDate! > today) ? r.endDate! : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(
        base.year,
        base.month,
        base.day,
      ).add(const Duration(days: 7)),
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(2035),
    );
    if (picked != null && context.mounted) {
      await _runAction(
        context,
        ref,
        () => ref.read(extendDeadlineProvider)(
          ExtendDeadlineCommand(
            resolutionId: r.id,
            newEndDate: LocalDate.fromDateTime(picked),
          ),
        ),
      );
    }
  }

  Future<void> _confirmComplete(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final confirmed = await showActionConfirmationDialog(
      context,
      title: 'Complete Resolution?',
      message:
          'Your activity history will be preserved, and future scheduled '
          'tasks and reminders will stop.',
      confirmLabel: 'Confirm Complete',
    );
    if (confirmed && context.mounted) {
      await _runAction(
        context,
        ref,
        () => ref.read(completeResolutionProvider)(
          resolutionId: id,
          confirmedByUser: true,
        ),
      );
    }
  }

  Future<void> _closeNotAchieved(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final reason = await showNotAchievedDialog(context);
    if (reason != null && context.mounted) {
      await _runAction(
        context,
        ref,
        () => ref.read(closeNotAchievedProvider)(
          resolutionId: id,
          closureReason: reason,
        ),
      );
    }
  }

  Future<void> _confirmArchive(
    BuildContext context,
    WidgetRef ref,
    String id, {
    required bool isActive,
  }) async {
    final confirmed = await showActionConfirmationDialog(
      context,
      title: 'Archive Resolution?',
      message: isActive
          ? 'Archiving stops future daily tasks and reminders while keeping '
                'all history recoverable.'
          : 'Move this resolution to Archive? Its history stays preserved.',
      confirmLabel: 'Archive',
    );
    if (confirmed && context.mounted) {
      await _runAction(
        context,
        ref,
        () => ref.read(archiveResolutionProvider)(id),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final confirmed = await showActionConfirmationDialog(
      context,
      title: 'Delete Permanently?',
      message:
          'This removes the resolution and its linked history permanently.',
      confirmLabel: 'Delete',
    );
    if (confirmed && context.mounted) {
      await _runAction(
        context,
        ref,
        () => ref.read(resolutionRepositoryProvider).hardDelete(id),
      );
      if (context.mounted) context.pop();
    }
  }
}
