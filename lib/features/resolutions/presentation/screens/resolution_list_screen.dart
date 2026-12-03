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
import '../../domain/entities/resolution.dart';
import '../../domain/entities/resolution_pause_record.dart';
import '../../domain/entities/resolution_progress.dart';
import '../providers/resolution_providers.dart';
import '../widgets/resolution_list_card.dart';

enum ResolutionListFilter {
  active('Active', {ResolutionStatus.active}),
  paused('Paused', {ResolutionStatus.paused}),
  drafts('Drafts', {ResolutionStatus.draft}),
  closed('Closed', {ResolutionStatus.completed, ResolutionStatus.notAchieved}),
  archived('Archived', {ResolutionStatus.archived});

  const ResolutionListFilter(this.label, this.statuses);
  final String label;
  final Set<ResolutionStatus> statuses;
}

final class ResolutionListItemViewModel {
  const ResolutionListItemViewModel({
    required this.resolution,
    required this.timeProgress,
    required this.targetProgress,
    required this.isTopPriority,
  });

  final Resolution resolution;
  final TimeProgressResult timeProgress;
  final TargetProgressResult targetProgress;
  final bool isTopPriority;
}

final resolutionListFilterProvider =
    NotifierProvider<_ResolutionListFilterNotifier, ResolutionListFilter>(
      _ResolutionListFilterNotifier.new,
    );

final class _ResolutionListFilterNotifier
    extends Notifier<ResolutionListFilter> {
  @override
  ResolutionListFilter build() => ResolutionListFilter.active;

  void select(ResolutionListFilter filter) {
    state = filter;
  }
}

final filteredResolutionsProvider =
    StreamProvider<List<ResolutionListItemViewModel>>((ref) {
      final filter = ref.watch(resolutionListFilterProvider);
      final repo = ref.watch(resolutionRepositoryProvider);
      final clock = ref.watch(appClockProvider);
      final timeCalc = ref.watch(timeProgressCalculatorProvider);
      final targetCalc = ref.watch(targetProgressCalculatorProvider);
      final ranker = ref.watch(resolutionPriorityRankerProvider);

      return repo.watchByStatuses(filter.statuses).asyncMap((items) async {
        final today = clock.todayLocal();
        final ordered = filter == ResolutionListFilter.active
            ? ranker.rankActive(items, today: today)
            : items;

        final topId =
            filter == ResolutionListFilter.active && ordered.isNotEmpty
            ? ordered.first.id
            : null;

        final results = <ResolutionListItemViewModel>[];
        for (final r in ordered) {
          final pauses =
              (r.status == ResolutionStatus.active ||
                  r.status == ResolutionStatus.paused)
              ? await repo.getPauseHistory(r.id)
              : const <ResolutionPauseRecord>[];
          results.add(
            ResolutionListItemViewModel(
              resolution: r,
              timeProgress: timeCalc.calculate(
                resolution: r,
                pauseHistory: pauses,
                today: today,
              ),
              targetProgress: targetCalc.calculate(r),
              isTopPriority: r.id == topId,
            ),
          );
        }
        return results;
      });
    });

/// Primary Resolution Management list screen optimized for Android phones.
class ResolutionListScreen extends ConsumerWidget {
  const ResolutionListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFilter = ref.watch(resolutionListFilterProvider);
    final listAsync = ref.watch(filteredResolutionsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final glass = context.glass;

    return AmbientGlassScaffold(
      title: 'Resolutions',
      actions: [
        IconButton(
          tooltip: 'Design Showcase',
          constraints: const BoxConstraints(
            minWidth: AppSizes.minTouchTarget,
            minHeight: AppSizes.minTouchTarget,
          ),
          icon: const Icon(Icons.palette_outlined),
          onPressed: () => context.push(AppRoutes.designShowcase),
        ),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createResolution),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Resolution'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              _FilterChipBar(
                selected: selectedFilter,
                onSelected: (f) =>
                    ref.read(resolutionListFilterProvider.notifier).select(f),
              ),
              Expanded(
                child: listAsync.when(
                  data: (items) {
                    if (items.isEmpty) {
                      return _EmptyResolutionsState(
                        filter: selectedFilter,
                        onCreatePressed: () =>
                            context.push(AppRoutes.createResolution),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.xs,
                        AppSpacing.md,
                        96,
                      ),
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return ResolutionListCard(
                          resolution: item.resolution,
                          timeProgress: item.timeProgress,
                          targetProgress: item.targetProgress,
                          isTopPriority: item.isTopPriority,
                          onTap: () => context.push(
                            AppRoutes.resolutionDetail(item.resolution.id),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Text(
                        AppErrorMapper.toUserMessage(
                          error,
                          fallback: 'Unable to load resolutions.',
                        ),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: glass.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChipBar extends StatelessWidget {
  const _FilterChipBar({required this.selected, required this.onSelected});

  final ResolutionListFilter selected;
  final ValueChanged<ResolutionListFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          for (final filter in ResolutionListFilter.values) ...[
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.minTouchTarget,
                ),
                child: ChoiceChip(
                  label: Text(filter.label),
                  selected: filter == selected,
                  onSelected: (_) => onSelected(filter),
                  selectedColor: glass.activeTone.background,
                  side: BorderSide(
                    color: filter == selected
                        ? glass.activeTone.border
                        : glass.headerBorderColor,
                  ),
                  labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: filter == selected
                        ? glass.activeTone.foreground
                        : glass.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyResolutionsState extends StatelessWidget {
  const _EmptyResolutionsState({
    required this.filter,
    required this.onCreatePressed,
  });

  final ResolutionListFilter filter;
  final VoidCallback onCreatePressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final glass = context.glass;

    final isInitialEmpty = filter == ResolutionListFilter.active;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        96,
      ),
      child: LiquidGlassCard(
        useGradientBorder: isInitialEmpty,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.auto_awesome_outlined,
              size: 32,
              color: glass.accentBlue,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              isInitialEmpty
                  ? 'Start a meaningful resolution'
                  : 'No ${filter.label.toLowerCase()} resolutions',
              style: textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              isInitialEmpty
                  ? 'A resolution is a long-term promise to yourself with a '
                        'clear why, a realistic schedule, and honest progress '
                        'tracking—without guilt when circumstances change.'
                  : 'Resolutions in this state will appear here while keeping '
                        'your full activity history intact.',
              style: textTheme.bodyLarge?.copyWith(color: glass.textSecondary),
            ),
            if (isInitialEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text('Examples', style: textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '• Learn Flutter development in 90 days\n'
                '• Read 12 books this year\n'
                '• Build a 4-day/week exercise routine',
                style: textTheme.bodyMedium?.copyWith(color: glass.textMuted),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            GlassPillButton(
              label: 'Create Resolution',
              icon: Icons.add_rounded,
              onPressed: onCreatePressed,
            ),
          ],
        ),
      ),
    );
  }
}
