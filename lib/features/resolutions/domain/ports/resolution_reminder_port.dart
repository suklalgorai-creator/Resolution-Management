import '../entities/resolution.dart';
import '../entities/resolution_schedule.dart';

/// Port implemented by the Notification Engine (`03-technical-spec` §4).
abstract interface class ResolutionReminderPort {
  /// Schedules a rolling reminder window respecting quiet hours, `status == active`,
  /// deadline lead reminders, and local timezone.
  Future<void> rescheduleRemindersForResolution({
    required Resolution resolution,
    ResolutionSchedule? schedule,
  });

  /// Schedules a one-time resume nudge only when explicitly enabled during Pause.
  Future<void> scheduleResumeNudge({
    required String resolutionId,
    required DateTime triggerAtUtc,
  });

  /// Cancels all pending reminders for a resolution (`BR-03`, `BR-04`).
  Future<void> cancelAllReminders(String resolutionId);
}
