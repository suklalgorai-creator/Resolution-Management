import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../core/utils/app_error_mapper.dart';
import '../../../../core/widgets/ambient_glass_scaffold.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../providers/progress_providers.dart';
import '../widgets/progress_breakdown_card.dart';
import '../widgets/progress_consistency_card.dart';
import '../widgets/progress_history_card.dart';
import '../widgets/progress_period_switcher.dart';

/// Stitch-aligned Progress & Analytics tab backed by Phase 5.6 calculators.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(progressPeriodProvider);
    final summaryAsync = ref.watch(progressAnalyticsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final glass = context.glass;

    return AmbientGlassScaffold(
      title: 'Progress',
      actions: [
        IconButton(
          tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
          constraints: const BoxConstraints(
            minWidth: AppSizes.minTouchTarget,
            minHeight: AppSizes.minTouchTarget,
          ),
          icon: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          ),
          onPressed: () => ref
              .read(themeModeProvider.notifier)
              .toggleLightDark(Theme.of(context).brightness),
        ),
      ],
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: summaryAsync.when(
            data: (summary) {
              if (!summary.hasAnyData) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    96,
                  ),
                  children: [
                    ProgressPeriodSwitcher(
                      selected: period,
                      onChanged: (p) =>
                          ref.read(progressPeriodProvider.notifier).select(p),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _EmptyProgressState(
                      onViewGoals: () => context.go(AppRoutes.resolutions),
                      onGoToToday: () => context.go(AppRoutes.today),
                    ),
                  ],
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  96,
                ),
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    children: [
                      Text(
                        'Analytics & History',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: glass.accentBlue,
                        ),
                      ),
                      Text(
                        period.badgeLabel,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: glass.completedTone.foreground),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ProgressPeriodSwitcher(
                    selected: period,
                    onChanged: (p) =>
                        ref.read(progressPeriodProvider.notifier).select(p),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ProgressConsistencyCard(summary: summary),
                  const SizedBox(height: AppSpacing.md),
                  ProgressBreakdownCard(summary: summary),
                  const SizedBox(height: AppSpacing.md),
                  ProgressHistoryCard(entries: summary.recentActivities),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppErrorMapper.toUserMessage(
                        error,
                        fallback: 'Unable to load progress analytics.',
                      ),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: glass.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    GlassPillButton(
                      label: 'Retry',
                      icon: Icons.refresh_rounded,
                      variant: GlassButtonVariant.secondary,
                      onPressed: () =>
                          ref.invalidate(progressAnalyticsProvider),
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

class _EmptyProgressState extends StatelessWidget {
  const _EmptyProgressState({
    required this.onViewGoals,
    required this.onGoToToday,
  });

  final VoidCallback onViewGoals;
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      useGradientBorder: true,
      accent: GlassAccent.blue,
      child: Column(
        children: [
          Icon(Icons.insights_outlined, size: 42, color: glass.accentBlue),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'No activity analytics yet',
            style: textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Complete tasks on Today or add goals and habits to see your '
            'consistency trends and breakdown.',
            style: textTheme.bodyMedium?.copyWith(color: glass.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            alignment: WrapAlignment.center,
            children: [
              GlassPillButton(
                label: 'Go to Today',
                icon: Icons.today_rounded,
                onPressed: onGoToToday,
              ),
              GlassPillButton(
                label: 'View Goals',
                icon: Icons.flag_outlined,
                variant: GlassButtonVariant.secondary,
                onPressed: onViewGoals,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
