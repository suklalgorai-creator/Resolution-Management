import '../entities/notification_channel_spec.dart';
import '../entities/notification_platform_status.dart';

/// Mockable platform adapter isolating `flutter_local_notifications` and OS
/// channel/permission APIs from domain and application layers (`Phase 6.1`).
abstract interface class NotificationPlatformAdapter {
  NotificationPlatformStatus get currentStatus;

  /// Idempotently initializes the notification plugin and notification channels
  /// without prompting the user for runtime permissions.
  Future<NotificationPlatformStatus> initialize();

  /// Idempotently creates/updates Android notification channels.
  Future<void> initializeChannels(List<NotificationChannelSpec> channels);

  /// Queries OS-level notification permission status without prompting.
  Future<NotificationPermissionState> checkPermissionStatus();

  /// Explicitly requests OS notification permission when triggered by user intent.
  Future<NotificationPermissionState> requestPermission();

  /// Returns whether notifications are enabled at the OS level.
  Future<bool> areNotificationsEnabled();

  /// Refreshes and returns the latest platform status without side effects.
  Future<NotificationPlatformStatus> refreshStatus();

  /// Future-ready interface for Phase 6.2+ `inexactAllowWhileIdle` scheduling.
  Future<void> scheduleInexactZoned(NotificationScheduleCommand command);

  /// Cancels one pending or active notification by integer ID.
  Future<void> cancel(int notificationId);

  /// Cancels all pending and active notifications.
  Future<void> cancelAll();

  /// Returns integer IDs of currently pending scheduled notifications.
  Future<List<int>> getPendingNotificationIds();
}
