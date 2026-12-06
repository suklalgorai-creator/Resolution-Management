import '../../../../core/utils/local_date.dart';
import 'desired_notification.dart';
import 'notification_category.dart';

/// Base sealed input candidate accepted by the pure notification planner.
sealed class NotificationPlanCandidate {
  const NotificationPlanCandidate({
    required this.category,
    required this.sourceType,
    required this.sourceId,
    required this.ianaTimezone,
    this.slotIndex = 0,
  });

  final NotificationCategory category;
  final NotificationSourceType sourceType;
  final String sourceId;
  final String ianaTimezone;
  final int slotIndex;
}

/// Candidate for a scheduled active resolution occurrence.
final class ResolutionReminderPlanCandidate extends NotificationPlanCandidate {
  const ResolutionReminderPlanCandidate({
    required String resolutionId,
    required this.scheduleId,
    required this.occurrenceDate,
    super.slotIndex = 0,
    required this.preferredTimeMinutes,
    this.reminderOffsetMinutes = 0,
    required super.ianaTimezone,
    required this.isResolutionActive,
    required this.remindersEnabled,
    this.isTaskSuppressed = false,
    this.scheduleSignature,
  }) : super(
         category: NotificationCategory.resolutionReminder,
         sourceType: NotificationSourceType.resolution,
         sourceId: resolutionId,
       );

  final String scheduleId;
  final LocalDate occurrenceDate;
  final int? preferredTimeMinutes;
  final int reminderOffsetMinutes;
  final bool isResolutionActive;
  final bool remindersEnabled;
  final bool isTaskSuppressed;
  final String? scheduleSignature;
}

/// Candidate for an approaching resolution target-date deadline reminder.
final class ResolutionDeadlinePlanCandidate extends NotificationPlanCandidate {
  const ResolutionDeadlinePlanCandidate({
    required String resolutionId,
    required this.targetEndDate,
    required this.deadlineReminderDaysBefore,
    this.reminderTimeMinutes = defaultDeadlineReminderTimeMinutes,
    required super.ianaTimezone,
    required this.isResolutionActive,
    this.logicalVariant = defaultVariant,
    this.scheduleSignature,
  }) : super(
         category: NotificationCategory.resolutionDeadline,
         sourceType: NotificationSourceType.resolution,
         sourceId: resolutionId,
         slotIndex: 0,
       );

  static const int defaultDeadlineReminderTimeMinutes = 9 * 60;
  static const String defaultVariant = 'deadline';

  final LocalDate targetEndDate;
  final int? deadlineReminderDaysBefore;
  final int? reminderTimeMinutes;
  final bool isResolutionActive;
  final String logicalVariant;
  final String? scheduleSignature;
}

/// Candidate for a scheduled active habit occurrence.
final class HabitReminderPlanCandidate extends NotificationPlanCandidate {
  const HabitReminderPlanCandidate({
    required String habitId,
    required this.occurrenceDate,
    super.slotIndex = 0,
    required this.preferredTimeMinutes,
    this.reminderOffsetMinutes = 0,
    required super.ianaTimezone,
    required this.isHabitActive,
    required this.remindersEnabled,
    this.isTaskSuppressed = false,
    this.scheduleSignature,
  }) : super(
         category: NotificationCategory.habitReminder,
         sourceType: NotificationSourceType.habit,
         sourceId: habitId,
       );

  final LocalDate occurrenceDate;
  final int? preferredTimeMinutes;
  final int reminderOffsetMinutes;
  final bool isHabitActive;
  final bool remindersEnabled;
  final bool isTaskSuppressed;
  final String? scheduleSignature;
}

/// Candidate for a one-time pause resume nudge.
final class PauseResumeNudgePlanCandidate extends NotificationPlanCandidate {
  const PauseResumeNudgePlanCandidate({
    required String resolutionId,
    required this.pauseRecordId,
    required this.resumeNudgeAtUtcMillis,
    required super.ianaTimezone,
    required this.isResolutionPaused,
    required this.isPauseOpen,
    this.logicalVariant = defaultVariant,
  }) : super(
         category: NotificationCategory.pauseResumeNudge,
         sourceType: NotificationSourceType.resolution,
         sourceId: resolutionId,
         slotIndex: 0,
       );

  static const String defaultVariant = 'resume_nudge';

  final String pauseRecordId;
  final int? resumeNudgeAtUtcMillis;
  final bool isResolutionPaused;
  final bool isPauseOpen;
  final String logicalVariant;
}

/// Sanitized, non-PII diagnostic codes emitted during planning.
enum NotificationPlanDiagnosticCode {
  globallyDisabled('globally_disabled'),
  sourceInactive('source_inactive'),
  remindersDisabled('reminders_disabled'),
  taskSuppressed('task_suppressed'),
  invalidSchedule('invalid_schedule'),
  invalidTimezone('invalid_timezone'),
  pastOccurrence('past_occurrence'),
  expiredDeferredOccurrence('expired_deferred_occurrence'),
  duplicateLogicalNotification('duplicate_logical_notification'),
  idCollision('id_collision');

  const NotificationPlanDiagnosticCode(this.storageKey);

  final String storageKey;
}

/// Privacy-safe planning outcome diagnostic entry.
final class NotificationPlanDiagnostic {
  const NotificationPlanDiagnostic({
    required this.code,
    this.category,
    this.sourceType,
    this.sourceId,
    this.logicalOccurrenceDate,
    this.slotIndex,
    this.detailCode,
  });

  final NotificationPlanDiagnosticCode code;
  final NotificationCategory? category;
  final NotificationSourceType? sourceType;
  final String? sourceId;
  final LocalDate? logicalOccurrenceDate;
  final int? slotIndex;
  final String? detailCode;
}

/// Deterministic output of [NotificationPlanner.plan].
final class NotificationPlanResult {
  NotificationPlanResult({
    required List<DesiredNotification> desiredNotifications,
    required List<NotificationPlanDiagnostic> diagnostics,
    this.hasCollisionError = false,
  }) : desiredNotifications = List<DesiredNotification>.unmodifiable(
         desiredNotifications,
       ),
       diagnostics = List<NotificationPlanDiagnostic>.unmodifiable(diagnostics);

  final List<DesiredNotification> desiredNotifications;
  final List<NotificationPlanDiagnostic> diagnostics;
  final bool hasCollisionError;

  bool get isSuccess => !hasCollisionError;
}
