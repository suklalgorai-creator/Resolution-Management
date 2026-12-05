import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../theme/liquid_glass_theme.dart';

enum GlassButtonVariant { primary, secondary, destructive }

/// Accessible pill action button meeting Android `48×48 dp` minimum touch
/// targets with explicit primary, secondary, destructive, and disabled states.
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
    final isEnabled = onPressed != null;

    final BoxDecoration decoration;
    final Color foreground;

    switch (variant) {
      case GlassButtonVariant.primary:
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          color: isEnabled ? null : glass.trackBackground,
          gradient: isEnabled
              ? LinearGradient(
                  colors: [AppColors.accentBlue, glass.accentViolet],
                )
              : null,
          border: isEnabled
              ? null
              : Border.all(
                  color: glass.headerBorderColor,
                  width: AppSizes.glassBorderWidth,
                ),
        );
        foreground = isEnabled ? Colors.white : glass.textMuted;
      case GlassButtonVariant.secondary:
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          color: isEnabled ? glass.cardFillStart : glass.trackBackground,
          border: Border.all(
            color: glass.headerBorderColor,
            width: AppSizes.glassBorderWidth,
          ),
        );
        foreground = isEnabled ? glass.textPrimary : glass.textMuted;
      case GlassButtonVariant.destructive:
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          color: isEnabled
              ? glass.notAchievedTone.background
              : glass.trackBackground,
          border: Border.all(
            color: isEnabled
                ? glass.notAchievedTone.border
                : glass.headerBorderColor,
            width: AppSizes.glassBorderWidth,
          ),
        );
        foreground = isEnabled
            ? glass.notAchievedTone.foreground
            : glass.textMuted;
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppSizes.minTouchTarget,
        minWidth: AppSizes.minTouchTarget,
      ),
      child: Semantics(
        button: true,
        enabled: isEnabled,
        label: label,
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
                        style: textTheme.labelLarge?.copyWith(
                          color: foreground,
                        ),
                        overflow: TextOverflow.ellipsis,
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
