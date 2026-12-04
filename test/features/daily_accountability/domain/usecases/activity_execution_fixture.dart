import 'package:drift/native.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/core/utils/timezone_service.dart';
import 'package:resolution_assistant/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart';
import 'package:resolution_assistant/features/daily_accountability/data/repositories/drift_daily_accountability_repository.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/activity_log.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/ports/target_attribution_port.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/usecases/complete_daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/usecases/correct_historical_activity.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/usecases/get_task_activity_history.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/usecases/log_partial_daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/usecases/reverse_daily_task_activity.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/usecases/rollover_missed_tasks.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/usecases/skip_daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/usecases/task_transition_executor.dart';
import 'package:resolution_assistant/features/resolutions/data/adapters/drift_target_attribution_adapter.dart';
import 'package:resolution_assistant/features/resolutions/data/datasources/resolution_local_datasource.dart';
import 'package:resolution_assistant/features/resolutions/data/repositories/drift_resolution_repository.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_schedule.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/record_target_progress.dart';

final class MutableTestClock implements AppClock {
  MutableTestClock({required this.utcNow, required this.localToday});

  DateTime utcNow;
  LocalDate localToday;
  String timezone = 'Asia/Kolkata';

  @override
  String currentTimezoneName() => timezone;

  @override
  DateTime nowUtc() => utcNow;

  @override
  LocalDate todayLocal() => localToday;
}

final class SwitchingTestTimezoneService implements AppTimezoneService {
  String zone = 'Asia/Kolkata';

  @override
  Future<String> getLocalIanaTimezone() async => zone;

  @override
  Future<TimezoneResolutionResult> resolveLocalIanaTimezone() async =>
      TimezoneResolutionResult(ianaTimezone: zone, isFallback: false);
}

final class FaultInjectingTargetPort implements ActivityTargetAttributionPort {
  FaultInjectingTargetPort(this.delegate);

  final ActivityTargetAttributionPort delegate;
  bool shouldFail = false;
  int asyncDelayMs = 0;

  @override
  Future<double?> syncTaskActivityProgress({
    required DailyTask task,
    required ActivityLog newLog,
    required List<String> priorTaskActivityLogIds,
  }) async {
    if (asyncDelayMs > 0) {
      await Future<void>.delayed(Duration(milliseconds: asyncDelayMs));
    }
    if (shouldFail) {
      throw StateError('Simulated target progress persistence failure');
    }
    return delegate.syncTaskActivityProgress(
      task: task,
      newLog: newLog,
      priorTaskActivityLogIds: priorTaskActivityLogIds,
    );
  }
}

final class ActivityExecutionTestHarness {
  ActivityExecutionTestHarness._({
    required this.db,
    required this.dailyRepo,
    required this.resolutionRepo,
    required this.clock,
    required this.targetPort,
    required this.executor,
    required this.completeTask,
    required this.logPartial,
    required this.skipTask,
    required this.reverseTask,
    required this.correctHistory,
    required this.rolloverMissed,
    required this.getHistory,
  });

  static Future<ActivityExecutionTestHarness> create({
    LocalDate? today,
    DateTime? utcNow,
  }) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final dailyRepo = DriftDailyAccountabilityRepository(
      DailyAccountabilityLocalDataSource(db),
    );
    final resolutionRepo = DriftResolutionRepository(
      ResolutionLocalDataSource(db),
    );
    final clock = MutableTestClock(
      utcNow: utcNow ?? DateTime.utc(2026, 6, 15, 10, 0),
      localToday: today ?? const LocalDate(2026, 6, 15),
    );
    var seq = 0;
    String nextId() => 'test-id-${++seq}';

    final recordTargetProgress = RecordTargetProgress(
      repository: resolutionRepo,
      clock: clock,
      idGenerator: nextId,
    );
    final targetPort = FaultInjectingTargetPort(
      DriftTargetAttributionAdapter(
        resolutionRepository: resolutionRepo,
        recordTargetProgress: recordTargetProgress,
      ),
    );
    final executor = TaskTransitionExecutor(
      dailyRepository: dailyRepo,
      clock: clock,
      idGenerator: nextId,
      targetAttributionPort: targetPort,
    );

    await resolutionRepo.saveResolution(
      resolution: const Resolution(
        id: 'res-run',
        title: 'Run 100 km',
        category: ResolutionCategory.healthFitness,
        status: ResolutionStatus.active,
        startDate: LocalDate(2026, 5, 1),
        firstActivatedLocalDate: LocalDate(2026, 5, 1),
        timezone: 'Asia/Kolkata',
        targetValue: 100,
        targetUnit: 'km',
        createdAtUtcMillis: 100,
        updatedAtUtcMillis: 100,
      ),
      initialSchedule: const ResolutionSchedule(
        id: 'sched-run',
        resolutionId: 'res-run',
        recurrenceType: RecurrenceType.daily,
        selectedDaysMask: 127,
        dailyQuantity: 5.0,
        effectiveFrom: LocalDate(2026, 5, 1),
        createdAtUtcMillis: 100,
      ),
    );

    return ActivityExecutionTestHarness._(
      db: db,
      dailyRepo: dailyRepo,
      resolutionRepo: resolutionRepo,
      clock: clock,
      targetPort: targetPort,
      executor: executor,
      completeTask: CompleteDailyTask(executor),
      logPartial: LogPartialDailyTask(executor),
      skipTask: SkipDailyTask(executor),
      reverseTask: ReverseDailyTaskActivity(
        executor: executor,
        dailyRepository: dailyRepo,
        clock: clock,
      ),
      correctHistory: CorrectHistoricalActivity(executor),
      rolloverMissed: RolloverMissedTasks(
        dailyRepository: dailyRepo,
        executor: executor,
        clock: clock,
      ),
      getHistory: GetTaskActivityHistory(dailyRepo),
    );
  }

  final AppDatabase db;
  final DriftDailyAccountabilityRepository dailyRepo;
  final DriftResolutionRepository resolutionRepo;
  final MutableTestClock clock;
  final FaultInjectingTargetPort targetPort;
  final TaskTransitionExecutor executor;
  final CompleteDailyTask completeTask;
  final LogPartialDailyTask logPartial;
  final SkipDailyTask skipTask;
  final ReverseDailyTaskActivity reverseTask;
  final CorrectHistoricalActivity correctHistory;
  final RolloverMissedTasks rolloverMissed;
  final GetTaskActivityHistory getHistory;

  DailyTask buildTask({
    required String id,
    required LocalDate localDate,
    ActivitySourceType sourceType = ActivitySourceType.resolution,
    String sourceId = 'res-run',
    int slotIndex = 0,
    DailyTaskStatus status = DailyTaskStatus.notStarted,
    double? plannedQuantity = 5.0,
    String? quantityUnit = 'km',
    int? expectedDurationMinutes = 30,
  }) {
    return DailyTask(
      id: id,
      sourceType: sourceType,
      sourceId: sourceId,
      scheduleVersionId: 'sched-run',
      localDate: localDate,
      slotIndex: slotIndex,
      titleSnapshot: 'Morning Run',
      categorySnapshot: 'health_fitness',
      preferredTimeMinutes: 420,
      expectedDurationMinutes: expectedDurationMinutes,
      plannedQuantity: plannedQuantity,
      quantityUnit: quantityUnit,
      status: status,
      timezone: clock.currentTimezoneName(),
      createdAtUtcMillis: 1000,
      updatedAtUtcMillis: 1000,
    );
  }

  Future<void> dispose() => db.close();
}
