import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/features/notifications/data/services/flutter_local_notifications_adapter.dart';
import 'package:resolution_assistant/features/notifications/data/services/notification_permission_service.dart';
import 'package:resolution_assistant/features/notifications/data/services/notification_plugin_client.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_channel_spec.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_platform_status.dart';
import 'package:timezone/timezone.dart' as tz;

final class _FakePluginClient implements NotificationPluginClient {
  int initCalls = 0;
  int permissionRequestCalls = 0;
  int scheduleCalls = 0;
  final List<AndroidNotificationChannel> createdChannels = [];
  bool? initReturn = true;
  bool? notificationsEnabledReturn = false;
  bool? requestPermissionReturn = true;
  Object? errorOnInit;
  Object? errorOnPermission;

  @override
  Future<bool?> initializeAndroid({required String defaultIcon}) async {
    initCalls++;
    if (errorOnInit != null) throw errorOnInit!;
    return initReturn;
  }

  @override
  Future<void> createAndroidChannel(AndroidNotificationChannel channel) async {
    createdChannels.add(channel);
  }

  @override
  Future<bool?> areAndroidNotificationsEnabled() async {
    if (errorOnPermission != null) throw errorOnPermission!;
    return notificationsEnabledReturn;
  }

  @override
  Future<bool?> requestAndroidNotificationsPermission() async {
    permissionRequestCalls++;
    if (errorOnPermission != null) throw errorOnPermission!;
    return requestPermissionReturn;
  }

  @override
  Future<void> zonedScheduleInexactAndroid({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required AndroidNotificationDetails androidDetails,
    String? payload,
  }) async {
    scheduleCalls++;
  }

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<List<PendingNotificationRequest>>
  pendingNotificationRequests() async => const <PendingNotificationRequest>[];
}

void main() {
  group('FlutterLocalNotificationsAdapter & NotificationPermissionService', () {
    test(
      'initializes idempotently, creates MVP channels, and never prompts automatically',
      () async {
        final client = _FakePluginClient()..notificationsEnabledReturn = false;
        final adapter = FlutterLocalNotificationsAdapter(
          client: client,
          platformResolver: () => TargetPlatform.android,
          isWebResolver: () => false,
        );

        final results = await Future.wait([
          adapter.initialize(),
          adapter.initialize(),
        ]);
        final third = await adapter.initialize();

        expect(client.initCalls, 1);
        expect(client.permissionRequestCalls, 0);
        expect(client.scheduleCalls, 0);
        expect(client.createdChannels.map((c) => c.id).toList(), [
          AppNotificationChannels.accountabilityId,
          AppNotificationChannels.resolutionsId,
          AppNotificationChannels.habitsId,
        ]);
        for (final channel in client.createdChannels) {
          expect(channel.importance, Importance.defaultImportance);
        }
        expect(results[0].isPlatformSupported, isTrue);
        expect(results[0].isInitialized, isTrue);
        expect(results[0].channelsInitialized, isTrue);
        expect(results[0].supportsInexactScheduling, isTrue);
        expect(results[0].permissionState, NotificationPermissionState.denied);
        expect(third.isInitialized, isTrue);
      },
    );

    test(
      'requests permission only when explicitly invoked via permission service',
      () async {
        final client = _FakePluginClient()
          ..notificationsEnabledReturn = false
          ..requestPermissionReturn = true;
        final adapter = FlutterLocalNotificationsAdapter(
          client: client,
          platformResolver: () => TargetPlatform.android,
          isWebResolver: () => false,
        );
        final service = NotificationPermissionService(adapter);

        await adapter.initialize();
        expect(
          await service.checkPermissionStatus(),
          NotificationPermissionState.denied,
        );
        expect(await service.areNotificationsEnabled(), isFalse);
        expect(client.permissionRequestCalls, 0);

        final granted = await service.requestPermission();
        expect(granted, NotificationPermissionState.granted);
        expect(client.permissionRequestCalls, 1);

        client.notificationsEnabledReturn = true;
        expect(await service.areNotificationsEnabled(), isTrue);
        final refreshed = await service.refreshStatus();
        expect(refreshed.permissionState, NotificationPermissionState.granted);
      },
    );

    test(
      'handles MissingPluginException, init rejection, and recovers on retry',
      () async {
        final client = _FakePluginClient()
          ..errorOnInit = MissingPluginException('no_channel');
        final adapter = FlutterLocalNotificationsAdapter(
          client: client,
          platformResolver: () => TargetPlatform.android,
          isWebResolver: () => false,
        );

        final missing = await adapter.initialize();
        expect(missing.isInitialized, isFalse);
        expect(missing.errorCode, 'notification_plugin_unavailable');

        client.errorOnInit = null;
        client.initReturn = false;
        final rejected = await adapter.initialize();
        expect(rejected.isInitialized, isFalse);
        expect(rejected.errorCode, 'notification_init_rejected');

        client.initReturn = true;
        client.notificationsEnabledReturn = true;
        final recovered = await adapter.initialize();
        expect(recovered.isInitialized, isTrue);
        expect(recovered.errorCode, isNull);
        expect(recovered.permissionState, NotificationPermissionState.granted);
      },
    );

    test(
      'returns explicit unsupported status on non-Android platforms',
      () async {
        final client = _FakePluginClient();
        final desktopAdapter = FlutterLocalNotificationsAdapter(
          client: client,
          platformResolver: () => TargetPlatform.windows,
          isWebResolver: () => false,
        );
        final webAdapter = FlutterLocalNotificationsAdapter(
          client: client,
          platformResolver: () => TargetPlatform.android,
          isWebResolver: () => true,
        );

        for (final adapter in [desktopAdapter, webAdapter]) {
          final status = await adapter.initialize();
          expect(status.isPlatformSupported, isFalse);
          expect(status.isInitialized, isFalse);
          expect(
            status.permissionState,
            NotificationPermissionState.unsupported,
          );
          expect(
            await adapter.checkPermissionStatus(),
            NotificationPermissionState.unsupported,
          );
          expect(
            await adapter.requestPermission(),
            NotificationPermissionState.unsupported,
          );
          expect(await adapter.areNotificationsEnabled(), isFalse);
        }
        expect(client.initCalls, 0);
        expect(client.permissionRequestCalls, 0);
      },
    );
  });
}
