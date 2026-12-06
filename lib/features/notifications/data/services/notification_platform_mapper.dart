import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/notification_channel_spec.dart';
import '../../domain/entities/notification_platform_operation_result.dart';
import '../../domain/entities/pending_notification_descriptor.dart';
import '../../domain/services/notification_payload_codec.dart';

/// Data-layer mapper converting `flutter_local_notifications` pending records,
/// channel specs, and plugin exceptions into domain-safe descriptors and
/// sanitized operation outcomes (`Phase 6.2`).
abstract final class NotificationPlatformMapper {
  static tz.Location? resolveLocation(String ianaTimezone) {
    if (ianaTimezone == 'UTC') {
      return tz.UTC;
    }
    try {
      return tz.getLocation(ianaTimezone);
    } catch (_) {
      return null;
    }
  }

  static NotificationPlatformOpResult? checkOpPreconditions({
    required int notificationId,
    required bool isAndroidSupported,
    required bool isInitialized,
  }) {
    if (!isAndroidSupported) {
      return NotificationPlatformOpResult.failure(
        notificationId: notificationId,
        reason: NotificationPlatformFailureReason.unsupportedPlatform,
        errorCode: 'notification_platform_unsupported',
      );
    }
    if (!isInitialized) {
      return NotificationPlatformOpResult.failure(
        notificationId: notificationId,
        reason: NotificationPlatformFailureReason.notInitialized,
        errorCode: 'notification_not_initialized',
      );
    }
    return null;
  }

  static NotificationChannelSpec? findMvpChannel(String channelId) {
    for (final channel in AppNotificationChannels.mvpChannels) {
      if (channel.id == channelId) {
        return channel;
      }
    }
    return null;
  }

  static AndroidNotificationChannel toAndroidChannel(
    NotificationChannelSpec spec,
  ) {
    return AndroidNotificationChannel(
      spec.id,
      spec.name,
      description: spec.description,
      importance: switch (spec.importance) {
        NotificationChannelImportance.defaultImportance =>
          Importance.defaultImportance,
        NotificationChannelImportance.highImportance => Importance.high,
      },
      playSound: spec.playSound,
      enableVibration: spec.enableVibration,
      showBadge: spec.showBadge,
    );
  }

  static AndroidNotificationDetails buildPrivateAndroidDetails(
    NotificationChannelSpec channel,
  ) {
    return AndroidNotificationDetails(
      channel.id,
      channel.name,
      channelDescription: channel.description,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      visibility: NotificationVisibility.private,
    );
  }

  static PendingNotificationsReadResult mapPendingRequests(
    List<PendingNotificationRequest> pending,
    NotificationPayloadCodec codec,
  ) {
    final seenIds = <int>{};
    var hasDuplicateIds = false;
    final descriptors = <PendingNotificationDescriptor>[];
    for (final request in pending) {
      if (!seenIds.add(request.id)) {
        hasDuplicateIds = true;
      }
      descriptors.add(
        PendingNotificationDescriptor.fromRaw(
          notificationId: request.id,
          payload: request.payload,
          codec: codec,
        ),
      );
    }
    return PendingNotificationsReadResult.success(
      descriptors,
      hasDuplicateIds: hasDuplicateIds,
    );
  }

  static PendingNotificationsReadResult mapReadException(Object error) {
    if (error is MissingPluginException) {
      return const PendingNotificationsReadResult.failure(
        reason: NotificationPlatformFailureReason.pluginUnavailable,
        errorCode: 'notification_plugin_unavailable',
      );
    }
    if (error is PlatformException) {
      return const PendingNotificationsReadResult.failure(
        reason: NotificationPlatformFailureReason.platformError,
        errorCode: 'notification_pending_read_platform_error',
      );
    }
    return const PendingNotificationsReadResult.failure(
      reason: NotificationPlatformFailureReason.platformError,
      errorCode: 'notification_pending_read_failed',
    );
  }

  static NotificationPlatformOpResult mapOpException({
    required int notificationId,
    required Object error,
    required String platformErrorCode,
    required String unexpectedErrorCode,
  }) {
    if (error is MissingPluginException) {
      return NotificationPlatformOpResult.failure(
        notificationId: notificationId,
        reason: NotificationPlatformFailureReason.pluginUnavailable,
        errorCode: 'notification_plugin_unavailable',
      );
    }
    if (error is ArgumentError) {
      return NotificationPlatformOpResult.failure(
        notificationId: notificationId,
        reason: NotificationPlatformFailureReason.invalidScheduleTime,
        errorCode: 'notification_invalid_schedule_time',
      );
    }
    if (error is PlatformException) {
      final code = error.code.toLowerCase();
      final isPermission =
          code.contains('permission') || code.contains('denied');
      return NotificationPlatformOpResult.failure(
        notificationId: notificationId,
        reason: isPermission
            ? NotificationPlatformFailureReason.permissionDenied
            : NotificationPlatformFailureReason.platformError,
        errorCode: isPermission
            ? 'notification_permission_denied'
            : platformErrorCode,
      );
    }
    return NotificationPlatformOpResult.failure(
      notificationId: notificationId,
      reason: NotificationPlatformFailureReason.platformError,
      errorCode: unexpectedErrorCode,
    );
  }
}
