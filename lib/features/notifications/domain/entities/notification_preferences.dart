import 'package:flutter/foundation.dart';

import '../../../resolutions/domain/exceptions/domain_exceptions.dart';

/// Approved lock-screen privacy posture for all MVP notifications.
///
/// Public lock-screen visibility is intentionally excluded from MVP (`Phase 6.1`).
enum NotificationLockScreenVisibility {
  private('private');

  const NotificationLockScreenVisibility(this.storageKey);

  final String storageKey;

  /// Parses stored visibility safely, always enforcing [private].
  static NotificationLockScreenVisibility parseStorageKey(String? raw) =>
      NotificationLockScreenVisibility.private;
}

/// Typed, validated local notification preferences (`Phase 6.1`).
@immutable
final class NotificationPreferences {
  const NotificationPreferences({
    this.notificationsEnabled = false,
    this.quietHoursEnabled = true,
    this.quietHoursStartMinutes = defaultQuietHoursStartMinutes,
    this.quietHoursEndMinutes = defaultQuietHoursEndMinutes,
    this.lockScreenVisibility = NotificationLockScreenVisibility.private,
  });

  /// Safe defaults matching Phase 6.1 owner-approved decisions:
  /// - Global notifications: disabled (`false`)
  /// - Quiet hours: enabled (`true`), `22:00` (`1320`) – `07:00` (`420`)
  /// - Lock-screen visibility: [NotificationLockScreenVisibility.private]
  factory NotificationPreferences.defaults() => const NotificationPreferences();

  /// Builds preferences while sanitizing any invalid/corrupted stored values
  /// back to their approved defaults.
  factory NotificationPreferences.sanitized({
    bool? notificationsEnabled,
    bool? quietHoursEnabled,
    int? quietHoursStartMinutes,
    int? quietHoursEndMinutes,
    String? rawVisibility,
  }) {
    return NotificationPreferences(
      notificationsEnabled: notificationsEnabled ?? false,
      quietHoursEnabled: quietHoursEnabled ?? true,
      quietHoursStartMinutes: isValidMinuteOfDay(quietHoursStartMinutes)
          ? quietHoursStartMinutes!
          : defaultQuietHoursStartMinutes,
      quietHoursEndMinutes: isValidMinuteOfDay(quietHoursEndMinutes)
          ? quietHoursEndMinutes!
          : defaultQuietHoursEndMinutes,
      lockScreenVisibility: NotificationLockScreenVisibility.parseStorageKey(
        rawVisibility,
      ),
    );
  }

  static const int minMinuteOfDay = 0;
  static const int maxMinuteOfDay = 1439;
  static const int defaultQuietHoursStartMinutes = 22 * 60;
  static const int defaultQuietHoursEndMinutes = 7 * 60;

  final bool notificationsEnabled;
  final bool quietHoursEnabled;
  final int quietHoursStartMinutes;
  final int quietHoursEndMinutes;
  final NotificationLockScreenVisibility lockScreenVisibility;

  static bool isValidMinuteOfDay(int? value) =>
      value != null && value >= minMinuteOfDay && value <= maxMinuteOfDay;

  /// Validates ranges before persisting caller-supplied preferences.
  void validateOrThrow() {
    if (!isValidMinuteOfDay(quietHoursStartMinutes)) {
      throw const DomainValidationException(
        'Quiet hours start minutes must be between 0 and 1439.',
      );
    }
    if (!isValidMinuteOfDay(quietHoursEndMinutes)) {
      throw const DomainValidationException(
        'Quiet hours end minutes must be between 0 and 1439.',
      );
    }
  }

  NotificationPreferences copyWith({
    bool? notificationsEnabled,
    bool? quietHoursEnabled,
    int? quietHoursStartMinutes,
    int? quietHoursEndMinutes,
  }) {
    return NotificationPreferences(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietHoursStartMinutes:
          quietHoursStartMinutes ?? this.quietHoursStartMinutes,
      quietHoursEndMinutes: quietHoursEndMinutes ?? this.quietHoursEndMinutes,
      lockScreenVisibility: NotificationLockScreenVisibility.private,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationPreferences &&
          other.notificationsEnabled == notificationsEnabled &&
          other.quietHoursEnabled == quietHoursEnabled &&
          other.quietHoursStartMinutes == quietHoursStartMinutes &&
          other.quietHoursEndMinutes == quietHoursEndMinutes &&
          other.lockScreenVisibility == lockScreenVisibility;

  @override
  int get hashCode => Object.hash(
    notificationsEnabled,
    quietHoursEnabled,
    quietHoursStartMinutes,
    quietHoursEndMinutes,
    lockScreenVisibility,
  );
}
