import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_status_badge.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../providers/profile_providers.dart';

/// Local-first identity hero card aligned with Stitch `profile_settings_*`.
///
/// Omits fabricated persona names/emails and communicates local-only status.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      useGradientBorder: true,
      accent: GlassAccent.blue,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  glass.accentOrange,
                  glass.accentPink,
                  glass.accentViolet,
                ],
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: glass.surfaceElevated,
              ),
              child: Icon(
                Icons.person_rounded,
                color: glass.textPrimary,
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Local Profile', style: textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(
                  'Offline-first workspace • Stored on this device',
                  style: textTheme.bodyMedium?.copyWith(
                    color: glass.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Stitch-aligned `Dark | Light | System` appearance selector connected to
/// [themeModeProvider].
class ProfileAppearanceCard extends StatelessWidget {
  const ProfileAppearanceCard({
    super.key,
    required this.selectedMode,
    required this.onModeSelected,
  });

  final ThemeMode selectedMode;
  final ValueChanged<ThemeMode> onModeSelected;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;
    final modeCaption = switch (selectedMode) {
      ThemeMode.dark => 'Dark Liquid Glass active across the app',
      ThemeMode.light => 'Light Liquid Glass active across the app',
      ThemeMode.system => 'Following your device system brightness setting',
    };

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Appearance',
            style: textTheme.labelMedium?.copyWith(color: glass.accentOrange),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: _ThemeOptionButton(
                  label: 'Dark',
                  selected: selectedMode == ThemeMode.dark,
                  onTap: () => onModeSelected(ThemeMode.dark),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _ThemeOptionButton(
                  label: 'Light',
                  selected: selectedMode == ThemeMode.light,
                  onTap: () => onModeSelected(ThemeMode.light),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _ThemeOptionButton(
                  label: 'System',
                  selected: selectedMode == ThemeMode.system,
                  onTap: () => onModeSelected(ThemeMode.system),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            modeCaption,
            style: textTheme.bodySmall?.copyWith(color: glass.textMuted),
          ),
        ],
      ),
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  const _ThemeOptionButton({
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
    final fgColor = selected ? Colors.white : glass.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Theme: $label',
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
                color: selected ? null : glass.cardFillStart,
                borderRadius: BorderRadius.circular(AppRadii.sm),
                border: selected
                    ? null
                    : Border.all(
                        color: glass.headerBorderColor,
                        width: AppSizes.glassBorderWidth,
                      ),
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
                    style: textTheme.labelLarge?.copyWith(color: fgColor),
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

/// Read-only device IANA timezone section (never silently mutates timezone).
class ProfileTimezoneCard extends StatelessWidget {
  const ProfileTimezoneCard({super.key, required this.info});

  final ProfileTimezoneInfo info;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                'Timezone',
                style: textTheme.labelMedium?.copyWith(color: glass.accentBlue),
              ),
              GlassStatusBadge(
                label: info.isFallback ? 'UTC Fallback' : 'Detected',
                icon: info.isFallback
                    ? Icons.warning_amber_rounded
                    : Icons.public_rounded,
                tone: info.isFallback ? glass.pausedTone : glass.completedTone,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(info.humanLabel, style: textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            'IANA identifier: ${info.ianaIdentifier}',
            style: textTheme.bodyMedium?.copyWith(color: glass.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            info.isFallback
                ? 'Device timezone could not be resolved; schedules align safely to UTC.'
                : 'Synced automatically with your device clock for daily task rollovers.',
            style: textTheme.bodySmall?.copyWith(color: glass.textMuted),
          ),
        ],
      ),
    );
  }
}
