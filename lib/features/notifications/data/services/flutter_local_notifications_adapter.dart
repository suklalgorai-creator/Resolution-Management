import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/notification_channel_spec.dart';
import '../../domain/entities/notification_platform_status.dart';
import '../../domain/entities/notification_preferences.dart';
import '../../domain/ports/notification_platform_adapter.dart';

/// Narrow plugin delegate enabling isolated unit tests for
/// [FlutterLocalNotificationsAdapter] without touching global method channels.
@visibleForTesting
abstract interface class NotificationPluginClient {
  Future<bool?> initializeAndroid({required String defaultIcon});
  Future<void> createAndroidChannel(AndroidNotificationChannel channel);
  Future<bool?> areAndroidNotificationsEnabled();
  Future<bool?> requestAndroidNotificationsPermission();
  Future<void> zonedScheduleInexactAndroid({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required AndroidNotificationDetails androidDetails,
    String? payload,
  });
  Future<void> cancel(int id);
  Future<void> cancelAll();
  Future<List<int>> pendingNotificationIds();
}

final class _DefaultPluginClient implements NotificationPluginClient {
  _DefaultPluginClient([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool?> initializeAndroid({required String defaultIcon}) =>
      _plugin.initialize(
        settings: InitializationSettings(
          android: AndroidInitializationSettings(defaultIcon),
        ),
      );

  @override
  Future<void> createAndroidChannel(AndroidNotificationChannel channel) async {
    await _android?.createNotificationChannel(channel);
  }

  @override
  Future<bool?> areAndroidNotificationsEnabled() async =>
      _android?.areNotificationsEnabled();

  @override
  Future<bool?> requestAndroidNotificationsPermission() async =>
      _android?.requestNotificationsPermission();

  @override
  Future<void> zonedScheduleInexactAndroid({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required AndroidNotificationDetails androidDetails,
    String? payload,
  }) {
    return _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload,
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  @override
  Future<List<int>> pendingNotificationIds() async {
    final pending = await _plugin.pendingNotificationRequests();
    return pending.map((request) => request.id).toList(growable: false);
  }
}

/// Android-first implementation of [NotificationPlatformAdapter] backed by
/// `flutter_local_notifications` (`Phase 6.1`).
final class FlutterLocalNotificationsAdapter
    implements NotificationPlatformAdapter {
  FlutterLocalNotificationsAdapter({
    @visibleForTesting NotificationPluginClient? client,
    @visibleForTesting TargetPlatform Function()? platformResolver,
    @visibleForTesting bool Function()? isWebResolver,
  }) : _client = client ?? _DefaultPluginClient(),
       _platformResolver = platformResolver ?? _defaultPlatform,
       _isWebResolver = isWebResolver ?? _defaultIsWeb;

  static const String defaultAndroidIcon = '@mipmap/ic_launcher';

  final NotificationPluginClient _client;
  final TargetPlatform Function() _platformResolver;
  final bool Function() _isWebResolver;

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
        AndroidNotificationChannel(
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
        ),
      );
    }
  }

  @override
  Future<bool> areNotificationsEnabled() async {
    if (!_isAndroidSupported) return false;
    try {
      return await _client.areAndroidNotificationsEnabled() ?? false;
    } on MissingPluginException {
      return false;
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
    } on MissingPluginException {
      return NotificationPermissionState.unknown;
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
    } on MissingPluginException {
      return NotificationPermissionState.unknown;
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

    final channel = AppNotificationChannels.mvpChannels.firstWhere(
      (c) => c.id == command.channelId,
      orElse: () => AppNotificationChannels.accountabilityReminders,
    );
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
      androidDetails: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        visibility: NotificationVisibility.private,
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
    return _client.pendingNotificationIds();
  }
}
