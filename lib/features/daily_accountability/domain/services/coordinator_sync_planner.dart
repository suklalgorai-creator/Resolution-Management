import '../../../../core/utils/local_date.dart';
import '../../../habits/domain/entities/habit.dart';
import '../../../habits/domain/entities/habit_pause_record.dart';
import '../../../habits/domain/services/habit_task_generator.dart';
import '../../../resolutions/domain/entities/resolution.dart';
import '../../../resolutions/domain/entities/resolution_pause_record.dart';
import '../../../resolutions/domain/entities/resolution_schedule.dart';
import '../entities/daily_task.dart';
import '../entities/task_generation_result.dart';
import '../enums/activity_source_type.dart';
import '../repositories/daily_accountability_repository.dart';
import 'coordinator_source_loader.dart';
import 'resolution_task_generator.dart';

typedef PlannedReconciliationBatch = ({
  List<SourceReconciliationScope> reconciliations,
  List<SourceFullCancellationScope> fullCancelSources,
  List<DailyTask> expectedTasks,
});

/// Assembles deterministic Resolution and Habit [DailyTask] generation plans
/// and reconciliation scopes for [TaskGenerationCoordinator].
final class CoordinatorSyncPlanner {
  const CoordinatorSyncPlanner({
    required ResolutionTaskGenerator resolutionTaskGenerator,
    required HabitTaskGenerator habitTaskGenerator,
    required String Function() idGenerator,
  }) : _resolutionTaskGenerator = resolutionTaskGenerator,
       _habitTaskGenerator = habitTaskGenerator,
       _idGenerator = idGenerator;

  final ResolutionTaskGenerator _resolutionTaskGenerator;
  final HabitTaskGenerator _habitTaskGenerator;
  final String Function() _idGenerator;

  PlannedReconciliationBatch buildWindowPlans({
    required List<ResolutionSourceData> weeklySources,
    required HabitSyncInputs habitInputs,
    required GenerationWindow window,
    required LocalDate today,
    required String timezone,
    required int nowUtcMillis,
  }) {
    final expectedTasks = <DailyTask>[];
    final reconciliations = <SourceReconciliationScope>[];
    final fullCancelSources = [
      for (final inactive in habitInputs.inactiveHabits)
        SourceFullCancellationScope(
          sourceType: ActivitySourceType.habit,
          sourceId: inactive.id,
          fromDate: window.fromDate,
        ),
    ];

    for (final s in weeklySources) {
      addResolutionPlan(
        resolution: s.resolution,
        schedules: s.schedules,
        pauseHistory: s.pauseHistory,
        window: window,
        today: today,
        timezone: timezone,
        nowUtcMillis: nowUtcMillis,
        reconciliations: reconciliations,
        expectedTasks: expectedTasks,
      );
    }
    for (final habit in habitInputs.activeHabits) {
      addHabitPlan(
        habit: habit,
        pauses: habitInputs.pausesByHabit[habit.id] ?? const [],
        window: window,
        today: today,
        timezone: timezone,
        nowUtcMillis: nowUtcMillis,
        reconciliations: reconciliations,
        expectedTasks: expectedTasks,
      );
    }

    return (
      reconciliations: reconciliations,
      fullCancelSources: fullCancelSources,
      expectedTasks: expectedTasks,
    );
  }

  void addResolutionPlan({
    required Resolution resolution,
    required List<ResolutionSchedule> schedules,
    required List<ResolutionPauseRecord> pauseHistory,
    required GenerationWindow window,
    required LocalDate today,
    required String timezone,
    required int nowUtcMillis,
    required List<SourceReconciliationScope> reconciliations,
    required List<DailyTask> expectedTasks,
  }) {
    final plan = _resolutionTaskGenerator.generate(
      resolution: resolution,
      schedules: schedules,
      pauseHistory: pauseHistory,
      fromDate: window.fromDate,
      toDateInclusive: window.toDateInclusive,
      today: today,
      timezone: timezone,
      nowUtcMillis: nowUtcMillis,
      idGenerator: _idGenerator,
    );
    reconciliations.add(
      SourceReconciliationScope(
        sourceType: ActivitySourceType.resolution,
        sourceId: resolution.id,
        fromDate: window.fromDate,
        toDateInclusive: window.toDateInclusive,
        validSlots: plan.validSlots,
      ),
    );
    expectedTasks.addAll(plan.tasks);
  }

  void addHabitPlan({
    required Habit habit,
    required List<HabitPauseRecord> pauses,
    required GenerationWindow window,
    required LocalDate today,
    required String timezone,
    required int nowUtcMillis,
    required List<SourceReconciliationScope> reconciliations,
    required List<DailyTask> expectedTasks,
  }) {
    final plan = _habitTaskGenerator.generate(
      habit: habit,
      pauseHistory: pauses,
      fromDate: window.fromDate,
      toDateInclusive: window.toDateInclusive,
      today: today,
      timezone: timezone,
      nowUtcMillis: nowUtcMillis,
      idGenerator: _idGenerator,
    );
    reconciliations.add(
      SourceReconciliationScope(
        sourceType: ActivitySourceType.habit,
        sourceId: habit.id,
        fromDate: window.fromDate,
        toDateInclusive: window.toDateInclusive,
        validSlots: plan.validSlots,
      ),
    );
    expectedTasks.addAll(plan.tasks);
  }
}
