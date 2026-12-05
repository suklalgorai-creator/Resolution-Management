import 'package:flutter/foundation.dart';

import 'notification_preferences.dart';

/// Supported notification channels for MVP (`Phase 6.1`).
enum NotificationChannelType {
  accountabilityReminders,
  resolutionReminders,
  habitReminders,
}

/// Abstract channel importance kept independent of Android plugin classes.
enum NotificationChannelImportance { defaultImportance, highImportance }

/// Immutable Android notification channel definition (`Phase 6.1`).
@immutable
final class NotificationChannelSpec {
  const NotificationChannelSpec({
    required this.type,
    required this.id,
    required this.name,
    required this.description,
    required this.importance,
    this.lockScreenVisibility = NotificationLockScreenVisibility.private,
    this.playSound = true,
    this.enableVibration = true,
    this.showBadge = true,
  });

  final NotificationChannelType type;
  final String id;
  final String name;
  final String description;
  final NotificationChannelImportance importance;
  final NotificationLockScreenVisibility lockScreenVisibility;
  final bool playSound;
  final bool enableVibration;
  final bool showBadge;
}

/// Minimal, privacy-safe MVP notification channel catalog.
abstract final class AppNotificationChannels {
  static const String accountabilityId = 'accountability_reminders';
  static const String resolutionsId = 'resolution_reminders';
  static const String habitsId = 'habit_reminders';

  static const NotificationChannelSpec accountabilityReminders =
      NotificationChannelSpec(
        type: NotificationChannelType.accountabilityReminders,
        id: accountabilityId,
        name: 'Accountability Reminders',
        description:
            'Gentle daily check-in prompts and optional pause resume nudges.',
        importance: NotificationChannelImportance.defaultImportance,
      );

  static const NotificationChannelSpec
  resolutionReminders = NotificationChannelSpec(
    type: NotificationChannelType.resolutionReminders,
    id: resolutionsId,
    name: 'Resolution Reminders',
    description:
        'Scheduled reminders and approaching target-date alerts for active resolutions.',
    importance: NotificationChannelImportance.defaultImportance,
  );

  static const NotificationChannelSpec habitReminders = NotificationChannelSpec(
    type: NotificationChannelType.habitReminders,
    id: habitsId,
    name: 'Habit Reminders',
    description: 'Scheduled reminders for active recurring habits.',
    importance: NotificationChannelImportance.defaultImportance,
  );

  static const List<NotificationChannelSpec> mvpChannels = [
    accountabilityReminders,
    resolutionReminders,
    habitReminders,
  ];
}
