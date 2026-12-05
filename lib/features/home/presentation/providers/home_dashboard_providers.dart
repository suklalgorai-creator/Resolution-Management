import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/local_date.dart';
import '../../../daily_accountability/domain/entities/daily_task.dart';
import '../../../daily_accountability/domain/enums/daily_task_status.dart';
import '../../../daily_accountability/domain/value_objects/daily_task_source_key.dart';
import '../../../daily_accountability/presentation/providers/daily_accountability_providers.dart';
import '../../../habits/domain/entities/habit.dart';
import '../../../habits/presentation/providers/habit_providers.dart';
import '../../../resolutions/presentation/providers/resolution_providers.dart';

final activeHabitsProvider = StreamProvider.autoDispose<List<Habit>>((ref) {
  return ref.watch(habitRepositoryProvider).watchByStatuses({
    HabitStatus.active,
  });
});

final homeTodayTasksProvider = StreamProvider.autoDispose<List<DailyTask>>((
  ref,
) {
  final today = ref.watch(appClockProvider).todayLocal();
  return ref
      .watch(dailyAccountabilityRepositoryProvider)
      .watchTasksForDate(today)
      .map(
        (tasks) => tasks
            .where((t) => t.deletedAtUtcMillis == null)
            .toList(growable: false),
      );
});

final class HomeWeekDaySummary {
  const HomeWeekDaySummary({
    required this.label,
    required this.date,
    required this.doneCount,
    required this.totalCount,
    required this.isToday,
    required this.isFuture,
  });

  final String label;
  final LocalDate date;
  final int doneCount;
  final int totalCount;
  final bool isToday;
  final bool isFuture;

  double get completionRatio => totalCount == 0 ? 0.0 : doneCount / totalCount;
}

final class HomeDashboardData {
  const HomeDashboardData({
    required this.today,
    required this.timezoneLabel,
    required this.todayDoneCount,
    required this.todayPartialCount,
    required this.todayTotalCount,
    required this.activeResolutionsCount,
    required this.completedMilestones,
    required this.totalMilestones,
    required this.topPriorityGoalTitle,
    required this.activeHabitsCount,
    required this.dailyHabitsCount,
    required this.otherHabitsCount,
    required this.weekDays,
  });

  final LocalDate today;
  final String timezoneLabel;
  final int todayDoneCount;
  final int todayPartialCount;
  final int todayTotalCount;
  final int activeResolutionsCount;
  final int completedMilestones;
  final int totalMilestones;
  final String? topPriorityGoalTitle;
  final int activeHabitsCount;
  final int dailyHabitsCount;
  final int otherHabitsCount;
  final List<HomeWeekDaySummary> weekDays;

  int get todayRemainingCount =>
      (todayTotalCount - todayDoneCount).clamp(0, todayTotalCount);

  double get todayProgressFraction =>
      todayTotalCount == 0 ? 0.0 : todayDoneCount / todayTotalCount;

  bool get isEmpty =>
      todayTotalCount == 0 &&
      activeResolutionsCount == 0 &&
      activeHabitsCount == 0;
}

final homeDashboardProvider = FutureProvider.autoDispose<HomeDashboardData>((
  ref,
) async {
  final clock = ref.watch(appClockProvider);
  final today = clock.todayLocal();
  final timezoneLabel = _formatTimezoneLabel(clock.currentTimezoneName());

  final todayTasks = await ref.watch(homeTodayTasksProvider.future);
  final activeResolutions = await ref.watch(activeResolutionsProvider.future);
  final activeHabits = await ref.watch(activeHabitsProvider.future);

  var todayDone = 0;
  var todayPartial = 0;
  for (final task in todayTasks) {
    if (task.status == DailyTaskStatus.completed) {
      todayDone++;
    } else if (task.status == DailyTaskStatus.partiallyCompleted) {
      todayPartial++;
    }
  }

  final resolutionRepo = ref.watch(resolutionRepositoryProvider);
  final milestoneLists = await Future.wait(
    activeResolutions.map((r) => resolutionRepo.getMilestones(r.id)),
  );
  var completedMilestones = 0;
  var totalMilestones = 0;
  for (final list in milestoneLists) {
    totalMilestones += list.length;
    completedMilestones += list.where((m) => m.isCompleted).length;
  }

  final topPriority = ref
      .read(resolutionPriorityRankerProvider)
      .topPriorityForDashboard(activeResolutions, today: today);

  final dailyHabits = activeHabits
      .where((h) => h.recurrenceType == HabitRecurrenceType.daily)
      .length;
  final otherHabits = activeHabits.length - dailyHabits;

  final monday = today.addDays(-(today.weekday - 1));
  final sunday = monday.addDays(6);
  final weekTasks = await ref
      .read(dailyAccountabilityRepositoryProvider)
      .getTasksInRange(
        BoundedDateRange(fromDate: monday, toDateInclusive: sunday),
      );

  const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  final weekDays = List<HomeWeekDaySummary>.generate(7, (index) {
    final date = monday.addDays(index);
    final dayTasks = weekTasks.where(
      (t) => t.localDate == date && t.deletedAtUtcMillis == null,
    );
    var done = 0;
    var total = 0;
    for (final task in dayTasks) {
      total++;
      if (task.status == DailyTaskStatus.completed) {
        done++;
      }
    }
    return HomeWeekDaySummary(
      label: dayLabels[index],
      date: date,
      doneCount: done,
      totalCount: total,
      isToday: date == today,
      isFuture: date > today,
    );
  }, growable: false);

  return HomeDashboardData(
    today: today,
    timezoneLabel: timezoneLabel,
    todayDoneCount: todayDone,
    todayPartialCount: todayPartial,
    todayTotalCount: todayTasks.length,
    activeResolutionsCount: activeResolutions.length,
    completedMilestones: completedMilestones,
    totalMilestones: totalMilestones,
    topPriorityGoalTitle: topPriority?.title,
    activeHabitsCount: activeHabits.length,
    dailyHabitsCount: dailyHabits,
    otherHabitsCount: otherHabits,
    weekDays: weekDays,
  );
});

String _formatTimezoneLabel(String rawTimezone) {
  final trimmed = rawTimezone.trim();
  if (trimmed.isEmpty) return 'Resolution Assistant';
  final city = trimmed.split('/').last.replaceAll('_', ' ');
  return '$city · Assistant';
}
