import '../entities/activity_log.dart';
import '../entities/daily_task.dart';

/// Outcome returned after executing a task lifecycle or activity transition.
final class TaskExecutionResult {
  const TaskExecutionResult({
    required this.task,
    this.activityLog,
    this.wasIdempotentNoOp = false,
    this.updatedTargetAchievedValue,
  });

  final DailyTask task;
  final ActivityLog? activityLog;
  final bool wasIdempotentNoOp;
  final double? updatedTargetAchievedValue;
}

/// Summary of an explicit overdue-to-missed rollover pass.
final class MissedRolloverResult {
  const MissedRolloverResult({
    required this.scannedCount,
    required this.markedMissedCount,
    this.softCancelledCount = 0,
    required this.updatedTasks,
  });

  final int scannedCount;
  final int markedMissedCount;
  final int softCancelledCount;
  final List<DailyTask> updatedTasks;
}

/// Full audit view for a single [DailyTask] preserving both the currently
/// applicable [ActivityLog] and all superseded/reverted historical records.
final class TaskActivityHistoryView {
  const TaskActivityHistoryView({
    required this.task,
    required this.currentLog,
    required this.historyNewestFirst,
  });

  final DailyTask task;
  final ActivityLog? currentLog;
  final List<ActivityLog> historyNewestFirst;

  int get totalLogCount => historyNewestFirst.length;
  int get supersededCount =>
      historyNewestFirst.where((log) => !log.isCurrent).length;
}
