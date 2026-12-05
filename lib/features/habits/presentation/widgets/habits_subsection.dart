import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/utils/app_error_mapper.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../../resolutions/presentation/widgets/resolution_detail_dialogs.dart';
import '../../domain/entities/habit.dart';
import '../providers/habit_action_controller.dart';
import '../providers/habits_list_provider.dart';
import 'habit_card.dart';
import 'habit_form_sheet.dart';

/// Habits management subsection embedded inside the primary Goals screen.
class HabitsSubsection extends ConsumerStatefulWidget {
  const HabitsSubsection({super.key, this.onCreateHabitRequested});

  final VoidCallback? onCreateHabitRequested;

  @override
  ConsumerState<HabitsSubsection> createState() => _HabitsSubsectionState();
}

class _HabitsSubsectionState extends ConsumerState<HabitsSubsection> {
  final Set<String> _busyHabitIds = <String>{};

  @override
  Widget build(BuildContext context) {
    final selectedFilter = ref.watch(habitsListFilterProvider);
    final habitsAsync = ref.watch(filteredHabitsProvider);
    final glass = context.glass;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              for (final filter in HabitsListFilter.values) ...[
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSizes.minTouchTarget,
                    ),
                    child: ChoiceChip(
                      label: Text(filter.label),
                      selected: filter == selectedFilter,
                      onSelected: (_) => ref
                          .read(habitsListFilterProvider.notifier)
                          .setFilter(filter),
                      selectedColor: glass.activeTone.background,
                      side: BorderSide(
                        color: filter == selectedFilter
                            ? glass.activeTone.border
                            : glass.headerBorderColor,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: habitsAsync.when(
            data: (habits) {
              if (habits.isEmpty) {
                return _EmptyHabitsState(
                  filter: selectedFilter,
                  onCreateHabit: _openCreateHabit,
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  104,
                ),
                itemCount: habits.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final habit = habits[index];
                  final isBusy = _busyHabitIds.contains(habit.id);
                  return HabitCard(
                    habit: habit,
                    isBusy: isBusy,
                    onEdit: () => _openEditHabit(habit),
                    onPause: () => _runHabitAction(
                      habit.id,
                      () => ref
                          .read(habitActionControllerProvider)
                          .pauseHabit(habit.id),
                    ),
                    onResume: () => _runHabitAction(
                      habit.id,
                      () => ref
                          .read(habitActionControllerProvider)
                          .resumeHabit(habit.id),
                    ),
                    onArchive: () => _confirmAndArchive(habit),
                    onUnarchive: () => _runHabitAction(
                      habit.id,
                      () => ref
                          .read(habitActionControllerProvider)
                          .unarchiveHabit(habit.id),
                    ),
                  );
                },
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
                        fallback: 'Unable to load habits.',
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
                      onPressed: () => ref.invalidate(filteredHabitsProvider),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openCreateHabit() async {
    final input = await showHabitFormSheet(context);
    if (input == null || !mounted) return;
    await _runGlobalAction(
      () => ref.read(habitActionControllerProvider).saveHabit(input: input),
    );
  }

  Future<void> _openEditHabit(Habit habit) async {
    final input = await showHabitFormSheet(context, existing: habit);
    if (input == null || !mounted) return;
    await _runHabitAction(
      habit.id,
      () => ref
          .read(habitActionControllerProvider)
          .saveHabit(existing: habit, input: input),
    );
  }

  Future<void> _confirmAndArchive(Habit habit) async {
    final confirmed = await showActionConfirmationDialog(
      context,
      title: 'Archive Habit?',
      message:
          'Archiving stops future daily habit tasks while preserving your '
          'past completion history.',
      confirmLabel: 'Archive',
    );
    if (!confirmed || !mounted) return;
    await _runHabitAction(
      habit.id,
      () => ref.read(habitActionControllerProvider).archiveHabit(habit.id),
    );
  }

  Future<void> _runHabitAction(
    String habitId,
    Future<Object?> Function() action,
  ) async {
    if (_busyHabitIds.contains(habitId)) return;
    setState(() => _busyHabitIds.add(habitId));
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppErrorMapper.toUserMessage(e))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busyHabitIds.remove(habitId));
      }
    }
  }

  Future<void> _runGlobalAction(Future<Object?> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppErrorMapper.toUserMessage(e))),
        );
      }
    }
  }
}

class _EmptyHabitsState extends StatelessWidget {
  const _EmptyHabitsState({required this.filter, required this.onCreateHabit});

  final HabitsListFilter filter;
  final VoidCallback onCreateHabit;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;
    final showCreate =
        filter == HabitsListFilter.all || filter == HabitsListFilter.active;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: LiquidGlassCard(
            useGradientBorder: true,
            accent: GlassAccent.blue,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.repeat_rounded, size: 40, color: glass.accentBlue),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  showCreate
                      ? 'Build a supportive recurring habit'
                      : 'No ${filter.label.toLowerCase()} habits',
                  style: textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  showCreate
                      ? 'Daily or custom recurring habits feed cleanly into '
                            'your Today accountability list.'
                      : 'Switch filters to view active or paused habits.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: glass.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (showCreate) ...[
                  const SizedBox(height: AppSpacing.md),
                  GlassPillButton(
                    label: 'Create Habit',
                    icon: Icons.add_rounded,
                    onPressed: onCreateHabit,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
