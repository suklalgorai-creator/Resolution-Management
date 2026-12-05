import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../theme/liquid_glass_theme.dart';

/// Accessible status/priority pill pairing icon + text + tinted surface
/// (never communicates status through color alone).
class GlassStatusBadge extends StatelessWidget {
  const GlassStatusBadge({
    super.key,
    required this.label,
    required this.icon,
    required this.tone,
  });

  final String label;
  final IconData icon;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: tone.foreground,
      fontWeight: FontWeight.w600,
    );

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs + 2,
        ),
        decoration: BoxDecoration(
          color: tone.background,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(
            color: tone.border,
            width: AppSizes.glassBorderWidth,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: tone.foreground),
            const SizedBox(width: AppSpacing.xxs + 2),
            Flexible(
              child: Text(
                label,
                style: textStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
