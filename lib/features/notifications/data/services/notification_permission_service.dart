import '../../domain/entities/notification_platform_status.dart';
import '../../domain/ports/notification_platform_adapter.dart';

/// Application-safe wrapper for querying and explicitly requesting OS
/// notification permissions (`Phase 6.1`).
///
/// Contextual UI flows invoke [requestPermission]; startup never calls it.
final class NotificationPermissionService {
  const NotificationPermissionService(this._adapter);

  final NotificationPlatformAdapter _adapter;

  Future<NotificationPermissionState> checkPermissionStatus() =>
      _adapter.checkPermissionStatus();

  Future<NotificationPermissionState> requestPermission() =>
      _adapter.requestPermission();

  Future<bool> areNotificationsEnabled() => _adapter.areNotificationsEnabled();

  Future<NotificationPlatformStatus> refreshStatus() =>
      _adapter.refreshStatus();
}
