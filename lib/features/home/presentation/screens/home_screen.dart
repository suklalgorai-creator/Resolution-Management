import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/app_error_mapper.dart';
import '../../../../core/widgets/ambient_glass_scaffold.dart';
import '../providers/home_dashboard_providers.dart';
import '../widgets/home_dashboard_cards.dart';
import '../widgets/home_weekly_and_state_cards.dart';

/// Stitch-aligned Home dashboard summarizing today's rhythm, active goals and
/// habits, and the current week's task completion preview.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(homeDashboardProvider);

    return AmbientGlassScaffold(
      title: 'Home',
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.xs),
          child: FilledButton(
            onPressed: () => context.go(AppRoutes.today),
            child: const Text('Go to Today →'),
          ),
        ),
      ],
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: dashboardAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => HomeErrorStateCard(
                message: AppErrorMapper.toUserMessage(error),
                onRetry: () => ref.invalidate(homeDashboardProvider),
              ),
              data: (data) {
                if (data.isEmpty) {
                  return HomeEmptyStateCard(
                    onExploreGoals: () => context.go(AppRoutes.resolutions),
                    onOpenToday: () => context.go(AppRoutes.today),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.xxl,
                  ),
                  children: [
                    HomeAssistantNoteCard(data: data),
                    const SizedBox(height: AppSpacing.sm),
                    HomeTodayOverviewCard(
                      data: data,
                      onTapToday: () => context.go(AppRoutes.today),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    HomeSummaryGrid(
                      data: data,
                      onTapGoals: () => context.go(AppRoutes.resolutions),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    HomeWeeklyPreviewCard(
                      data: data,
                      onTapFullReport: () => context.go(AppRoutes.progress),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
