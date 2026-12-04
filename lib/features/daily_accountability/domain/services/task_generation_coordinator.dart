import 'dart:async';

import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../../../habits/domain/entities/habit.dart';
import '../../../habits/domain/entities/habit_lifecycle_result.dart';
import '../../../habits/domain/repositories/habit_repository.dart';
import '../../../habits/domain/services/habit_task_generator.dart';
import '../../../resolutions/domain/entities/resolution.dart';
import '../../../resolutions/domain/entities/resolution_schedule.dart';
import '../../../resolutions/domain/repositories/resolution_repository.dart';
import '../entities/daily_task.dart';
import '../entities/task_generation_result.dart';
import '../enums/activity_source_type.dart';
import '../policies/generation_window_policy.dart';
import '../repositories/daily_accountability_repository.dart';
import '../value_objects/daily_task_source_key.dart';
import 'coordinator_source_loader.dart';
import 'coordinator_sync_planner.dart';
import 'flexible_weekly_progress_generator.dart';
import 'resolution_task_generator.dart';

/// Serialized, single-flight orchestrator for rolling daily task generation,
/// schedule/habit reconciliation, and flexible weekly progress computation.
final class TaskGenerationCoordinator {
  TaskGenerationCoordinator({
    required ResolutionRepository resolutionRepository,
    required HabitRepository habitRepository,
    required DailyAccountabilityRepository dailyRepository,
    required AppClock clock,
    required String Function() idGenerator,
    GenerationWindowPolicy windowPolicy = const GenerationWindowPolicy(),
    ResolutionTaskGenerator resolutionTaskGenerator =
        const ResolutionTaskGenerator(),
    HabitTaskGenerator habitTaskGenerator = const HabitTaskGenerator(),
    FlexibleWeeklyProgressGenerator? weeklyProgressGenerator,
    CoordinatorSourceLoader? sourceLoader,
  }) : _sourceLoader =
           sourceLoader ??
           CoordinatorSourceLoader(
             resolutionRepository: resolutionRepository,
             habitRepository: habitRepository,
           ),
       _planner = CoordinatorSyncPlanner(
         resolutionTaskGenerator: resolutionTaskGenerator,
         habitTaskGenerator: habitTaskGenerator,
         idGenerator: idGenerator,
       ),
       _dailyRepository = dailyRepository,
       _clock = clock,
       _windowPolicy = windowPolicy,
       _weeklyProgressGenerator =
           weeklyProgressGenerator ??
           FlexibleWeeklyProgressGenerator(dailyRepository);

  final CoordinatorSourceLoader _sourceLoader;
  final CoordinatorSyncPlanner _planner;
  final DailyAccountabilityRepository _dailyRepository;
  final AppClock _clock;
  final GenerationWindowPolicy _windowPolicy;
  final FlexibleWeeklyProgressGenerator _weeklyProgressGenerator;

  final Object _serializedZoneKey = Object();
  Future<void> _serialQueue = Future<void>.value();

  /// Whether the current zone holds this coordinator's serialized lock (`[B1-2]`).
  bool get isHoldingSerializedLock =>
      identical(Zone.current[_serializedZoneKey], this);

  void _assertHoldingSerializedLock(String caller) {
    if (!isHoldingSerializedLock) {
      throw StateError(
        '$caller requires an active TaskGenerationCoordinator.runSerialized lock.',
      );
    }
  }

