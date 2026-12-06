import 'notification_channel_spec.dart';

/// Approved logical notification categories for Phase 6.2.
enum NotificationCategory {
  resolutionReminder(
    storageKey: 'resolution_reminder',
    defaultChannelId: AppNotificationChannels.resolutionsId,
    expectedSourceType: NotificationSourceType.resolution,
    genericTitle: 'Resolution Reminder',
    genericBody: 'You have a scheduled resolution check-in.',
  ),
  resolutionDeadline(
    storageKey: 'resolution_deadline',
    defaultChannelId: AppNotificationChannels.resolutionsId,
    expectedSourceType: NotificationSourceType.resolution,
    genericTitle: 'Upcoming Target Date',
    genericBody: 'An active resolution target date is approaching.',
  ),
  habitReminder(
    storageKey: 'habit_reminder',
    defaultChannelId: AppNotificationChannels.habitsId,
    expectedSourceType: NotificationSourceType.habit,
    genericTitle: 'Habit Reminder',
    genericBody: 'You have a scheduled habit check-in.',
  ),
  pauseResumeNudge(
    storageKey: 'pause_resume_nudge',
    defaultChannelId: AppNotificationChannels.accountabilityId,
    expectedSourceType: NotificationSourceType.resolution,
    genericTitle: 'Resume Check-In',
    genericBody: 'Your paused resolution has a scheduled resume nudge.',
  );

  const NotificationCategory({
    required this.storageKey,
    required this.defaultChannelId,
    required this.expectedSourceType,
    required this.genericTitle,
    required this.genericBody,
  });

  final String storageKey;
  final String defaultChannelId;
  final NotificationSourceType expectedSourceType;

  /// Privacy-safe generic copy containing zero personal titles or details.
  final String genericTitle;

  /// Privacy-safe generic body containing zero personal titles or details.
  final String genericBody;

  /// Parses [raw] defensively, returning `null` when unknown or malformed.
  static NotificationCategory? tryParseStorageKey(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    for (final value in values) {
      if (value.storageKey == raw) {
        return value;
      }
    }
    return null;
  }
}

/// Originating domain record type for a notification category.
enum NotificationSourceType {
  resolution('resolution'),
  habit('habit');

  const NotificationSourceType(this.storageKey);

  final String storageKey;

  /// Parses [raw] defensively, returning `null` when unknown or malformed.
  static NotificationSourceType? tryParseStorageKey(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    for (final value in values) {
      if (value.storageKey == raw) {
        return value;
      }
    }
    return null;
  }
}

/// Delivery disposition recorded inside the opaque notification payload.
enum NotificationDeliveryDisposition {
  scheduled('scheduled'),
  deferredOnce('deferred_once');

  const NotificationDeliveryDisposition(this.storageKey);

  final String storageKey;

  /// Parses [raw] defensively, returning `null` when unknown or malformed.
  static NotificationDeliveryDisposition? tryParseStorageKey(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    for (final value in values) {
      if (value.storageKey == raw) {
        return value;
      }
    }
    return null;
  }
}
