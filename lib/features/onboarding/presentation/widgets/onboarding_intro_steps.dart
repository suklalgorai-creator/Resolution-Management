import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/liquid_glass_card.dart';

/// Entry Welcome screen (`0`): introduces core philosophy & local-first ethos.
///
/// Omits deferred `"Restore local backup"` per approved Batch 7 scope.
class OnboardingWelcomeStep extends StatelessWidget {
  const OnboardingWelcomeStep({super.key, required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.sm),
        LiquidGlassCard(
          accent: GlassAccent.orange,
          useGradientBorder: true,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      AppColors.accentOrange.withValues(alpha: 0.24),
                      glass.accentViolet.withValues(alpha: 0.20),
                      AppColors.accentBlue.withValues(alpha: 0.20),
                    ],
                  ),
                  border: Border.all(
                    color: AppColors.accentOrange.withValues(alpha: 0.55),
                  ),
                ),
                child: const Icon(
                  Icons.spa_rounded,
                  size: 36,
                  color: AppColors.accentOrange,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Resolution Assistant',
                textAlign: TextAlign.center,
                style: textTheme.headlineLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Attempt over expectations. Consistency over perfection.',
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.accentOrange,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Your personal accountability companion for long-term goals and everyday habits.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: glass.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Divider(color: glass.headerBorderColor, height: 1),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                alignment: WrapAlignment.center,
                children: [
                  _PillarChip(
                    icon: Icons.check_circle_outline_rounded,
                    label: 'Daily Habits',
                    color: glass.completedTone.foreground,
                  ),
                  _PillarChip(
                    icon: Icons.track_changes_rounded,
                    label: 'Long-Term',
                    color: glass.accentViolet,
                  ),
                  const _PillarChip(
                    icon: Icons.lock_outline_rounded,
                    label: 'Local First',
                    color: AppColors.accentBlue,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          width: double.infinity,
          child: GlassPillButton(
            label: 'Get Started',
            icon: Icons.arrow_forward_rounded,
            onPressed: onGetStarted,
          ),
        ),
      ],
    );
  }
}

/// Step 1 of 7: Informational overview of core app pillars.
class OnboardingProductIntroStep extends StatelessWidget {
  const OnboardingProductIntroStep({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Calm, focused accountability.', style: textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Designed to help you build lasting momentum without the noise or guilt.',
          style: textTheme.bodyMedium?.copyWith(color: glass.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        const _FeatureIntroCard(
          icon: Icons.flag_rounded,
          accent: GlassAccent.orange,
          iconColor: AppColors.accentOrange,
          title: 'Long-term Resolutions',
          description: 'Break big goals into calm, achievable milestones.',
        ),
        const SizedBox(height: AppSpacing.sm),
        _FeatureIntroCard(
          icon: Icons.autorenew_rounded,
          accent: GlassAccent.violet,
          iconColor: glass.accentViolet,
          title: 'Flexible Habits',
          description: 'Build daily or recurring rhythms that fit real life.',
        ),
        const SizedBox(height: AppSpacing.sm),
        _FeatureIntroCard(
          icon: Icons.spa_rounded,
          accent: GlassAccent.blue,
          iconColor: glass.completedTone.foreground,
          title: 'Guilt-Free Recovery',
          description:
              'Missed days are opportunities to restart, never failures.',
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          width: double.infinity,
          child: GlassPillButton(
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onPressed: onContinue,
          ),
        ),
      ],
    );
  }
}

/// Step 2 of 7: Temporary in-memory Focus Area & Tone preview (not persisted).
class OnboardingPersonalizationStep extends StatelessWidget {
  const OnboardingPersonalizationStep({
    super.key,
    required this.selectedFocusAreas,
    required this.selectedTone,
    required this.onToggleFocusArea,
    required this.onSelectTone,
    required this.onContinue,
  });

  static const List<String> focusOptions = [
    'Health & Energy',
    'Deep Work',
    'Learning',
    'Mindfulness',
    'Creativity',
    'Personal Finance',
  ];

  static const List<(String title, String subtitle)> toneOptions = [
    (
      'Gentle & Encouraging',
      'Warm check-ins that celebrate small wins and ease you back on track.',
    ),
    (
      'Direct & Structured',
      'Crisp, objective prompts focused on metrics and daily execution.',
    ),
  ];

  final Set<String> selectedFocusAreas;
  final String selectedTone;
  final ValueChanged<String> onToggleFocusArea;
  final ValueChanged<String> onSelectTone;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Personalize your space', style: textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Optional preview to suggest starter defaults. Adaptive coaching arrives in a future update and is not saved globally yet.',
          style: textTheme.bodyMedium?.copyWith(color: glass.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        Text('What are you focusing on?', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final area in focusOptions)
              FilterChip(
                label: Text(area),
                selected: selectedFocusAreas.contains(area),
                onSelected: (_) => onToggleFocusArea(area),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Assistant Tone (Preview)', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        for (final (title, subtitle) in toneOptions) ...[
          LiquidGlassCard(
            accent: selectedTone == title
                ? GlassAccent.orange
                : GlassAccent.neutral,
            useGradientBorder: selectedTone == title,
            onTap: () => onSelectTone(title),
            semanticLabel: '$title tone option',
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle,
                        style: textTheme.bodySmall?.copyWith(
                          color: glass.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  selectedTone == title
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selectedTone == title
                      ? AppColors.accentOrange
                      : glass.textMuted,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: GlassPillButton(
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onPressed: onContinue,
          ),
        ),
      ],
    );
  }
}

class _PillarChip extends StatelessWidget {
  const _PillarChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: context.glass.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _FeatureIntroCard extends StatelessWidget {
  const _FeatureIntroCard({
    required this.icon,
    required this.accent,
    required this.iconColor,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final GlassAccent accent;
  final Color iconColor;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      accent: accent,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.sm),
              color: iconColor.withValues(alpha: 0.16),
              border: Border.all(color: iconColor.withValues(alpha: 0.35)),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  description,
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
