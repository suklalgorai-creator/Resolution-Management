import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/desired_notification.dart';
import '../../domain/entities/notification_channel_spec.dart';
import '../../domain/entities/notification_platform_operation_result.dart';
import '../../domain/entities/notification_platform_status.dart';
import '../../domain/entities/notification_preferences.dart';
import '../../domain/ports/notification_platform_adapter.dart';
import '../../domain/services/notification_id_generator.dart';
import '../../domain/services/notification_payload_codec.dart';
import 'notification_platform_mapper.dart';
import 'notification_plugin_client.dart';

/// Android-first implementation of [NotificationPlatformAdapter] backed by
/// `flutter_local_notifications` (`Phase 6.1–6.2`).
final class FlutterLocalNotificationsAdapter
    implements NotificationPlatformAdapter {
  FlutterLocalNotificationsAdapter({
    @visibleForTesting NotificationPluginClient? client,
    @visibleForTesting TargetPlatform Function()? platformResolver,
    @visibleForTesting bool Function()? isWebResolver,
    NotificationPayloadCodec payloadCodec = const NotificationPayloadCodec(),
  }) : _client = client ?? DefaultNotificationPluginClient(),
       _platformResolver = platformResolver ?? _defaultPlatform,
       _isWebResolver = isWebResolver ?? _defaultIsWeb,
       _payloadCodec = payloadCodec;

  static const String defaultAndroidIcon = '@mipmap/ic_launcher';

  final NotificationPluginClient _client;
  final TargetPlatform Function() _platformResolver;
  final bool Function() _isWebResolver;
  final NotificationPayloadCodec _payloadCodec;

  NotificationPlatformStatus _status =
      const NotificationPlatformStatus.uninitialized();
  Future<NotificationPlatformStatus>? _inFlightInit;

  static TargetPlatform _defaultPlatform() => defaultTargetPlatform;
  static bool _defaultIsWeb() => kIsWeb;

  bool get _isAndroidSupported =>
      !_isWebResolver() && _platformResolver() == TargetPlatform.android;

  @override
  NotificationPlatformStatus get currentStatus => _status;

  @override
  Future<NotificationPlatformStatus> initialize() {
    if (!_isAndroidSupported) {
      _status = const NotificationPlatformStatus.unsupported();
      return Future<NotificationPlatformStatus>.value(_status);
    }
    if (_status.isInitialized &&
        _status.channelsInitialized &&
        _status.errorCode == null) {
      return Future<NotificationPlatformStatus>.value(_status);
    }
    final pending = _inFlightInit;
    if (pending != null) {
      return pending;
    }
    late final Future<NotificationPlatformStatus> future;
    future = _runInitialize().whenComplete(() {
      if (identical(_inFlightInit, future)) {
        _inFlightInit = null;
      }
    });
    _inFlightInit = future;
    return future;
  }

  Future<NotificationPlatformStatus> _runInitialize() async {
    try {
      final initialized = await _client.initializeAndroid(
        defaultIcon: defaultAndroidIcon,
      );
      if (initialized == false) {
        _status = const NotificationPlatformStatus(
          isPlatformSupported: true,
          isInitialized: false,
          permissionState: NotificationPermissionState.unknown,
          areNotificationsEnabled: false,
          channelsInitialized: false,
          supportsInexactScheduling: false,
          errorCode: 'notification_init_rejected',
        );
        return _status;
      }

      await initializeChannels(AppNotificationChannels.mvpChannels);
      final enabled = await areNotificationsEnabled();
      final permission = enabled
          ? NotificationPermissionState.granted
          : NotificationPermissionState.denied;

      _status = NotificationPlatformStatus(
        isPlatformSupported: true,
        isInitialized: true,
        permissionState: permission,
        areNotificationsEnabled: enabled,
        channelsInitialized: true,
        supportsInexactScheduling: true,
      );
      return _status;
    } on MissingPluginException {
      _status = const NotificationPlatformStatus(
        isPlatformSupported: true,
        isInitialized: false,
        permissionState: NotificationPermissionState.unknown,
        areNotificationsEnabled: false,
        channelsInitialized: false,
        supportsInexactScheduling: false,
        errorCode: 'notification_plugin_unavailable',
      );
      return _status;
    } catch (_) {
      _status = const NotificationPlatformStatus(
        isPlatformSupported: true,
        isInitialized: false,
        permissionState: NotificationPermissionState.unknown,
        areNotificationsEnabled: false,
        channelsInitialized: false,
        supportsInexactScheduling: false,
        errorCode: 'notification_init_failed',
      );
      return _status;
    }
  }

  @override
  Future<void> initializeChannels(
    List<NotificationChannelSpec> channels,
  ) async {
    if (!_isAndroidSupported) return;
    for (final spec in channels) {
      await _client.createAndroidChannel(
        NotificationPlatformMapper.toAndroidChannel(spec),
      );
    }
  }

  @override
  Future<bool> areNotificationsEnabled() async {
    if (!_isAndroidSupported) return false;
    try {
      return await _client.areAndroidNotificationsEnabled() ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<NotificationPermissionState> checkPermissionStatus() async {
    if (!_isAndroidSupported) {
      return NotificationPermissionState.unsupported;
    }
    try {
      final enabled = await _client.areAndroidNotificationsEnabled();
      if (enabled == null) return NotificationPermissionState.unknown;
      return enabled
          ? NotificationPermissionState.granted
          : NotificationPermissionState.denied;
    } catch (_) {
      return NotificationPermissionState.unknown;
    }
  }

  @override
  Future<NotificationPermissionState> requestPermission() async {
    if (!_isAndroidSupported) {
      return NotificationPermissionState.unsupported;
    }
    try {
      final granted = await _client.requestAndroidNotificationsPermission();
      final nextState = switch (granted) {
        true => NotificationPermissionState.granted,
        false => NotificationPermissionState.denied,
        null => NotificationPermissionState.unknown,
      };
      _status = _status.copyWith(
        permissionState: nextState,
        areNotificationsEnabled: granted == true,
      );
      return nextState;
    } catch (_) {
      return NotificationPermissionState.unknown;
    }
  }

  @override
  Future<NotificationPlatformStatus> refreshStatus() async {
    if (!_isAndroidSupported) {
      _status = const NotificationPlatformStatus.unsupported();
      return _status;
    }
    final permission = await checkPermissionStatus();
    final enabled = permission == NotificationPermissionState.granted;
    _status = _status.copyWith(
      isPlatformSupported: true,
      permissionState: permission,
      areNotificationsEnabled: enabled,
    );
    return _status;
  }

  @override
  Future<PendingNotificationsReadResult>
  getPendingNotificationDescriptors() async {
    if (!_isAndroidSupported) {
      return const PendingNotificationsReadResult.failure(
        reason: NotificationPlatformFailureReason.unsupportedPlatform,
        errorCode: 'notification_platform_unsupported',
      );
    }
    if (!_status.isInitialized) {
      return const PendingNotificationsReadResult.failure(
        reason: NotificationPlatformFailureReason.notInitialized,
        errorCode: 'notification_not_initialized',
      );
    }
    try {
      final pending = await _client.pendingNotificationRequests();
      return NotificationPlatformMapper.mapPendingRequests(
        pending,
        _payloadCodec,
      );
    } catch (error) {
      return NotificationPlatformMapper.mapReadException(error);
    }
  }

  @override
  Future<NotificationPlatformOpResult> scheduleDesiredNotification(
    DesiredNotification notification,
  ) async {
    final id = notification.notificationId;
    final preconditionError = NotificationPlatformMapper.checkOpPreconditions(
      notificationId: id,
      isAndroidSupported: _isAndroidSupported,
      isInitialized: _status.isInitialized,
    );
    if (preconditionError != null) return preconditionError;

    final channel = NotificationPlatformMapper.findMvpChannel(
      notification.channelId,
    );
    if (channel == null) {
      return NotificationPlatformOpResult.failure(
        notificationId: id,
        reason: NotificationPlatformFailureReason.invalidInput,
        errorCode: 'notification_unknown_channel',
      );
    }

    try {
      final enabled = await _client.areAndroidNotificationsEnabled();
      if (enabled != true) {
        _status = _status.copyWith(
          permissionState: enabled == false
              ? NotificationPermissionState.denied
              : NotificationPermissionState.unknown,
          areNotificationsEnabled: false,
        );
        return NotificationPlatformOpResult.failure(
          notificationId: id,
          reason: NotificationPlatformFailureReason.permissionDenied,
          errorCode: 'notification_permission_denied',
        );
      }

      final location = NotificationPlatformMapper.resolveLocation(
        notification.ianaTimezone,
      );
      if (location == null) {
        return NotificationPlatformOpResult.failure(
          notificationId: id,
          reason: NotificationPlatformFailureReason.invalidTimezone,
          errorCode: 'notification_invalid_timezone',
        );
      }

      final scheduledDate = tz.TZDateTime.fromMillisecondsSinceEpoch(
        location,
        notification.intendedFireAtUtcMillis,
      );
      await _client.zonedScheduleInexactAndroid(
        id: id,
        title: notification.title,
        body: notification.body,
        scheduledDate: scheduledDate,
        androidDetails: NotificationPlatformMapper.buildPrivateAndroidDetails(
          channel,
        ),
        payload: notification.encodedPayload,
      );
      return NotificationPlatformOpResult.success(id);
    } catch (error) {
      return NotificationPlatformMapper.mapOpException(
        notificationId: id,
        error: error,
        platformErrorCode: 'notification_schedule_platform_error',
        unexpectedErrorCode: 'notification_schedule_failed',
      );
    }
  }

  @override
  Future<NotificationPlatformOpResult> cancelNotificationById(
    int notificationId,
  ) async {
    if (!NotificationIdGenerator.isValidPlatformId(notificationId)) {
      return NotificationPlatformOpResult.failure(
        notificationId: notificationId,
        reason: NotificationPlatformFailureReason.invalidInput,
        errorCode: 'notification_invalid_id',
      );
    }
    final preconditionError = NotificationPlatformMapper.checkOpPreconditions(
      notificationId: notificationId,
      isAndroidSupported: _isAndroidSupported,
      isInitialized: _status.isInitialized,
    );
    if (preconditionError != null) return preconditionError;

    try {
      await _client.cancel(notificationId);
      return NotificationPlatformOpResult.success(notificationId);
    } catch (error) {
      return NotificationPlatformMapper.mapOpException(
        notificationId: notificationId,
        error: error,
        platformErrorCode: 'notification_cancel_platform_error',
        unexpectedErrorCode: 'notification_cancel_failed',
      );
    }
  }

  @override
  Future<void> scheduleInexactZoned(NotificationScheduleCommand command) async {
    if (!_isAndroidSupported) return;
    if (!_status.isInitialized) {
      throw StateError(
        'NotificationPlatformAdapter must be initialized before scheduling.',
      );
    }
    assert(
      command.visibility == NotificationLockScreenVisibility.private,
      'MVP requires private lock-screen visibility.',
    );
    final channel =
        NotificationPlatformMapper.findMvpChannel(command.channelId) ??
        AppNotificationChannels.accountabilityReminders;
    final location = tz.getLocation(command.ianaTimezone);
    final scheduledDate = tz.TZDateTime.fromMillisecondsSinceEpoch(
      location,
      command.scheduledAtUtcMillis,
    );
    await _client.zonedScheduleInexactAndroid(
      id: command.id,
      title: command.title,
      body: command.body,
      scheduledDate: scheduledDate,
      androidDetails: NotificationPlatformMapper.buildPrivateAndroidDetails(
        channel,
      ),
      payload: command.payload,
    );
  }

  @override
  Future<void> cancel(int notificationId) async {
    if (!_isAndroidSupported) return;
    await _client.cancel(notificationId);
  }

  @override
  Future<void> cancelAll() async {
    if (!_isAndroidSupported) return;
    await _client.cancelAll();
  }

  @override
  Future<List<int>> getPendingNotificationIds() async {
    if (!_isAndroidSupported) return const <int>[];
    final pending = await _client.pendingNotificationRequests();
    return pending.map((request) => request.id).toList(growable: false);
  }
}
