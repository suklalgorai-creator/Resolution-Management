import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_status_badge.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../domain/entities/daily_task.dart';
import '../../domain/enums/activity_source_type.dart';
import '../../domain/enums/daily_task_status.dart';

class DailyTaskCard extends StatelessWidget {
  const DailyTaskCard({
    super.key,
    required this.task,
    required this.isEditable,
    required this.onStart,
    required this.onComplete,
    required this.onPartial,
    required this.onSkip,
    required this.onUndo,
    required this.onCorrect,
    required this.onViewHistory,
    this.isBusy = false,
  });

  final DailyTask task;
  final bool isEditable;
  final VoidCallback onStart;
  final VoidCallback onComplete;
  final VoidCallback onPartial;
  final VoidCallback onSkip;
  final VoidCallback onUndo;
  final VoidCallback onCorrect;
  final VoidCallback onViewHistory;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = context.glass;
    final statusBadge = _statusPresentation(task.status, glass);
    final isResolution = task.sourceType == ActivitySourceType.resolution;
    final cardAccent = !isEditable || task.status.isResolved
        ? GlassAccent.neutral
        : (isResolution ? GlassAccent.blue : GlassAccent.orange);

    return LiquidGlassCard(
      accent: cardAccent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              GlassStatusBadge(
                label: isResolution ? 'Resolution' : 'Habit',
                icon: isResolution ? Icons.flag_outlined : Icons.repeat_rounded,
                tone: isResolution
                    ? glass.activeTone
                    : StatusTone(
                        foreground: glass.accentOrange,
                        background: glass.accentOrange.withValues(alpha: 0.14),
                        border: glass.accentOrange.withValues(alpha: 0.35),
                      ),
              ),
              GlassStatusBadge(
                label: statusBadge.label,
                icon: statusBadge.icon,
                tone: statusBadge.tone,
              ),
              if (!isEditable)
                GlassStatusBadge(
                  label: 'Read-only',
                  icon: Icons.lock_outline_rounded,
                  tone: glass.draftTone,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            task.titleSnapshot,
            style: theme.textTheme.titleMedium?.copyWith(
              decoration: task.status == DailyTaskStatus.completed
                  ? TextDecoration.lineThrough
                  : null,
              color: task.status == DailyTaskStatus.completed
                  ? glass.textSecondary
                  : glass.textPrimary,
            ),
          ),
          if (_subtitleText(task) != null) ...[
            const SizedBox(height: AppSpacing.xxs + 2),
            Text(
              _subtitleText(task)!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: glass.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (isEditable && task.status == DailyTaskStatus.notStarted)
                OutlinedButton.icon(
                  onPressed: isBusy ? null : onStart,
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text('Start'),
                ),
              if (isEditable && task.status.isUnfinished) ...[
                FilledButton.icon(
                  onPressed: isBusy ? null : onComplete,
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Complete'),
                ),
                OutlinedButton.icon(
                  onPressed: isBusy ? null : onPartial,
                  icon: const Icon(Icons.timelapse_rounded, size: 18),
                  label: const Text('Partial'),
                ),
                TextButton.icon(
                  onPressed: isBusy ? null : onSkip,
                  icon: const Icon(Icons.skip_next_rounded, size: 18),
                  label: const Text('Skip'),
                ),
              ],
              if (isEditable && task.status.isResolved) ...[
                if (task.status != DailyTaskStatus.missed)
                  OutlinedButton.icon(
                    onPressed: isBusy ? null : onUndo,
                    icon: const Icon(Icons.undo_rounded, size: 18),
                    label: const Text('Undo'),
                  ),
                TextButton.icon(
                  onPressed: isBusy ? null : onCorrect,
                  icon: const Icon(Icons.edit_note_rounded, size: 18),
                  label: const Text('Correct'),
                ),
              ],
              TextButton.icon(
                onPressed: isBusy ? null : onViewHistory,
                icon: const Icon(Icons.history_rounded, size: 18),
                label: const Text('History'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String? _subtitleText(DailyTask task) {
    final parts = <String>[];
    if (task.plannedQuantity != null) {
      final unit = task.quantityUnit?.trim();
      final qty = task.plannedQuantity! % 1 == 0
          ? task.plannedQuantity!.toInt().toString()
          : task.plannedQuantity!.toStringAsFixed(1);
      parts.add(unit != null && unit.isNotEmpty ? '$qty $unit' : qty);
    }
    if (task.expectedDurationMinutes != null) {
      parts.add('${task.expectedDurationMinutes} min');
    }
    if (parts.isEmpty) return null;
    return parts.join(' • ');
  }

  _StatusBadgeData _statusPresentation(
    DailyTaskStatus status,
    LiquidGlassThemeExtension glass,
  ) {
    return switch (status) {
      DailyTaskStatus.notStarted => _StatusBadgeData(
        label: 'Not Started',
        icon: Icons.radio_button_unchecked_rounded,
        tone: glass.draftTone,
      ),
      DailyTaskStatus.inProgress => _StatusBadgeData(
        label: 'In Progress',
        icon: Icons.timelapse_rounded,
        tone: glass.activeTone,
      ),
      DailyTaskStatus.completed => _StatusBadgeData(
        label: 'Completed',
        icon: Icons.check_circle_outline_rounded,
        tone: glass.completedTone,
      ),
      DailyTaskStatus.partiallyCompleted => _StatusBadgeData(
        label: 'Partial',
        icon: Icons.pie_chart_outline_rounded,
        tone: glass.pausedTone,
      ),
      DailyTaskStatus.intentionallySkipped => _StatusBadgeData(
        label: 'Skipped',
        icon: Icons.skip_next_rounded,
        tone: glass.archivedTone,
      ),
      DailyTaskStatus.missed => _StatusBadgeData(
        label: 'Missed',
        icon: Icons.error_outline_rounded,
        tone: glass.notAchievedTone,
      ),
    };
  }
}

final class _StatusBadgeData {
  const _StatusBadgeData({
    required this.label,
    required this.icon,
    required this.tone,
  });

  final String label;
  final IconData icon;
  final StatusTone tone;
}
