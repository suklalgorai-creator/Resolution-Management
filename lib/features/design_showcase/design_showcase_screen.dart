import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/theme/liquid_glass_theme.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../core/widgets/ambient_glass_scaffold.dart';
import '../../core/widgets/glass_pill_button.dart';
import '../../core/widgets/glass_progress_bar.dart';
import '../../core/widgets/glass_status_badge.dart';
import '../../core/widgets/liquid_glass_card.dart';

/// Dedicated Phase 3 Design System Showcase screen for verifying Liquid Glass
/// tokens, selective blur, accessibility, and Light/Dark parity.
class DesignShowcaseScreen extends ConsumerWidget {
  const DesignShowcaseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return AmbientGlassScaffold(
      title: 'Liquid Glass System',
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.xs),
          child: IconButton(
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            constraints: const BoxConstraints(
              minWidth: AppSizes.minTouchTarget,
              minHeight: AppSizes.minTouchTarget,
            ),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleLightDark(brightness);
            },
          ),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _ThemeHeaderBanner(isDark: isDark),
          const SizedBox(height: AppSpacing.md),
          _AccentPaletteCard(glass: glass),
          const SizedBox(height: AppSpacing.md),
          _TypographyCard(textTheme: textTheme),
          const SizedBox(height: AppSpacing.md),
          _BadgesCard(glass: glass),
          const SizedBox(height: AppSpacing.md),
          _IndependentProgressCard(glass: glass),
          const SizedBox(height: AppSpacing.md),
          const _ButtonsShowcaseCard(),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _ThemeHeaderBanner extends ConsumerWidget {
  const _ThemeHeaderBanner({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final glass = context.glass;

    return LiquidGlassCard(
      accent: GlassAccent.blue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isDark ? 'Deep Black Dark Theme' : 'Frosted White Light Theme',
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Selective header blur • High-contrast frosted cards • '
            'Blue, Pink & Orange accents',
            style: textTheme.bodyMedium?.copyWith(color: glass.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              GlassPillButton(
                label: 'Light',
                icon: Icons.light_mode_outlined,
                variant: isDark
                    ? GlassButtonVariant.secondary
                    : GlassButtonVariant.primary,
                onPressed: () => ref
                    .read(themeModeProvider.notifier)
                    .setThemeMode(ThemeMode.light),
              ),
              GlassPillButton(
                label: 'Dark',
                icon: Icons.dark_mode_outlined,
                variant: isDark
                    ? GlassButtonVariant.primary
                    : GlassButtonVariant.secondary,
                onPressed: () => ref
                    .read(themeModeProvider.notifier)
                    .setThemeMode(ThemeMode.dark),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccentPaletteCard extends StatelessWidget {
  const _AccentPaletteCard({required this.glass});

  final LiquidGlassThemeExtension glass;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Brand Accents', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _ColorSwatchTile(label: 'Blue', color: glass.accentBlue),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _ColorSwatchTile(label: 'Pink', color: glass.accentPink),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _ColorSwatchTile(
                  label: 'Orange',
                  color: glass.accentOrange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ColorSwatchTile extends StatelessWidget {
  const _ColorSwatchTile({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _TypographyCard extends StatelessWidget {
  const _TypographyCard({required this.textTheme});

  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Editorial Typography', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Text('Display Title', style: textTheme.displaySmall),
          const SizedBox(height: AppSpacing.xxs),
          Text('Section Headline', style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text('Card Title & Hierarchy', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Body copy stays legible across frosted light and deep black surfaces.',
            style: textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Secondary metadata • Remaining duration & motivation anchor',
            style: textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _BadgesCard extends StatelessWidget {
  const _BadgesCard({required this.glass});

  final LiquidGlassThemeExtension glass;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      accent: GlassAccent.pink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Accessible Status & Priority Pills',
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              GlassStatusBadge(
                label: 'Active',
                icon: Icons.play_circle_outline_rounded,
                tone: glass.activeTone,
              ),
              GlassStatusBadge(
                label: 'Paused',
                icon: Icons.pause_circle_outline_rounded,
                tone: glass.pausedTone,
              ),
              GlassStatusBadge(
                label: 'Completed',
                icon: Icons.check_circle_outline_rounded,
                tone: glass.completedTone,
              ),
              GlassStatusBadge(
                label: 'Not Achieved',
                icon: Icons.flag_outlined,
                tone: glass.notAchievedTone,
              ),
              GlassStatusBadge(
                label: 'Draft',
                icon: Icons.edit_note_rounded,
                tone: glass.draftTone,
              ),
              GlassStatusBadge(
                label: 'Archived',
                icon: Icons.archive_outlined,
                tone: glass.archivedTone,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IndependentProgressCard extends StatelessWidget {
  const _IndependentProgressCard({required this.glass});

  final LiquidGlassThemeExtension glass;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      accent: GlassAccent.orange,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Independent Progress Bars', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          GlassProgressBar(
            label: 'Time Elapsed',
            valueText: '33% • 60 days left',
            fraction: 0.33,
            gradientColors: [glass.accentBlue, AppColors.accentBlueBright],
            caption: 'Time elapsed does not auto-complete the resolution.',
          ),
          const SizedBox(height: AppSpacing.md),
          GlassProgressBar(
            label: 'Activity Consistency',
            valueText: '78% (14 / 18)',
            fraction: 0.78,
            gradientColors: [glass.accentPink, AppColors.accentPinkBright],
            caption: 'Excludes rest days, paused spans, and future tasks.',
          ),
          const SizedBox(height: AppSpacing.md),
          GlassProgressBar(
            label: 'Target Achievement',
            valueText: '24 / 20 books (120%)',
            fraction: 1.0,
            gradientColors: [glass.accentOrange, AppColors.accentOrangeBright],
            caption: 'Bar caps at 100% while displaying full overshoot value.',
          ),
          const SizedBox(height: AppSpacing.md),
          GlassProgressBar(
            label: 'Milestones',
            valueText: '3 of 6 milestones',
            fraction: 0.5,
            gradientColors: [glass.accentBlue, glass.accentPink],
          ),
        ],
      ),
    );
  }
}

class _ButtonsShowcaseCard extends StatelessWidget {
  const _ButtonsShowcaseCard();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Action Buttons (≥48dp Targets)', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              GlassPillButton(
                label: 'Activate',
                icon: Icons.rocket_launch_outlined,
                onPressed: () {},
              ),
              GlassPillButton(
                label: 'Pause',
                icon: Icons.pause_rounded,
                variant: GlassButtonVariant.secondary,
                onPressed: () {},
              ),
              GlassPillButton(
                label: 'Close',
                icon: Icons.close_rounded,
                variant: GlassButtonVariant.destructive,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
