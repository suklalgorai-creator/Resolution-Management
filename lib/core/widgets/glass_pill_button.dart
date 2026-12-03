import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../theme/liquid_glass_theme.dart';

enum GlassButtonVariant { primary, secondary, destructive }

/// Accessible pill action button meeting Android `48×48 dp` minimum touch targets.
class GlassPillButton extends StatelessWidget {
  const GlassPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = GlassButtonVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final GlassButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    final BoxDecoration decoration;
    final Color foreground;

    switch (variant) {
      case GlassButtonVariant.primary:
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          gradient: const LinearGradient(
            colors: [AppColors.accentBlue, AppColors.accentPink],
          ),
        );
        foreground = Colors.white;
      case GlassButtonVariant.secondary:
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          color: glass.cardFillStart,
          border: Border.all(
            color: glass.headerBorderColor,
            width: AppSizes.glassBorderWidth,
          ),
        );
        foreground = glass.textPrimary;
      case GlassButtonVariant.destructive:
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          color: glass.notAchievedTone.background,
          border: Border.all(
            color: glass.notAchievedTone.border,
            width: AppSizes.glassBorderWidth,
          ),
        );
        foreground = glass.notAchievedTone.foreground;
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppSizes.minTouchTarget,
        minWidth: AppSizes.minTouchTarget,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Ink(
          decoration: decoration,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: foreground),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: textTheme.labelLarge?.copyWith(color: foreground),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
