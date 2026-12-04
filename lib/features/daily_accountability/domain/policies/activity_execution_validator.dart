import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/activity_log.dart';
import '../entities/daily_task.dart';
import '../enums/activity_log_event_type.dart';
import '../enums/activity_source_type.dart';
import '../enums/daily_task_status.dart';

/// Validated execution payload resolved against a scheduled [DailyTask].
typedef ValidatedActivityPayload = ({
  double? actualQuantity,
  String? quantityUnit,
  int? actualDurationMinutes,
  String? note,
});

/// Pure validation helpers for Phase 5.3 activity logging, corrections,
/// supersession integrity, and duplicate detection.
abstract final class ActivityExecutionValidator {
  static void assertTaskAssociation(
    DailyTask task, {
    ActivitySourceType? expectedSourceType,
    String? expectedSourceId,
  }) {
    if (expectedSourceType != null && task.sourceType != expectedSourceType) {
      throw DomainValidationException(
        'DailyTask "${task.id}" belongs to ${task.sourceType.storageKey}, '
        'expected ${expectedSourceType.storageKey}.',
      );
    }
    if (expectedSourceId != null && task.sourceId != expectedSourceId) {
      throw DomainValidationException(
        'DailyTask "${task.id}" does not belong to source "$expectedSourceId".',
      );
    }
  }

  static ValidatedActivityPayload validateCompletionInput(
    DailyTask task, {
    double? actualQuantity,
    String? quantityUnit,
    int? actualDurationMinutes,
    String? note,
  }) {
    final normalizedUnit = normalizeOptionalText(quantityUnit);
    final normalizedNote = normalizeOptionalText(note);
    _validateUnitCompatibility(task, normalizedUnit);
    if (actualQuantity != null) {
      if (!actualQuantity.isFinite || actualQuantity <= 0) {
        throw const DomainValidationException(
          'Completed quantity must be a finite number greater than zero.',
        );
      }
    }
    if (actualDurationMinutes != null && actualDurationMinutes < 0) {
      throw const DomainValidationException(
        'Completed duration cannot be negative.',
      );
    }
    return (
      actualQuantity: actualQuantity ?? task.plannedQuantity,
      quantityUnit: normalizedUnit ?? task.quantityUnit,
      actualDurationMinutes: actualDurationMinutes,
      note: normalizedNote,
    );
  }

  static ValidatedActivityPayload validatePartialInput(
    DailyTask task, {
    double? actualQuantity,
    String? quantityUnit,
    int? actualDurationMinutes,
    String? note,
  }) {
    final normalizedUnit = normalizeOptionalText(quantityUnit);
    final normalizedNote = normalizeOptionalText(note);
    _validateUnitCompatibility(task, normalizedUnit);

    if (actualQuantity != null) {
      if (!actualQuantity.isFinite || actualQuantity < 0) {
        throw const DomainValidationException(
          'Partial completion quantity cannot be negative or non-finite.',
        );
      }
    }
    if (actualDurationMinutes != null && actualDurationMinutes < 0) {
      throw const DomainValidationException(
        'Partial completion duration cannot be negative.',
      );
    }

    final hasPositiveQuantity = actualQuantity != null && actualQuantity > 0;
    final hasPositiveDuration =
        actualDurationMinutes != null && actualDurationMinutes > 0;
    final hasNote = normalizedNote != null;
    if (!hasPositiveQuantity && !hasPositiveDuration && !hasNote) {
      throw const DomainValidationException(
        'Partial completion requires a positive quantity, positive duration, '
        'or progress note.',
      );
    }

    return (
      actualQuantity: actualQuantity,
      quantityUnit: normalizedUnit ?? task.quantityUnit,
      actualDurationMinutes: actualDurationMinutes,
      note: normalizedNote,
    );
  }

