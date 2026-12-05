import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/glass_status_badge.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../domain/entities/habit.dart';
import '../utils/habit_display_helpers.dart';

/// Stitch-aligned glass card representing one [Habit] inside Goals -> Habits.
class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    this.isBusy = false,
    required this.onEdit,
    required this.onPause,
    required this.onResume,
    required this.onArchive,
    required this.onUnarchive,
  });

  final Habit habit;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onArchive;
  final VoidCallback onUnarchive;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;
    final isActive = habit.status == HabitStatus.active;
    final isPaused = habit.status == HabitStatus.paused;
    final isArchived = habit.status == HabitStatus.archived;

    return Opacity(
      opacity: isArchived ? 0.78 : 1.0,
      child: LiquidGlassCard(
        useGradientBorder: isActive,
        accent: isActive ? GlassAccent.blue : GlassAccent.neutral,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: glass.activeTone.background,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                    border: Border.all(color: glass.activeTone.border),
                  ),
                  child: Icon(
                    HabitDisplayHelpers.categoryIcon(habit.category),
                    color: glass.activeTone.foreground,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          GlassStatusBadge(
                            label: HabitDisplayHelpers.statusLabel(
                              habit.status,
                            ),
                            icon: HabitDisplayHelpers.statusIcon(habit.status),
                            tone: HabitDisplayHelpers.statusTone(
                              habit.status,
                              glass,
                            ),
                          ),
                          GlassStatusBadge(
                            label: HabitDisplayHelpers.categoryLabel(
                              habit.category,
                            ),
                            icon: Icons.label_outline_rounded,
                            tone: glass.draftTone,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(habit.title, style: textTheme.titleLarge),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              isArchived
                  ? 'Previously ${HabitDisplayHelpers.recurrenceSummary(habit)} • Preserved in history'
                  : HabitDisplayHelpers.recurrenceSummary(habit),
              style: textTheme.bodyMedium?.copyWith(color: glass.textSecondary),
            ),
            if (habit.description != null && habit.description!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                habit.description!,
                style: textTheme.bodySmall?.copyWith(color: glass.textMuted),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (isActive) ...[
                  GlassPillButton(
                    label: 'Edit Schedule',
                    icon: Icons.edit_outlined,
                    variant: GlassButtonVariant.secondary,
                    onPressed: isBusy ? null : onEdit,
                  ),
                  GlassPillButton(
                    label: 'Pause',
                    icon: Icons.pause_rounded,
                    variant: GlassButtonVariant.secondary,
                    onPressed: isBusy ? null : onPause,
                  ),
                  GlassPillButton(
                    label: 'Archive',
                    icon: Icons.archive_outlined,
                    variant: GlassButtonVariant.secondary,
                    onPressed: isBusy ? null : onArchive,
                  ),
                ] else if (isPaused) ...[
                  GlassPillButton(
                    label: 'Resume',
                    icon: Icons.play_arrow_rounded,
                    onPressed: isBusy ? null : onResume,
                  ),
                  GlassPillButton(
                    label: 'Edit Schedule',
                    icon: Icons.edit_outlined,
                    variant: GlassButtonVariant.secondary,
                    onPressed: isBusy ? null : onEdit,
                  ),
                  GlassPillButton(
                    label: 'Archive',
                    icon: Icons.archive_outlined,
                    variant: GlassButtonVariant.secondary,
                    onPressed: isBusy ? null : onArchive,
                  ),
                ] else if (isArchived)
                  GlassPillButton(
                    label: 'Unarchive',
                    icon: Icons.unarchive_outlined,
                    variant: GlassButtonVariant.secondary,
                    onPressed: isBusy ? null : onUnarchive,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
