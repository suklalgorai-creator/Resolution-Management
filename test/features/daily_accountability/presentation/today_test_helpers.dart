import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resolution_assistant/core/theme/app_theme.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/activity_execution_result.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/activity_log.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_log_event_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/presentation/providers/today_screen_providers.dart';
import 'package:resolution_assistant/features/daily_accountability/presentation/screens/today_screen.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

final class FakeAppClock implements AppClock {
  const FakeAppClock(this._today);
  final LocalDate _today;

  @override
  DateTime nowUtc() => DateTime.utc(_today.year, _today.month, _today.day, 9);

  @override
  LocalDate todayLocal() => _today;

  @override
  String currentTimezoneName() => 'UTC';
}

final class FakeTodayTaskActionController implements TodayTaskActionController {
  int startCalls = 0;
  int completeCalls = 0;
  int partialCalls = 0;
  int skipCalls = 0;
  int undoCalls = 0;
  int historyCalls = 0;
  int correctionCalls = 0;
  int? lastPartialDuration;
  DailyTaskStatus? lastCorrectedStatus;

  @override
  Future<void> startTask(DailyTask task) async => startCalls++;

  @override
  Future<void> completeTask(DailyTask task) async => completeCalls++;

  @override
  Future<void> logPartialTask(
    DailyTask task, {
    double? actualQuantity,
    String? quantityUnit,
    int? actualDurationMinutes,
    String? note,
  }) async {
    partialCalls++;
    lastPartialDuration = actualDurationMinutes;
  }

  @override
  Future<void> skipTask(DailyTask task, {String? reason}) async => skipCalls++;

  @override
  Future<void> undoTask(DailyTask task) async => undoCalls++;

  @override
  Future<TaskActivityHistoryView> getTaskHistory(String taskId) async {
    historyCalls++;
    final task = sampleDailyTask(id: taskId, status: DailyTaskStatus.completed);
    final ts = DateTime.utc(2026, 12, 4, 8).millisecondsSinceEpoch;
    return TaskActivityHistoryView(
      task: task,
      currentLog: ActivityLog(
        id: 'log-1',
        dailyTaskId: taskId,
        sourceType: ActivitySourceType.resolution,
        sourceId: 'src-1',
        loggedLocalDate: task.localDate,
        eventType: ActivityLogEventType.completed,
        isCurrent: true,
        timezone: 'UTC',
        occurredAtUtcMillis: ts,
        createdAtUtcMillis: ts,
      ),
      historyNewestFirst: [
        ActivityLog(
          id: 'log-1',
          dailyTaskId: taskId,
          sourceType: ActivitySourceType.resolution,
          sourceId: 'src-1',
          loggedLocalDate: task.localDate,
          eventType: ActivityLogEventType.completed,
          isCurrent: true,
          timezone: 'UTC',
          occurredAtUtcMillis: ts,
          createdAtUtcMillis: ts,
          note: 'Initial completion',
        ),
      ],
    );
  }

  @override
  Future<void> correctHistoricalActivity(
    DailyTask task, {
    required DailyTaskStatus correctedStatus,
    double? actualQuantity,
    String? quantityUnit,
    int? actualDurationMinutes,
    String? note,
    String? expectedCurrentLogId,
  }) async {
    correctionCalls++;
    lastCorrectedStatus = correctedStatus;
  }
}

DailyTask sampleDailyTask({
  String id = 'task-1',
  String title = 'Read 20 pages',
  DailyTaskStatus status = DailyTaskStatus.notStarted,
  ActivitySourceType sourceType = ActivitySourceType.resolution,
  LocalDate localDate = const LocalDate(2026, 12, 4),
}) {
  final now = DateTime.utc(2026, 12, 4, 8);
  return DailyTask(
    id: id,
    sourceType: sourceType,
    sourceId: 'src-1',
    localDate: localDate,
    titleSnapshot: title,
    status: status,
    timezone: 'UTC',
    plannedQuantity: 20,
    quantityUnit: 'pages',
    expectedDurationMinutes: 30,
    createdAtUtcMillis: now.millisecondsSinceEpoch,
    updatedAtUtcMillis: now.millisecondsSinceEpoch,
  );
}

Widget buildTodayTestApp({
  Key? key,
  required List<DailyTask> tasks,
  ThemeMode themeMode = ThemeMode.light,
  double textScale = 1.0,
  EdgeInsets padding = EdgeInsets.zero,
  TodayTaskActionController? actionController,
}) {
  const today = LocalDate(2026, 12, 4);
  return ProviderScope(
    key: key,
    overrides: [
      appClockProvider.overrideWithValue(const FakeAppClock(today)),
      tasksForSelectedDateProvider.overrideWith((ref) {
        final selected = ref.watch(selectedTodayDateProvider);
        return Stream.value(
          tasks
              .map(
                (t) => DailyTask(
                  id: t.id,
                  sourceType: t.sourceType,
                  sourceId: t.sourceId,
                  localDate: selected,
                  titleSnapshot: t.titleSnapshot,
                  status: t.status,
                  timezone: t.timezone,
                  plannedQuantity: t.plannedQuantity,
                  quantityUnit: t.quantityUnit,
                  expectedDurationMinutes: t.expectedDurationMinutes,
                  createdAtUtcMillis: t.createdAtUtcMillis,
                  updatedAtUtcMillis: t.updatedAtUtcMillis,
                ),
              )
              .toList(growable: false),
        );
      }),
      if (actionController != null)
        todayTaskActionProvider.overrideWithValue(actionController),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          padding: padding,
          viewPadding: padding,
        ),
        child: child!,
      ),
      home: const TodayScreen(),
    ),
  );
}
