import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/value_objects/daily_task_source_key.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/progress/domain/calculators/progress_analytics_calculator.dart';
import 'package:resolution_assistant/features/progress/domain/entities/progress_summary.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_milestone.dart';

DailyTask _task({
  required String id,
  required LocalDate date,
  required DailyTaskStatus status,
  ActivitySourceType sourceType = ActivitySourceType.habit,
  String sourceId = 'h1',
  String title = 'Habit Task',
  int? deletedAt,
}) {
  return DailyTask(
    id: id,
    sourceType: sourceType,
    sourceId: sourceId,
    localDate: date,
    titleSnapshot: title,
    status: status,
    timezone: 'Asia/Kolkata',
    createdAtUtcMillis: 1000,
    updatedAtUtcMillis: 2000,
    deletedAtUtcMillis: deletedAt,
  );
}

void main() {
  const calculator = ProgressAnalyticsCalculator();
  // Thursday, Dec 10, 2026 (ISO week: Mon Dec 7 .. Sun Dec 13).
  const today = LocalDate(2026, 12, 10);

  test('empty period yields null percentages and hasAnyData == false', () {
    final summary = calculator.calculate(
      today: today,
      period: ProgressPeriod.weekly,
      tasks: const [],
      activeResolutions: const [],
      milestonesByResolution: const {},
      activeHabits: const [],
      flexibleWeeklyItems: const [],
    );

    expect(summary.hasAnyData, isFalse);
    expect(summary.periodStats.percent, isNull);
    expect(summary.deltaPercent, isNull);
    expect(summary.heatmapDays.length, 30);
    expect(summary.recentActivities, isEmpty);
  });

  test('daily vs weekly vs monthly respects BR-08 (excludes unresolved today, '
      'never counts partial/skipped as completed, handles soft-deleted)', () {
    final tasks = [
      // Today (Dec 10): 1 completed, 1 partial, 1 skipped, 1 notStarted.
      _task(id: 't1', date: today, status: DailyTaskStatus.completed),
      _task(id: 't2', date: today, status: DailyTaskStatus.partiallyCompleted),
      _task(
        id: 't3',
        date: today,
        status: DailyTaskStatus.intentionallySkipped,
      ),
      _task(id: 't4', date: today, status: DailyTaskStatus.notStarted),
      // Soft-deleted task must be ignored.
      _task(
        id: 't-del',
        date: today,
        status: DailyTaskStatus.completed,
        deletedAt: 9999,
      ),
      // Earlier this week (Dec 8): 1 completed, 1 past notStarted -> missed.
      _task(
        id: 't5',
        date: const LocalDate(2026, 12, 8),
        status: DailyTaskStatus.completed,
      ),
      _task(
        id: 't6',
        date: const LocalDate(2026, 12, 8),
        status: DailyTaskStatus.notStarted,
      ),
      // Previous week (Dec 3): 1 missed, 1 completed -> 50%.
      _task(
        id: 't7',
        date: const LocalDate(2026, 12, 3),
        status: DailyTaskStatus.completed,
      ),
      _task(
        id: 't8',
        date: const LocalDate(2026, 12, 3),
        status: DailyTaskStatus.missed,
      ),
      // Previous month (Nov 20): 1 completed.
      _task(
        id: 't9',
        date: const LocalDate(2026, 11, 20),
        status: DailyTaskStatus.completed,
      ),
    ];

    final weekly = calculator.calculate(
      today: today,
      period: ProgressPeriod.weekly,
      tasks: tasks,
      activeResolutions: const [],
      milestonesByResolution: const {},
      activeHabits: const [],
      flexibleWeeklyItems: const [],
    );

    // Daily: 1 completed out of 4 scheduled today = 25%, missed = 0.
    expect(weekly.dailyStats.eligibleCount, 4);
    expect(weekly.dailyStats.completedCount, 1);
    expect(weekly.dailyStats.partialCount, 1);
    expect(weekly.dailyStats.skippedCount, 1);
    expect(weekly.dailyStats.remainingCount, 1);
    expect(weekly.dailyStats.missedCount, 0);
    expect(weekly.dailyStats.percent, closeTo(25.0, 0.01));

    // Weekly (Dec 7..13): today's notStarted (t4) excluded!
    // Eligible = 3 today resolved + 2 past (Dec 8) = 5; completed = 2 -> 40%.
    expect(weekly.weeklyStats.eligibleCount, 5);
    expect(weekly.weeklyStats.completedCount, 2);
    expect(weekly.weeklyStats.missedCount, 1);
    expect(weekly.weeklyStats.remainingCount, 1);
    expect(weekly.weeklyStats.percent, closeTo(40.0, 0.01));
    // Previous week = 50% -> delta = -10%.
    expect(weekly.previousPeriodPercent, closeTo(50.0, 0.01));
    expect(weekly.deltaPercent, closeTo(-10.0, 0.01));

    // Monthly (Dec 1..31): Dec 8 (2) + Dec 10 resolved (3) + Dec 3 (2) = 7; completed = 3.
    expect(weekly.monthlyStats.eligibleCount, 7);
    expect(weekly.monthlyStats.completedCount, 3);
    expect(weekly.monthlyStats.percent, closeTo(3 / 7 * 100, 0.01));
  });

  test('separates goal milestone & task progress from habit progress and '
      'aggregates flexible weekly targets cleanly', () {
    const res = Resolution(
      id: 'r1',
      title: 'Read 12 Books',
      status: ResolutionStatus.active,
      priority: ResolutionPriority.high,
      startDate: LocalDate(2026, 12, 1),
      timezone: 'Asia/Kolkata',
      createdAtUtcMillis: 1000,
      updatedAtUtcMillis: 1000,
    );
    const habit = Habit(
      id: 'h1',
      title: 'Morning Walk',
      category: HabitCategory.healthFitness,
      status: HabitStatus.active,
      startDate: LocalDate(2026, 12, 1),
      recurrenceType: HabitRecurrenceType.daily,
      selectedDaysMask: 127,
      timezone: 'Asia/Kolkata',
      createdAtUtcMillis: 1000,
      updatedAtUtcMillis: 1000,
    );

    final summary = calculator.calculate(
      today: today,
      period: ProgressPeriod.weekly,
      tasks: [
        _task(
          id: 'ht1',
          date: const LocalDate(2026, 12, 9),
          status: DailyTaskStatus.completed,
          sourceType: ActivitySourceType.habit,
          sourceId: 'h1',
          title: 'Morning Walk',
        ),
        _task(
          id: 'ht2',
          date: const LocalDate(2026, 12, 8),
          status: DailyTaskStatus.missed,
          sourceType: ActivitySourceType.habit,
          sourceId: 'h1',
          title: 'Morning Walk',
        ),
      ],
      activeResolutions: [res],
      milestonesByResolution: {
        'r1': const [
          ResolutionMilestone(
            id: 'm1',
            resolutionId: 'r1',
            title: 'Q1',
            sequence: 0,
            isCompleted: true,
            createdAtUtcMillis: 1000,
          ),
          ResolutionMilestone(
            id: 'm2',
            resolutionId: 'r1',
            title: 'Q2',
            sequence: 1,
            isCompleted: false,
            createdAtUtcMillis: 1000,
          ),
        ],
      },
      activeHabits: [habit],
      flexibleWeeklyItems: const [
        FlexibleWeeklyProgress(
          resolutionId: 'r1',
          title: 'Read 12 Books',
          weekStartMonday: LocalDate(2026, 12, 7),
          targetCount: 3,
          completedCount: 2,
        ),
      ],
    );

    expect(summary.completedMilestones, 1);
    expect(summary.totalMilestones, 2);
    expect(summary.resolutionMilestonePercent, closeTo(50.0, 0.01));
    expect(summary.habitCompletedCount, 1);
    expect(summary.habitEligibleCount, 2);
    expect(summary.habitConsistencyPercent, closeTo(50.0, 0.01));
    expect(summary.flexibleWeeklyTargetTotal, 3);
    expect(summary.flexibleWeeklyCompletedTotal, 2);
    expect(summary.flexibleWeeklyPercent, closeTo(2 / 3 * 100, 0.01));
    expect(summary.goalItems.single.title, 'Read 12 Books');
    expect(summary.habitItems.single.title, 'Morning Walk');
    expect(summary.recentActivities.length, 2);
  });
}
