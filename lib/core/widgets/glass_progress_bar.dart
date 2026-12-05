import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../theme/liquid_glass_theme.dart';

/// Independent, accessible progress indicator for a single dimension
/// (`Time`, `Consistency`, `Target`, or `Milestones`).
class GlassProgressBar extends StatelessWidget {
  const GlassProgressBar({
    super.key,
    required this.label,
    required this.valueText,
    required this.fraction,
    required this.gradientColors,
    this.caption,
    this.barHeight = AppSizes.progressBarHeight,
  });

  final String label;
  final String valueText;
  final double fraction;
  final List<Color> gradientColors;
  final String? caption;
  final double barHeight;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;
    final clamped = fraction.clamp(0.0, 1.0);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final percentSemantic = '${(clamped * 100).round()}%';
    final effectiveColors = gradientColors.isEmpty
        ? [glass.accentBlue, glass.accentViolet]
        : gradientColors;

    return Semantics(
      label: '$label: $valueText',
      value: percentSemantic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                Text(label, style: textTheme.labelLarge),
                Text(
                  valueText,
                  style: textTheme.labelLarge?.copyWith(
                    color: effectiveColors.first,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: SizedBox(
              height: barHeight,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: glass.trackBackground),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: clamped),
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    builder: (context, animatedValue, _) {
                      return FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: animatedValue,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            gradient: LinearGradient(colors: effectiveColors),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              caption!,
              style: textTheme.bodySmall?.copyWith(color: glass.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}
