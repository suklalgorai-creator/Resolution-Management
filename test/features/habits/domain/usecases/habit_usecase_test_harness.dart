import 'dart:async';

import 'package:drift/native.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/core/utils/weekday_mask.dart';
import 'package:resolution_assistant/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart';
import 'package:resolution_assistant/features/daily_accountability/data/repositories/drift_daily_accountability_repository.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/repositories/daily_accountability_repository.dart';
import 'package:resolution_assistant/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:resolution_assistant/features/habits/data/repositories/drift_habit_repository.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit_lifecycle_result.dart';
import 'package:resolution_assistant/features/habits/domain/ports/habit_schedule_sync_port.dart';
import 'package:resolution_assistant/features/habits/domain/services/habit_task_generator.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/archive_habit.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/pause_habit.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/resume_habit.dart';
import 'package:resolution_assistant/features/habits/domain/usecases/unarchive_habit.dart';

final class FakeHabitClock implements AppClock {
  FakeHabitClock({
    required this.utcNow,
    required this.localToday,
    required this.timezone,
  });

  DateTime utcNow;
  LocalDate localToday;
  String timezone;

  @override
  DateTime nowUtc() => utcNow.toUtc();

  @override
  LocalDate todayLocal() => localToday;

  @override
  String currentTimezoneName() => timezone;
}

final class DbBackedHabitSyncPort implements HabitScheduleSyncPort {
  DbBackedHabitSyncPort({
    required this.habitRepo,
    required this.dailyRepo,
    required this.clock,
    required this.idGenerator,
    this.syncHorizonDays = 4,
  });

  final DriftHabitRepository habitRepo;
  final DriftDailyAccountabilityRepository dailyRepo;
  final AppClock clock;
  final String Function() idGenerator;
  final int syncHorizonDays;
  final HabitTaskGenerator _generator = const HabitTaskGenerator();

  Future<void> _serial = Future<void>.value();
  bool throwOnCancel = false;
  bool throwOnSync = false;

  @override
  Future<T> runSerializedMutation<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _serial = _serial.then((_) async {
      try {
        completer.complete(await action());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  @override
  Future<int> cancelFutureTasks({
    required String habitId,
    required LocalDate fromDate,
    required int nowUtcMillis,
  }) async {
    final cancelled = await dailyRepo.cancelUnfinishedFutureTasks(
      sourceType: ActivitySourceType.habit,
      sourceId: habitId,
      fromDate: fromDate,
      nowUtcMillis: nowUtcMillis,
    );
    if (throwOnCancel) {
      throw StateError('Injected sync cancellation failure');
    }
    return cancelled;
  }

  @override
  Future<HabitTaskSyncCounts> syncHabitFromDate({
    required Habit habit,
    required LocalDate fromDate,
    required int nowUtcMillis,
  }) async {
    final toDate = fromDate.addDays(syncHorizonDays);
    final pauses = await habitRepo.getPauseHistory(habit.id);
    final plan = _generator.generate(
      habit: habit,
      pauseHistory: pauses,
      fromDate: fromDate,
      toDateInclusive: toDate,
      today: clock.todayLocal(),
      timezone: clock.currentTimezoneName(),
      nowUtcMillis: nowUtcMillis,
      idGenerator: idGenerator,
    );
    final atomic = await dailyRepo.reconcileAndPersistTasks(
      reconciliations: [
        SourceReconciliationScope(
          sourceType: ActivitySourceType.habit,
          sourceId: habit.id,
          fromDate: fromDate,
          toDateInclusive: toDate,
          validSlots: plan.validSlots,
        ),
      ],
      tasksToEnsure: plan.tasks,
      nowUtcMillis: nowUtcMillis,
    );
    if (throwOnSync) {
      throw StateError('Injected sync regeneration failure');
    }
    return HabitTaskSyncCounts(
      cancelledCount: atomic.cancelledObsoleteCount,
      generatedCount:
          atomic.syncResult.insertedCount + atomic.syncResult.updatedCount,
    );
  }
}

final class HabitUseCaseTestHarness {
  HabitUseCaseTestHarness({
    DateTime? utcNow,
    LocalDate? localToday,
    int syncHorizonDays = 4,
  }) {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    habitRepo = DriftHabitRepository(HabitLocalDataSource(db));
    dailyRepo = DriftDailyAccountabilityRepository(
      DailyAccountabilityLocalDataSource(db),
    );
    clock = FakeHabitClock(
      utcNow: utcNow ?? DateTime.utc(2026, 6, 15, 10),
      localToday: localToday ?? const LocalDate(2026, 6, 15),
      timezone: 'Asia/Kolkata',
    );
    var nextId = 0;
    syncPort = DbBackedHabitSyncPort(
      habitRepo: habitRepo,
      dailyRepo: dailyRepo,
      clock: clock,
      idGenerator: () => 'dt-gen-${++nextId}',
      syncHorizonDays: syncHorizonDays,
    );
    pauseHabit = PauseHabit(
      habitRepository: habitRepo,
      scheduleSyncPort: syncPort,
      clock: clock,
      idGenerator: () => 'hp-${++nextId}',
    );
    resumeHabit = ResumeHabit(
      habitRepository: habitRepo,
      scheduleSyncPort: syncPort,
      clock: clock,
    );
    archiveHabit = ArchiveHabit(
      habitRepository: habitRepo,
      scheduleSyncPort: syncPort,
      clock: clock,
    );
    unarchiveHabit = UnarchiveHabit(
      habitRepository: habitRepo,
      scheduleSyncPort: syncPort,
      clock: clock,
    );
  }

  late final AppDatabase db;
  late final DriftHabitRepository habitRepo;
  late final DriftDailyAccountabilityRepository dailyRepo;
  late final FakeHabitClock clock;
  late final DbBackedHabitSyncPort syncPort;
  late final PauseHabit pauseHabit;
  late final ResumeHabit resumeHabit;
  late final ArchiveHabit archiveHabit;
  late final UnarchiveHabit unarchiveHabit;

  Habit buildHabit({
    required String id,
    HabitRecurrenceType recurrenceType = HabitRecurrenceType.daily,
    int? intervalDays,
    LocalDate? intervalAnchorDate,
    LocalDate startDate = const LocalDate(2026, 6, 1),
  }) {
    return Habit(
      id: id,
      title: 'Evening Walk',
      category: HabitCategory.healthFitness,
      status: HabitStatus.active,
      startDate: startDate,
      recurrenceType: recurrenceType,
      selectedDaysMask: WeekdayMask.allDays,
      intervalDays: intervalDays,
      intervalAnchorDate: intervalAnchorDate,
      timezone: 'Asia/Kolkata',
      createdAtUtcMillis: 1000,
      updatedAtUtcMillis: 1000,
    );
  }

  DailyTask buildTask({
    required String id,
    required String habitId,
    required LocalDate date,
    DailyTaskStatus status = DailyTaskStatus.notStarted,
  }) {
    return DailyTask(
      id: id,
      sourceType: ActivitySourceType.habit,
      sourceId: habitId,
      localDate: date,
      slotIndex: 0,
      titleSnapshot: 'Evening Walk',
      status: status,
      timezone: 'Asia/Kolkata',
      createdAtUtcMillis: 1000,
      updatedAtUtcMillis: 1000,
      completedAtUtcMillis: status == DailyTaskStatus.completed ? 1500 : null,
    );
  }

  Future<void> dispose() => db.close();
}