  /// Validates an intentional skip payload, rejecting completion metrics
  /// (`actualQuantity`, `actualDurationMinutes`, `quantityUnit`) cleanly at
  /// the domain layer without relying on SQLite constraints (`P1-1`).
  static ValidatedActivityPayload validateSkipInput({
    double? actualQuantity,
    String? quantityUnit,
    int? actualDurationMinutes,
    String? note,
  }) {
    if (actualDurationMinutes != null) {
      if (actualDurationMinutes < 0) {
        throw const DomainValidationException(
          'Activity duration cannot be negative.',
        );
      }
      throw const DomainValidationException(
        'Intentional skip cannot include actual duration.',
      );
    }
    if (actualQuantity != null) {
      if (!actualQuantity.isFinite || actualQuantity < 0) {
        throw const DomainValidationException(
          'Activity quantity must be finite and non-negative.',
        );
      }
      throw const DomainValidationException(
        'Intentional skip cannot include actual quantity.',
      );
    }
    if (normalizeOptionalText(quantityUnit) != null) {
      throw const DomainValidationException(
        'Intentional skip cannot include a quantity unit.',
      );
    }
    return (
      actualQuantity: null,
      quantityUnit: null,
      actualDurationMinutes: null,
      note: normalizeOptionalText(note),
    );
  }

  static String? normalizeOptionalText(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static void _validateUnitCompatibility(DailyTask task, String? providedUnit) {
    final taskUnit = normalizeOptionalText(task.quantityUnit);
    if (taskUnit != null &&
        providedUnit != null &&
        taskUnit.toLowerCase() != providedUnit.toLowerCase()) {
      throw DomainValidationException(
        'Unit "$providedUnit" does not match scheduled task unit "$taskUnit".',
      );
    }
  }

  /// Validates the existing activity log chain on [task] and ensures any new log
  /// with [supersedesLogId] links cleanly without missing parents, mismatched
  /// tasks, stale parents, self-references, or cycles.
  static ActivityLog? resolveAndValidateSupersessionParent({
    required DailyTask task,
    required List<ActivityLog> existingLogs,
    required String newLogId,
    String? expectedCurrentLogId,
  }) {
    for (final log in existingLogs) {
      if (log.dailyTaskId != task.id) {
        throw const DomainValidationException(
          'ActivityLog history contains an entry for a different DailyTask.',
        );
      }
      if (log.supersedesLogId == log.id) {
        throw const DomainValidationException(
          'Corrupted ActivityLog history: self-referential supersedesLogId.',
        );
      }
    }

    final currentLogs = existingLogs
        .where((log) => log.isCurrent)
        .toList(growable: false);
    if (currentLogs.length > 1) {
      throw const DomainValidationException(
        'ActivityLog invariant violated: multiple isCurrent entries exist.',
      );
    }
    final currentLog = currentLogs.isEmpty ? null : currentLogs.single;

    if (expectedCurrentLogId != null &&
        currentLog?.id != expectedCurrentLogId) {
      throw InvalidLifecycleTransitionException(
        'Activity history changed concurrently: expected current log '
        '"$expectedCurrentLogId", found "${currentLog?.id}".',
      );
    }

    if (currentLog != null) {
      if (currentLog.id == newLogId) {
        throw const DomainValidationException(
          'ActivityLog cannot supersede itself.',
        );
      }
      final byId = <String, ActivityLog>{
        for (final log in existingLogs) log.id: log,
      };
      final visited = <String>{newLogId};
      String? cursor = currentLog.id;
      while (cursor != null) {
        if (!visited.add(cursor)) {
          throw const DomainValidationException(
            'ActivityLog supersedesLogId chain contains a cycle.',
          );
        }
        final node = byId[cursor];
        if (node == null) {
          throw DomainValidationException(
            'Missing parent ActivityLog "$cursor" in supersession chain.',
          );
        }
        cursor = node.supersedesLogId;
      }
    }
    return currentLog;
  }

  static bool hasEquivalentOutcome({
    required DailyTask task,
    required ActivityLog? currentLog,
    required DailyTaskStatus targetStatus,
    required ActivityLogEventType expectedEventType,
    double? actualQuantity,
    String? quantityUnit,
    int? actualDurationMinutes,
    String? note,
  }) {
    if (task.status != targetStatus ||
        currentLog == null ||
        !currentLog.isCurrent) {
      return false;
    }
    if (currentLog.eventType != expectedEventType) {
      return false;
    }
    return _doublesEqual(currentLog.actualQuantity, actualQuantity) &&
        normalizeOptionalText(currentLog.quantityUnit)?.toLowerCase() ==
            normalizeOptionalText(quantityUnit)?.toLowerCase() &&
        currentLog.actualDurationMinutes == actualDurationMinutes &&
        normalizeOptionalText(currentLog.note) == normalizeOptionalText(note);
  }

  static bool _doublesEqual(double? a, double? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;
    return (a - b).abs() < 1e-9;
  }
}
