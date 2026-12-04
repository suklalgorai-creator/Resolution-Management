import '../../../../core/utils/local_date.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/activity_log.dart';
import '../entities/daily_task.dart';
import '../enums/activity_log_event_type.dart';
import '../enums/daily_task_status.dart';
import 'historical_correction_policy.dart';

/// Pure deterministic lifecycle policy for [DailyTask] transitions.
abstract final class DailyTaskLifecyclePolicy {
  static DailyTaskStatus statusAfterReversal(
    LocalDate taskDate, {
    required LocalDate today,
  }) {
    HistoricalCorrectionPolicy.assertEditable(taskDate, today: today);
    return taskDate == today
        ? DailyTaskStatus.notStarted
        : DailyTaskStatus.missed;
  }

  static bool requiresActivityLog({
    DailyTaskStatus? from,
    required DailyTaskStatus to,
    bool isReversal = false,
  }) {
    if (isReversal) return true;
    if (from != null && from.isResolved && to.isUnfinished) {
      return true;
    }
    return to == DailyTaskStatus.completed ||
        to == DailyTaskStatus.partiallyCompleted ||
        to == DailyTaskStatus.intentionallySkipped ||
        to == DailyTaskStatus.missed;
  }

  static bool canTransition({
    required DailyTaskStatus from,
    required DailyTaskStatus to,
    required LocalDate taskDate,
    required LocalDate today,
    bool isSystemRollover = false,
    bool isReversal = false,
  }) {
    if (from == to) return false;

    if (isSystemRollover) {
      return to == DailyTaskStatus.missed &&
          taskDate < today &&
          from.isUnfinished;
    }

    if (!HistoricalCorrectionPolicy.isEditableDate(taskDate, today: today)) {
      return false;
    }

    if (to == DailyTaskStatus.missed && !isReversal) {
      return taskDate < today && from.isUnfinished;
    }

    return switch (from) {
      DailyTaskStatus.notStarted =>
        to == DailyTaskStatus.inProgress ||
            to == DailyTaskStatus.completed ||
            to == DailyTaskStatus.partiallyCompleted ||
            to == DailyTaskStatus.intentionallySkipped,
      DailyTaskStatus.inProgress =>
        to == DailyTaskStatus.notStarted ||
            to == DailyTaskStatus.completed ||
            to == DailyTaskStatus.partiallyCompleted ||
            to == DailyTaskStatus.intentionallySkipped,
      DailyTaskStatus.completed ||
      DailyTaskStatus.partiallyCompleted ||
      DailyTaskStatus.intentionallySkipped => _canTransitionFromResolved(
        from: from,
        to: to,
        taskDate: taskDate,
        today: today,
        isReversal: isReversal,
      ),
      DailyTaskStatus.missed =>
        to == DailyTaskStatus.completed ||
            to == DailyTaskStatus.partiallyCompleted ||
            to == DailyTaskStatus.intentionallySkipped,
    };
  }

  static bool _canTransitionFromResolved({
    required DailyTaskStatus from,
    required DailyTaskStatus to,
    required LocalDate taskDate,
    required LocalDate today,
    required bool isReversal,
  }) {
    if (to == DailyTaskStatus.notStarted) {
      return isReversal && taskDate == today;
    }
    if (to == DailyTaskStatus.missed) {
      return isReversal && taskDate < today;
    }
    if (to == DailyTaskStatus.inProgress) {
      return isReversal &&
          taskDate == today &&
          (from == DailyTaskStatus.completed ||
              from == DailyTaskStatus.partiallyCompleted);
    }
    return to == DailyTaskStatus.completed ||
        to == DailyTaskStatus.partiallyCompleted ||
        to == DailyTaskStatus.intentionallySkipped;
  }

  static void assertTransitionAllowed({
    required DailyTaskStatus from,
    required DailyTaskStatus to,
    required LocalDate taskDate,
    required LocalDate today,
    bool isSystemRollover = false,
    bool isReversal = false,
  }) {
    if (!isSystemRollover) {
      HistoricalCorrectionPolicy.assertEditable(taskDate, today: today);
    }
    if (!canTransition(
      from: from,
      to: to,
      taskDate: taskDate,
      today: today,
      isSystemRollover: isSystemRollover,
      isReversal: isReversal,
    )) {
      throw InvalidLifecycleTransitionException(
        'Invalid daily task transition "${from.storageKey}" -> '
        '"${to.storageKey}" for date ${taskDate.toIsoString()}.',
      );
    }
  }

  /// Validates an explicit reversal leaving a resolved state, requiring a valid
  /// active non-reverted [ActivityLog] backing the prior outcome.
  static ActivityLog assertValidReversalWithHistory({
    required DailyTask task,
    required List<ActivityLog> existingLogs,
    required DailyTaskStatus targetStatus,
    required LocalDate today,
  }) {
    if (!task.status.isResolved) {
      throw InvalidLifecycleTransitionException(
        'Cannot reverse unfinished daily task status "${task.status.storageKey}".',
      );
    }
    assertTransitionAllowed(
      from: task.status,
      to: targetStatus,
      taskDate: task.localDate,
      today: today,
      isReversal: true,
    );
    final currentLogs = existingLogs
        .where((log) => log.dailyTaskId == task.id && log.isCurrent)
        .toList(growable: false);
    if (currentLogs.length != 1) {
      throw const DomainValidationException(
        'Reversal requires a single current ActivityLog entry for this task.',
      );
    }
    final currentLog = currentLogs.single;
    if (currentLog.eventType == ActivityLogEventType.reverted) {
      throw const DomainValidationException(
        'Cannot reverse an ActivityLog that is already reverted.',
      );
    }
    return currentLog;
  }
}
