import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/habit.dart';
import 'habit_providers.dart';

enum HabitsListFilter {
  active,
  paused,
  archived,
  all;

  String get label => switch (this) {
    HabitsListFilter.active => 'Active',
    HabitsListFilter.paused => 'Paused',
    HabitsListFilter.archived => 'Archived',
    HabitsListFilter.all => 'All',
  };

  Set<HabitStatus> get statuses => switch (this) {
    HabitsListFilter.active => const {HabitStatus.active},
    HabitsListFilter.paused => const {HabitStatus.paused},
    HabitsListFilter.archived => const {HabitStatus.archived},
    HabitsListFilter.all => const {
      HabitStatus.active,
      HabitStatus.paused,
      HabitStatus.archived,
    },
  };
}

final class HabitsListFilterNotifier extends Notifier<HabitsListFilter> {
  @override
  HabitsListFilter build() => HabitsListFilter.all;

  void setFilter(HabitsListFilter filter) => state = filter;
}

final habitsListFilterProvider =
    NotifierProvider<HabitsListFilterNotifier, HabitsListFilter>(
      HabitsListFilterNotifier.new,
    );

/// Watches habits matching [habitsListFilterProvider].
final filteredHabitsProvider = StreamProvider<List<Habit>>((ref) {
  final filter = ref.watch(habitsListFilterProvider);
  final repo = ref.watch(habitRepositoryProvider);
  return repo.watchByStatuses(filter.statuses);
});

/// Watches all non-deleted habits so Goals segmented header count is live.
final allHabitsCountProvider = StreamProvider<int>((ref) {
  final repo = ref.watch(habitRepositoryProvider);
  return repo
      .watchByStatuses(const {
        HabitStatus.active,
        HabitStatus.paused,
        HabitStatus.archived,
      })
      .map((items) => items.length);
});
