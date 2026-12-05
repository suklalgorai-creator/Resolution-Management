import 'package:flutter/foundation.dart';

import 'notification_preferences.dart';

/// Platform notification permission state decoupled from OS APIs.
enum NotificationPermissionState {
  granted,
  denied,
  permanentlyDenied,
  unsupported,
  unknown,
}

/// Sanitized platform capability & readiness snapshot (`Phase 6.1`).
@immutable
final class NotificationPlatformStatus {
  const NotificationPlatformStatus({
    required this.isPlatformSupported,
    required this.isInitialized,
    required this.permissionState,
    required this.areNotificationsEnabled,
    required this.channelsInitialized,
    this.supportsInexactScheduling = false,
    this.errorCode,
  });

  const NotificationPlatformStatus.uninitialized()
    : isPlatformSupported = false,
      isInitialized = false,
      permissionState = NotificationPermissionState.unknown,
      areNotificationsEnabled = false,
      channelsInitialized = false,
      supportsInexactScheduling = false,
      errorCode = null;

  const NotificationPlatformStatus.unsupported()
    : isPlatformSupported = false,
      isInitialized = false,
      permissionState = NotificationPermissionState.unsupported,
      areNotificationsEnabled = false,
      channelsInitialized = false,
      supportsInexactScheduling = false,
      errorCode = null;

  final bool isPlatformSupported;
  final bool isInitialized;
  final NotificationPermissionState permissionState;
  final bool areNotificationsEnabled;
  final bool channelsInitialized;
  final bool supportsInexactScheduling;

  /// Safe, non-PII diagnostic code (never raw exceptions or user data).
  final String? errorCode;

  NotificationPlatformStatus copyWith({
    bool? isPlatformSupported,
    bool? isInitialized,
    NotificationPermissionState? permissionState,
    bool? areNotificationsEnabled,
    bool? channelsInitialized,
    bool? supportsInexactScheduling,
    Object? errorCode = _sentinel,
  }) {
    return NotificationPlatformStatus(
      isPlatformSupported: isPlatformSupported ?? this.isPlatformSupported,
      isInitialized: isInitialized ?? this.isInitialized,
      permissionState: permissionState ?? this.permissionState,
      areNotificationsEnabled:
          areNotificationsEnabled ?? this.areNotificationsEnabled,
      channelsInitialized: channelsInitialized ?? this.channelsInitialized,
      supportsInexactScheduling:
          supportsInexactScheduling ?? this.supportsInexactScheduling,
      errorCode: identical(errorCode, _sentinel)
          ? this.errorCode
          : errorCode as String?,
    );
  }
}

const Object _sentinel = Object();

/// Purpose-specific future-safe command for inexact zoned scheduling (`Phase 6.2+`).
///
/// Always carries sanitized display text and enforces
/// [NotificationLockScreenVisibility.private] without exposing exact-alarm modes.
@immutable
final class NotificationScheduleCommand {
  const NotificationScheduleCommand({
    required this.id,
    required this.channelId,
    required this.title,
    required this.body,
    required this.scheduledAtUtcMillis,
    required this.ianaTimezone,
    this.payload,
    this.visibility = NotificationLockScreenVisibility.private,
  });

  final int id;
  final String channelId;
  final String title;
  final String body;
  final int scheduledAtUtcMillis;
  final String ianaTimezone;
  final String? payload;
  final NotificationLockScreenVisibility visibility;
}
