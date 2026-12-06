import 'pending_notification_descriptor.dart';

/// Privacy-safe failure categories returned by platform adapter operations.
enum NotificationPlatformFailureReason {
  unsupportedPlatform('unsupported_platform'),
  notInitialized('not_initialized'),
  permissionDenied('permission_denied'),
  pluginUnavailable('notification_plugin_unavailable'),
  invalidInput('invalid_notification_input'),
  invalidTimezone('invalid_timezone'),
  invalidScheduleTime('invalid_schedule_time'),
  platformError('notification_platform_error');

  const NotificationPlatformFailureReason(this.storageKey);

  final String storageKey;
}

/// Structured outcome of reading pending OS/plugin notification requests.
final class PendingNotificationsReadResult {
  PendingNotificationsReadResult.success(
    List<PendingNotificationDescriptor> descriptors, {
    this.hasDuplicateIds = false,
  }) : isSuccess = true,
       descriptors = List<PendingNotificationDescriptor>.unmodifiable(
         descriptors,
       ),
       failureReason = null,
       errorCode = null;

  const PendingNotificationsReadResult.failure({
    required NotificationPlatformFailureReason reason,
    required String this.errorCode,
  }) : isSuccess = false,
       descriptors = const <PendingNotificationDescriptor>[],
       hasDuplicateIds = false,
       failureReason = reason;

  final bool isSuccess;
  final List<PendingNotificationDescriptor> descriptors;
  final bool hasDuplicateIds;
  final NotificationPlatformFailureReason? failureReason;

  /// Non-PII diagnostic code (never raw exception messages or user content).
  final String? errorCode;
}

/// Structured outcome of scheduling or cancelling a single platform request.
final class NotificationPlatformOpResult {
  const NotificationPlatformOpResult.success(this.notificationId)
    : isSuccess = true,
      failureReason = null,
      errorCode = null;

  const NotificationPlatformOpResult.failure({
    required this.notificationId,
    required NotificationPlatformFailureReason reason,
    required String this.errorCode,
  }) : isSuccess = false,
       failureReason = reason;

  final int notificationId;
  final bool isSuccess;
  final NotificationPlatformFailureReason? failureReason;

  /// Non-PII diagnostic code (never raw exception messages or user content).
  final String? errorCode;
}
