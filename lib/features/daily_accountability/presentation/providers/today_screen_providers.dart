import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/sync/accountability_execution_providers.dart';
import '../../../../core/utils/local_date.dart';
import '../../../resolutions/presentation/providers/resolution_providers.dart';
import '../../domain/entities/activity_execution_result.dart';
import '../../domain/entities/daily_task.dart';
import '../../domain/enums/daily_task_status.dart';
import '../../domain/policies/historical_correction_policy.dart';
import 'daily_accountability_providers.dart';

/// Currently selected calendar date on the Today screen.
final selectedTodayDateProvider =
    NotifierProvider<SelectedTodayDateNotifier, LocalDate>(
      SelectedTodayDateNotifier.new,
    );

final class SelectedTodayDateNotifier extends Notifier<LocalDate> {
  @override
  LocalDate build() => ref.watch(appClockProvider).todayLocal();

  void selectDate(LocalDate date) {
    if (state != date) {
      state = date;
    }
  }

  void previousDay() {
    state = state.addDays(-1);
  }

  void nextDay() {
    state = state.addDays(1);
  }

  void goToToday() {
    state = ref.read(appClockProvider).todayLocal();
  }
}

/// Live stream of non-cancelled [DailyTask]s for [selectedTodayDateProvider].
final tasksForSelectedDateProvider =
    StreamProvider.autoDispose<List<DailyTask>>((ref) {
      final date = ref.watch(selectedTodayDateProvider);
      final repo = ref.watch(dailyAccountabilityRepositoryProvider);
      return repo.watchTasksForDate(date).map((tasks) {
        return tasks
            .where((t) => t.deletedAtUtcMillis == null)
            .toList(growable: false);
      });
    });

/// Summary counts for the selected date's tasks.
final class TodaySummary {
  const TodaySummary({
    required this.totalCount,
    required this.completedCount,
    required this.partialCount,
    required this.skippedCount,
    required this.missedCount,
    required this.remainingCount,
  });

  factory TodaySummary.fromTasks(List<DailyTask> tasks) {
    var completed = 0;
    var partial = 0;
    var skipped = 0;
    var missed = 0;
    var remaining = 0;

    for (final task in tasks) {
      switch (task.status) {
        case DailyTaskStatus.completed:
          completed++;
        case DailyTaskStatus.partiallyCompleted:
          partial++;
        case DailyTaskStatus.intentionallySkipped:
          skipped++;
        case DailyTaskStatus.missed:
          missed++;
        case DailyTaskStatus.notStarted:
        case DailyTaskStatus.inProgress:
          remaining++;
      }
    }

    return TodaySummary(
      totalCount: tasks.length,
      completedCount: completed,
      partialCount: partial,
      skippedCount: skipped,
      missedCount: missed,
      remainingCount: remaining,
    );
  }

  final int totalCount;
  final int completedCount;
  final int partialCount;
  final int skippedCount;
  final int missedCount;
  final int remainingCount;

  double get completionRatio => totalCount == 0
      ? 0.0
      : (completedCount + partialCount * 0.5) / totalCount;
}

/// Controller for executing Today screen task actions and reading task history.
final todayTaskActionProvider = Provider<TodayTaskActionController>(
  TodayTaskActionController.new,
);

class TodayTaskActionController {
  const TodayTaskActionController(this._ref);

  final Ref _ref;

  void _assertDateEditable(DailyTask task) {
    final today = _ref.read(appClockProvider).todayLocal();
    HistoricalCorrectionPolicy.assertEditable(task.localDate, today: today);
  }

  Future<void> startTask(DailyTask task) async {
    _assertDateEditable(task);
    await _ref
        .read(completeDailyTaskProvider)
        .startTask(
          taskId: task.id,
          expectedSourceType: task.sourceType,
          expectedSourceId: task.sourceId,
          expectedCurrentStatus: task.status,
        );
  }

  Future<void> completeTask(DailyTask task) async {
    _assertDateEditable(task);
    await _ref
        .read(completeDailyTaskProvider)
        .call(
          taskId: task.id,
          expectedSourceType: task.sourceType,
          expectedSourceId: task.sourceId,
          expectedCurrentStatus: task.status,
        );
  }

  Future<void> logPartialTask(
    DailyTask task, {
    double? actualQuantity,
    String? quantityUnit,
    int? actualDurationMinutes,
    String? note,
  }) async {
    _assertDateEditable(task);
    await _ref
        .read(logPartialDailyTaskProvider)
        .call(
          taskId: task.id,
          actualQuantity: actualQuantity,
          quantityUnit: quantityUnit,
          actualDurationMinutes: actualDurationMinutes,
          note: note,
          expectedSourceType: task.sourceType,
          expectedSourceId: task.sourceId,
          expectedCurrentStatus: task.status,
        );
  }

  Future<void> skipTask(DailyTask task, {String? reason}) async {
    _assertDateEditable(task);
    await _ref
        .read(skipDailyTaskProvider)
        .call(
          taskId: task.id,
          note: reason,
          expectedSourceType: task.sourceType,
          expectedSourceId: task.sourceId,
          expectedCurrentStatus: task.status,
        );
  }

  Future<void> undoTask(DailyTask task) async {
    _assertDateEditable(task);
    await _ref
        .read(reverseDailyTaskActivityProvider)
        .undoOrReverse(
          taskId: task.id,
          expectedSourceType: task.sourceType,
          expectedSourceId: task.sourceId,
        );
  }

  Future<TaskActivityHistoryView> getTaskHistory(String taskId) {
    return _ref.read(getTaskActivityHistoryProvider).forTask(taskId);
  }

  Future<void> correctHistoricalActivity(
    DailyTask task, {
    required DailyTaskStatus correctedStatus,
    double? actualQuantity,
    String? quantityUnit,
    int? actualDurationMinutes,
    String? note,
    String? expectedCurrentLogId,
  }) async {
    _assertDateEditable(task);
    await _ref
        .read(correctHistoricalActivityProvider)
        .call(
          taskId: task.id,
          correctedStatus: correctedStatus,
          actualQuantity: actualQuantity,
          quantityUnit: quantityUnit,
          actualDurationMinutes: actualDurationMinutes,
          note: note,
          expectedCurrentLogId: expectedCurrentLogId,
          expectedSourceType: task.sourceType,
          expectedSourceId: task.sourceId,
        );
  }
}
