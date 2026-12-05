import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../domain/entities/progress_summary.dart';

/// Stitch-aligned `Daily | Weekly | Monthly` segmented glass period switcher.
class ProgressPeriodSwitcher extends StatelessWidget {
  const ProgressPeriodSwitcher({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final ProgressPeriod selected;
  final ValueChanged<ProgressPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;

    return Container(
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
          for (var i = 0; i < ProgressPeriod.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: _PeriodOptionButton(
                label: ProgressPeriod.values[i].label,
                selected: ProgressPeriod.values[i] == selected,
                onTap: () => onChanged(ProgressPeriod.values[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PeriodOptionButton extends StatelessWidget {
  const _PeriodOptionButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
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
      label: label,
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
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: textTheme.labelLarge?.copyWith(color: color),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