  Future<T> _serialized<T>(Future<T> Function() action) {
    if (isHoldingSerializedLock) {
      throw StateError(
        'Re-entrant TaskGenerationCoordinator serialization detected.',
      );
    }
    final completer = Completer<T>();
    _serialQueue = _serialQueue.then((_) async {
      try {
        final result = await runZoned(
          action,
          zoneValues: {_serializedZoneKey: this},
        );
        completer.complete(result);
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  /// Acquires this coordinator's non-reentrant serialized queue once around a
  /// Habit lifecycle transaction (`_serialized -> _db.transaction -> unserialized sync`).
  Future<T> runSerialized<T>(Future<T> Function() action) =>
      _serialized(action);

  /// Internal un-serialized helper for `DriftHabitScheduleSyncAdapter` only.
  Future<int> cancelHabitFutureTasksUnserialized({
    required String habitId,
    required LocalDate fromDate,
    required int nowUtcMillis,
  }) {
    _assertHoldingSerializedLock('cancelHabitFutureTasksUnserialized');
    return _dailyRepository.cancelUnfinishedFutureTasks(
      sourceType: ActivitySourceType.habit,
      sourceId: habitId,
      fromDate: fromDate,
      nowUtcMillis: nowUtcMillis,
    );
  }

  /// Internal un-serialized helper for `DriftHabitScheduleSyncAdapter` only.
  Future<HabitTaskSyncCounts> syncHabitFromDateUnserialized({
    required Habit habit,
    required LocalDate fromDate,
    required int nowUtcMillis,
    int horizonDays = GenerationWindowPolicy.defaultHorizonDays,
  }) async {
    _assertHoldingSerializedLock('syncHabitFromDateUnserialized');
    final result = await _syncHabitInLockedZone(
      habit: habit,
      fromDate: fromDate,
      today: _clock.todayLocal(),
      timezone: _clock.currentTimezoneName(),
      nowUtcMillis: nowUtcMillis,
      horizonDays: horizonDays,
    );
    return HabitTaskSyncCounts(
      cancelledCount: result.cancelledObsoleteCount,
      generatedCount: result.insertedCount + result.updatedCount,
    );
  }

  /// Synchronizes all active Resolutions and Habits across the rolling horizon.
  Future<TaskGenerationResult> synchronizeWindow({
    int horizonDays = GenerationWindowPolicy.defaultHorizonDays,
  }) {
    return _serialized(() async {
      final today = _clock.todayLocal();
      final timezone = _clock.currentTimezoneName();
      final nowUtcMillis = _clock.nowUtc().millisecondsSinceEpoch;
      final window = _windowPolicy.computeWindow(
        today,
        horizonDays: horizonDays,
      );
      final weeklySources = await _sourceLoader.loadActiveResolutionSources();
      final habitInputs = await _sourceLoader.loadHabitSyncInputs();
      final batch = _planner.buildWindowPlans(
        weeklySources: weeklySources,
        habitInputs: habitInputs,
        window: window,
        today: today,
        timezone: timezone,
        nowUtcMillis: nowUtcMillis,
      );
      return _persistAndBuild(
        window: window,
        timezone: timezone,
        reconciliations: batch.reconciliations,
        fullCancelSources: batch.fullCancelSources,
        expectedTasks: batch.expectedTasks,
        nowUtcMillis: nowUtcMillis,
        weeklySources: weeklySources,
        today: today,
      );
    });
  }

  /// Synchronizes one active [Resolution] over `[fromDate, toDateInclusive]`.
  Future<TaskGenerationResult> syncResolution({
    required Resolution resolution,
    ResolutionSchedule? fallbackSchedule,
    required LocalDate fromDate,
    required LocalDate toDateInclusive,
  }) {
    return _serialized(() async {
      final today = _clock.todayLocal();
      final timezone = _clock.currentTimezoneName();
      final nowUtcMillis = _clock.nowUtc().millisecondsSinceEpoch;
      final window = GenerationWindow(
        fromDate: fromDate,
        toDateInclusive: toDateInclusive,
      );
      final inputs = await _sourceLoader.loadResolutionInputs(
        resolution: resolution,
        fallbackSchedule: fallbackSchedule,
      );
      final reconciliations = <SourceReconciliationScope>[];
      final expectedTasks = <DailyTask>[];
      _planner.addResolutionPlan(
        resolution: resolution,
        schedules: inputs.schedules,
        pauseHistory: inputs.pauseHistory,
        window: window,
        today: today,
        timezone: timezone,
        nowUtcMillis: nowUtcMillis,
        reconciliations: reconciliations,
        expectedTasks: expectedTasks,
      );
      return _persistAndBuild(
        window: window,
        timezone: timezone,
        reconciliations: reconciliations,
        fullCancelSources: const [],
        expectedTasks: expectedTasks,
        nowUtcMillis: nowUtcMillis,
        weeklySources: [
          (
            resolution: resolution,
            schedules: inputs.schedules,
            pauseHistory: inputs.pauseHistory,
          ),
        ],
        today: today,
      );
    });
  }

  /// Synchronizes one [Habit] over `[today, today + horizonDays - 1]`.
  Future<TaskGenerationResult> syncHabit({
    required Habit habit,
    int horizonDays = GenerationWindowPolicy.defaultHorizonDays,
  }) {
    return _serialized(() {
      final today = _clock.todayLocal();
      return _syncHabitInLockedZone(
        habit: habit,
        fromDate: today,
        today: today,
        timezone: _clock.currentTimezoneName(),
        nowUtcMillis: _clock.nowUtc().millisecondsSinceEpoch,
        horizonDays: horizonDays,
      );
    });
  }

  Future<TaskGenerationResult> _syncHabitInLockedZone({
    required Habit habit,
    required LocalDate fromDate,
    required LocalDate today,
    required String timezone,
    required int nowUtcMillis,
    required int horizonDays,
  }) async {
    _assertHoldingSerializedLock('_syncHabitInLockedZone');
    final window = _windowPolicy.computeWindow(
      fromDate,
      horizonDays: horizonDays,
    );
    final pauses = await _sourceLoader.loadHabitPauses(habit.id);

    if (habit.status != HabitStatus.active) {
      final cancelled = await _dailyRepository.cancelUnfinishedFutureTasks(
        sourceType: ActivitySourceType.habit,
        sourceId: habit.id,
        fromDate: window.fromDate,
        nowUtcMillis: nowUtcMillis,
      );
      return _buildResult(
        window: window,
        timezone: timezone,
        expectedCount: 0,
        syncResult: const DailyTaskBatchSyncResult(
          insertedCount: 0,
          updatedCount: 0,
          preservedCount: 0,
          tasks: [],
        ),
        cancelledCount: cancelled,
        weeklyItems: const [],
      );
    }

    final reconciliations = <SourceReconciliationScope>[];
    final expectedTasks = <DailyTask>[];
    _planner.addHabitPlan(
      habit: habit,
      pauses: pauses,
      window: window,
      today: today,
      timezone: timezone,
      nowUtcMillis: nowUtcMillis,
      reconciliations: reconciliations,
      expectedTasks: expectedTasks,
    );
    return _persistAndBuild(
      window: window,
      timezone: timezone,
      reconciliations: reconciliations,
      fullCancelSources: const [],
      expectedTasks: expectedTasks,
      nowUtcMillis: nowUtcMillis,
      weeklySources: null,
      today: today,
    );
  }

  Future<int> cancelResolutionFutureTasks({
    required String resolutionId,
    required LocalDate fromDate,
  }) {
    return _serialized(() {
      return _dailyRepository.cancelUnfinishedFutureTasks(
        sourceType: ActivitySourceType.resolution,
        sourceId: resolutionId,
        fromDate: fromDate,
        nowUtcMillis: _clock.nowUtc().millisecondsSinceEpoch,
      );
    });
  }

  Future<List<FlexibleWeeklyProgress>> getFlexibleWeeklyProgressForDate(
    LocalDate date,
  ) async {
    final weekStart = GenerationWindowPolicy.weekStartMonday(date);
    final sources = await _sourceLoader.loadActiveResolutionSources();
    return _weeklyProgressGenerator.buildForResolutions(
      sources: sources,
      window: BoundedDateRange(
        fromDate: weekStart,
        toDateInclusive: weekStart.addDays(6),
      ),
      today: _clock.todayLocal(),
    );
  }

  Future<TaskGenerationResult> _persistAndBuild({
    required GenerationWindow window,
    required String timezone,
    required List<SourceReconciliationScope> reconciliations,
    required List<SourceFullCancellationScope> fullCancelSources,
    required List<DailyTask> expectedTasks,
    required int nowUtcMillis,
    required List<ResolutionSourceData>? weeklySources,
    required LocalDate today,
  }) async {
    final atomicResult = await _dailyRepository.reconcileAndPersistTasks(
      reconciliations: reconciliations,
      fullCancelSources: fullCancelSources,
      tasksToEnsure: expectedTasks,
      nowUtcMillis: nowUtcMillis,
    );
    final weeklyItems = weeklySources == null
        ? const <FlexibleWeeklyProgress>[]
        : await _weeklyProgressGenerator.buildForResolutions(
            sources: weeklySources,
            window: window.toBoundedDateRange(),
            today: today,
          );
    return _buildResult(
      window: window,
      timezone: timezone,
      expectedCount: expectedTasks.length,
      syncResult: atomicResult.syncResult,
      cancelledCount: atomicResult.cancelledObsoleteCount,
      weeklyItems: weeklyItems,
    );
  }

  TaskGenerationResult _buildResult({
    required GenerationWindow window,
    required String timezone,
    required int expectedCount,
    required DailyTaskBatchSyncResult syncResult,
    required int cancelledCount,
    required List<FlexibleWeeklyProgress> weeklyItems,
  }) {
    final clock = _clock;
    return TaskGenerationResult(
      window: window,
      resolvedTimezone: timezone,
      isFallbackTimezone:
          clock is SystemAppClock && clock.isUsingFallbackTimezone,
      expectedDailyTaskCount: expectedCount,
      insertedCount: syncResult.insertedCount,
      updatedCount: syncResult.updatedCount,
      unchangedCount: syncResult.preservedCount,
      cancelledObsoleteCount: cancelledCount,
      flexibleWeeklyItems: weeklyItems,
    );
  }
}
