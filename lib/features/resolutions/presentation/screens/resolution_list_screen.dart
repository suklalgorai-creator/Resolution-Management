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
import '../../../habits/presentation/providers/habit_action_controller.dart';
import '../../../habits/presentation/providers/habits_list_provider.dart';
import '../../../habits/presentation/widgets/habit_form_sheet.dart';
import '../../../habits/presentation/widgets/habits_subsection.dart';
import '../../domain/entities/resolution.dart';
import '../../domain/entities/resolution_pause_record.dart';
import '../../domain/entities/resolution_progress.dart';
import '../providers/resolution_providers.dart';
import '../widgets/goals_segmented_bar.dart';
import '../widgets/resolutions_list_subsection.dart';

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

/// Watches total count of non-deleted resolutions for the segmented header.
final allResolutionsCountProvider = StreamProvider<int>((ref) {
  return ref
      .watch(resolutionRepositoryProvider)
      .watchByStatuses(const {
        ResolutionStatus.draft,
        ResolutionStatus.active,
        ResolutionStatus.paused,
        ResolutionStatus.completed,
        ResolutionStatus.notAchieved,
        ResolutionStatus.archived,
      })
      .map((items) => items.length);
});

/// Primary Goals (Resolutions + Habits) screen optimized for Android phones.
class ResolutionListScreen extends ConsumerStatefulWidget {
  const ResolutionListScreen({super.key});

  @override
  ConsumerState<ResolutionListScreen> createState() =>
      _ResolutionListScreenState();
}

class _ResolutionListScreenState extends ConsumerState<ResolutionListScreen> {
  GoalsSection _selectedSection = GoalsSection.resolutions;

  @override
  Widget build(BuildContext context) {
    final selectedFilter = ref.watch(resolutionListFilterProvider);
    final listAsync = ref.watch(filteredResolutionsProvider);
    final resCount = ref.watch(allResolutionsCountProvider).value ?? 0;
    final habitsCount = ref.watch(allHabitsCountProvider).value ?? 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AmbientGlassScaffold(
      title: 'Goals',
      actions: [
        TextButton.icon(
          style: TextButton.styleFrom(
            minimumSize: const Size(
              AppSizes.minTouchTarget,
              AppSizes.minTouchTarget,
            ),
          ),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('New Goal'),
          onPressed: _openNewGoalChooser,
        ),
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
        onPressed: _selectedSection == GoalsSection.resolutions
            ? () => context.push(AppRoutes.createResolution)
            : _openCreateHabit,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          _selectedSection == GoalsSection.resolutions
              ? 'New Resolution'
              : 'New Habit',
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              GoalsSegmentedBar(
                selected: _selectedSection,
                resolutionsCount: resCount,
                habitsCount: habitsCount,
                onChanged: (section) =>
                    setState(() => _selectedSection = section),
              ),
              Expanded(
                child: _selectedSection == GoalsSection.resolutions
                    ? Column(
                        children: [
                          _FilterChipBar(
                            selected: selectedFilter,
                            onSelected: (f) => ref
                                .read(resolutionListFilterProvider.notifier)
                                .select(f),
                          ),
                          Expanded(
                            child: ResolutionsListView(
                              listAsync: listAsync,
                              emptyState: _EmptyResolutionsState(
                                filter: selectedFilter,
                                onCreatePressed: () =>
                                    context.push(AppRoutes.createResolution),
                              ),
                              onRetry: () =>
                                  ref.invalidate(filteredResolutionsProvider),
                            ),
                          ),
                        ],
                      )
                    : HabitsSubsection(
                        onCreateHabitRequested: _openCreateHabit,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openNewGoalChooser() async {
    final choice = await showNewGoalChooserSheet(context);
    if (!mounted || choice == null) return;
    if (choice == GoalsSection.resolutions) {
      await context.push(AppRoutes.createResolution);
    } else {
      setState(() => _selectedSection = GoalsSection.habits);
      await _openCreateHabit();
    }
  }

  Future<void> _openCreateHabit() async {
    final input = await showHabitFormSheet(context);
    if (input == null || !mounted) return;
    try {
      await ref.read(habitActionControllerProvider).saveHabit(input: input);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppErrorMapper.toUserMessage(e))),
        );
      }
    }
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
