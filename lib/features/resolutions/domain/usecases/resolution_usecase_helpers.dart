import '../../../../core/utils/local_date.dart';
import '../entities/resolution.dart';
import '../entities/resolution_schedule.dart';
import '../exceptions/domain_exceptions.dart';
import '../ports/daily_schedule_sync_port.dart';
import '../ports/resolution_reminder_port.dart';

/// Shared validation and side-effect helpers for Resolution UseCases.
abstract final class ResolutionUseCaseHelpers {
  static const int rollingSyncHorizonDays = 14;

  static String validateTitle(String rawTitle) {
    final trimmed = rawTitle.trim();
    if (trimmed.isEmpty || trimmed.length > 120) {
      throw const DomainValidationException(
        'Title must be between 1 and 120 non-whitespace characters.',
      );
    }
    return trimmed;
  }

  static void validateDates({LocalDate? startDate, LocalDate? endDate}) {
    if (startDate != null && endDate != null && endDate < startDate) {
      throw const DomainValidationException(
        'End date cannot be earlier than start date (BR-02).',
      );
    }
  }

  static void validateTarget({double? targetValue, String? targetUnit}) {
    if (targetValue != null && targetValue <= 0) {
      throw const DomainValidationException(
        'Target value must be greater than zero.',
      );
    }
    if (targetValue != null &&
        (targetUnit == null || targetUnit.trim().isEmpty)) {
      throw const DomainValidationException(
        'Target unit is required when a numeric target is set.',
      );
    }
  }

  static void validateReadyForActivation(Resolution resolution) {
    validateTitle(resolution.title);
    if (resolution.category == null) {
      throw const DomainValidationException(
        'Category is required before activating a resolution (BR-01).',
      );
    }
    if (resolution.startDate == null) {
      throw const DomainValidationException(
        'Start date is required before activating a resolution (BR-01).',
      );
    }
    if (resolution.timezone.trim().isEmpty) {
      throw const DomainValidationException(
        'Timezone is required before activating a resolution (BR-01).',
      );
    }
    validateDates(startDate: resolution.startDate, endDate: resolution.endDate);
    validateTarget(
      targetValue: resolution.targetValue,
      targetUnit: resolution.targetUnit,
    );
  }

  static void validateSchedule(ResolutionSchedule schedule) {
    if (schedule.effectiveTo != null &&
        schedule.effectiveTo! < schedule.effectiveFrom) {
      throw const DomainValidationException(
        'Schedule effectiveTo cannot precede effectiveFrom.',
      );
    }
    if (schedule.recurrenceType == RecurrenceType.customInterval &&
        (schedule.intervalDays == null || schedule.intervalDays! <= 0)) {
      throw const DomainValidationException(
        'Custom interval schedule requires intervalDays >= 1.',
      );
    }
    if (schedule.weeklyTargetCount != null &&
        (schedule.weeklyTargetCount! < 1 || schedule.weeklyTargetCount! > 7)) {
      throw const DomainValidationException(
        'Weekly target count must be between 1 and 7.',
      );
    }
    if (schedule.preferredTimeMinutes != null &&
        (schedule.preferredTimeMinutes! < 0 ||
            schedule.preferredTimeMinutes! > 1439)) {
      throw const DomainValidationException(
        'Preferred time minutes must be between 0 and 1439.',
      );
    }
  }

  /// Syncs future tasks and reminders when [resolution] is `Active`.
  /// Never backfills past dates (`Edge Case #1`) and never emits past `endDate`.
  static Future<void> syncActiveTasksAndReminders({
    required Resolution resolution,
    required ResolutionSchedule? schedule,
    required LocalDate today,
    required DailyScheduleSyncPort scheduleSyncPort,
    required ResolutionReminderPort reminderPort,
  }) async {
    if (resolution.status != ResolutionStatus.active) return;

    if (schedule != null && resolution.startDate != null) {
      final start = resolution.startDate! > today
          ? resolution.startDate!
          : today;
      final horizonEnd = today.addDays(rollingSyncHorizonDays - 1);
      final endDate = resolution.endDate;
      final toDate = (endDate != null && endDate < horizonEnd)
          ? endDate
          : horizonEnd;

      if (start <= toDate) {
        await scheduleSyncPort.syncTasksForResolution(
          resolution: resolution,
          schedule: schedule,
          fromDate: start,
          toDateInclusive: toDate,
        );
      }
    }

    await reminderPort.rescheduleRemindersForResolution(
      resolution: resolution,
      schedule: schedule,
    );
  }

  static Future<void> cancelTasksAndReminders({
    required String resolutionId,
    required LocalDate fromDate,
    required DailyScheduleSyncPort scheduleSyncPort,
    required ResolutionReminderPort reminderPort,
  }) async {
    await scheduleSyncPort.cancelFutureTasks(
      resolutionId: resolutionId,
      fromDate: fromDate,
    );
    await reminderPort.cancelAllReminders(resolutionId);
  }
}
