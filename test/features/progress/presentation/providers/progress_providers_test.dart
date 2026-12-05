import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/app/sync/accountability_execution_providers.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/presentation/providers/daily_accountability_providers.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/presentation/providers/habit_providers.dart';
import 'package:resolution_assistant/features/progress/domain/entities/progress_summary.dart';
import 'package:resolution_assistant/features/progress/presentation/providers/progress_providers.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/create_or_save_draft.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

final class _FixedClock implements AppClock {
  const _FixedClock(this.today);
  final LocalDate today;

  @override
  DateTime nowUtc() => DateTime.utc(today.year, today.month, today.day, 9);

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

void main() {
  test('progressAnalyticsProvider loads empty then reflects Drift tasks and '
      'historical corrections accurately', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    const today = LocalDate(2026, 12, 10);
    const clock = _FixedClock(today);

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        appClockProvider.overrideWithValue(clock),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final initial = await container.read(progressAnalyticsProvider.future);
    expect(initial.hasAnyData, isFalse);

    // Seed active resolution with milestones and active habit.
    await container.read(createOrSaveDraftProvider)(
      const CreateResolutionCommand(
        id: 'res-p1',
        title: 'Read 12 Books',
        category: ResolutionCategory.education,
        priority: ResolutionPriority.high,
        startDate: LocalDate(2026, 12, 1),
        milestones: [MilestoneInput(title: 'First 3 books')],
        activateImmediately: true,
      ),
    );
    await container
        .read(habitRepositoryProvider)
        .saveHabit(
          const Habit(
            id: 'hab-p1',
            title: 'Morning Walk',
            category: HabitCategory.healthFitness,
            status: HabitStatus.active,
            startDate: LocalDate(2026, 12, 1),
            recurrenceType: HabitRecurrenceType.daily,
            selectedDaysMask: 127,
            timezone: 'Asia/Kolkata',
            createdAtUtcMillis: 1000,
            updatedAtUtcMillis: 1000,
          ),
        );

    final dailyRepo = container.read(dailyAccountabilityRepositoryProvider);
    await dailyRepo.ensureTasksIdempotently([
      const DailyTask(
        id: 'task-today',
        sourceType: ActivitySourceType.habit,
        sourceId: 'hab-p1',
        localDate: today,
        titleSnapshot: 'Morning Walk',
        status: DailyTaskStatus.notStarted,
        timezone: 'Asia/Kolkata',
        createdAtUtcMillis: 1000,
        updatedAtUtcMillis: 1000,
      ),
      DailyTask(
        id: 'task-past',
        sourceType: ActivitySourceType.habit,
        sourceId: 'hab-p1',
        localDate: today.addDays(-2),
        titleSnapshot: 'Morning Walk',
        status: DailyTaskStatus.missed,
        timezone: 'Asia/Kolkata',
        createdAtUtcMillis: 1000,
        updatedAtUtcMillis: 1000,
      ),
    ]);

    // Complete today's task and historically correct past missed -> completed.
    await container.read(completeDailyTaskProvider)(taskId: 'task-today');
    await container.read(correctHistoricalActivityProvider)(
      taskId: 'task-past',
      correctedStatus: DailyTaskStatus.completed,
    );

    container.invalidate(progressAnalyticsProvider);
    final updated = await container.read(progressAnalyticsProvider.future);

    expect(updated.hasAnyData, isTrue);
    expect(updated.weeklyStats.completedCount, 2);
    expect(updated.weeklyStats.missedCount, 0);
    expect(updated.weeklyStats.percent, closeTo(100.0, 0.01));
    expect(updated.totalMilestones, 1);
    expect(updated.habitItems.single.title, 'Morning Walk');
    expect(updated.recentActivities.length, 2);

    // Verify period switching updates provider state.
    container
        .read(progressPeriodProvider.notifier)
        .select(ProgressPeriod.daily);
    final daily = await container.read(progressAnalyticsProvider.future);
    expect(daily.period, ProgressPeriod.daily);
    expect(daily.periodStats.completedCount, 1);
  });
}
