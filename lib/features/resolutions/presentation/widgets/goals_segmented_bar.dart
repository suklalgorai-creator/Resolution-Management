import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/liquid_glass_card.dart';

enum GoalsSection { resolutions, habits }

/// Stitch-aligned 2-segment switcher (`Resolutions | Habits`) for the Goals tab.
///
/// Renders each tab label and live count separately so semantics and widget
/// finders on `'Resolutions'` and `'Habits'` match cleanly.
class GoalsSegmentedBar extends StatelessWidget {
  const GoalsSegmentedBar({
    super.key,
    required this.selected,
    required this.resolutionsCount,
    required this.habitsCount,
    required this.onChanged,
  });

  final GoalsSection selected;
  final int resolutionsCount;
  final int habitsCount;
  final ValueChanged<GoalsSection> onChanged;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xxs,
      ),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: glass.cardFillStart,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: glass.headerBorderColor,
            width: AppSizes.glassBorderWidth,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: _SegmentButton(
                label: 'Resolutions',
                count: resolutionsCount,
                selected: selected == GoalsSection.resolutions,
                onTap: () => onChanged(GoalsSection.resolutions),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _SegmentButton(
                label: 'Habits',
                count: habitsCount,
                selected: selected == GoalsSection.habits,
                onTap: () => onChanged(GoalsSection.habits),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;
    final color = selected ? Colors.white : glass.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: '$label ($count)',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.sm),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.minTouchTarget,
            ),
            child: Ink(
              decoration: BoxDecoration(
                gradient: selected
                    ? LinearGradient(
                        colors: [
                          glass.accentOrange,
                          AppColors.accentOrangeBright,
                        ],
                      )
                    : null,
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: textTheme.labelLarge?.copyWith(color: color),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '($count)',
                      style: textTheme.labelMedium?.copyWith(
                        color: color.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stitch `+ New Goal` chooser letting users start a Resolution or a Habit.
Future<GoalsSection?> showNewGoalChooserSheet(BuildContext context) {
  return showModalBottomSheet<GoalsSection>(
    context: context,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final glass = context.glass;
      final textTheme = Theme.of(context).textTheme;
      return Container(
        decoration: BoxDecoration(
          color: glass.canvasColor,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadii.lg),
          ),
          border: Border.all(color: glass.headerBorderColor),
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Create New Goal', style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            LiquidGlassCard(
              useGradientBorder: true,
              accent: GlassAccent.orange,
              onTap: () =>
                  Navigator.of(sheetContext).pop(GoalsSection.resolutions),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.flag_rounded, color: glass.accentOrange),
                title: const Text('New Resolution'),
                subtitle: const Text(
                  'Long-term goal with targets, milestones, and schedule',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            LiquidGlassCard(
              accent: GlassAccent.blue,
              onTap: () => Navigator.of(sheetContext).pop(GoalsSection.habits),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.repeat_rounded, color: glass.accentBlue),
                title: const Text('New Recurring Habit'),
                subtitle: const Text(
                  'Daily, weekday, or interval routine for Today tasks',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            ),
          ],
        ),
      );
    },
  );
}
