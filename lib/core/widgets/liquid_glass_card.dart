import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../theme/liquid_glass_theme.dart';

enum GlassAccent { neutral, blue, violet, pink, orange }

/// Scrolling-safe frosted card with 1px gradient/hairline border and
/// high-contrast translucent surface fill. Avoids per-card `BackdropFilter`
/// so Android scrolling stays smooth.
class LiquidGlassCard extends StatelessWidget {
  const LiquidGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.borderRadius = AppRadii.lg,
    this.accent = GlassAccent.neutral,
    this.useGradientBorder = false,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final GlassAccent accent;

  /// Gradient borders are applied selectively for important/highlighted cards
  /// (`useGradientBorder == true` or non-neutral [accent]); standard cards use
  /// a subtle neutral hairline glass border.
  final bool useGradientBorder;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final hasGradientBorder =
        useGradientBorder || accent != GlassAccent.neutral;
    final borderColors = _borderGradientColors(glass);
    final outerRadius = BorderRadius.circular(borderRadius);
    final innerRadius = BorderRadius.circular(
      (borderRadius - AppSizes.glassBorderWidth).clamp(0.0, borderRadius),
    );

    final content = Container(
      decoration: BoxDecoration(
        borderRadius: outerRadius,
        color: hasGradientBorder ? null : glass.headerBorderColor,
        gradient: hasGradientBorder
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: borderColors,
              )
            : null,
      ),
      padding: const EdgeInsets.all(AppSizes.glassBorderWidth),
      child: Material(
        color: Colors.transparent,
        borderRadius: innerRadius,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: innerRadius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [glass.cardFillStart, glass.cardFillEnd],
            ),
          ),
          child: InkWell(
            borderRadius: innerRadius,
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );

    if (semanticLabel == null) return content;

    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      child: content,
    );
  }

  List<Color> _borderGradientColors(LiquidGlassThemeExtension glass) {
    return switch (accent) {
      GlassAccent.neutral => [
        glass.cardBorderStart,
        glass.cardBorderMid,
        glass.cardBorderEnd,
      ],
      GlassAccent.blue => [
        glass.accentBlue.withValues(alpha: 0.65),
        glass.accentBlue.withValues(alpha: 0.20),
      ],
      GlassAccent.violet => [
        glass.accentViolet.withValues(alpha: 0.65),
        glass.accentViolet.withValues(alpha: 0.20),
      ],
      GlassAccent.pink => [
        glass.accentPink.withValues(alpha: 0.65),
        glass.accentPink.withValues(alpha: 0.20),
      ],
      GlassAccent.orange => [
        glass.accentOrange.withValues(alpha: 0.65),
        glass.accentOrange.withValues(alpha: 0.20),
      ],
    };
  }
}
