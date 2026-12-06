import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/notifications/data/services/flutter_local_notifications_adapter.dart';
import 'package:resolution_assistant/features/notifications/data/services/notification_plugin_client.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/desired_notification.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_channel_spec.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_plan_models.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_platform_operation_result.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_platform_status.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_preferences.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_planner.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

final class _FixedClock implements AppClock {
  const _FixedClock(this.utcNow);
  final DateTime utcNow;

  @override
  DateTime nowUtc() => utcNow;

  @override
  LocalDate todayLocal() => LocalDate.fromDateTime(utcNow);

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

final class _ScheduledCall {
  const _ScheduledCall({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledDate,
    required this.androidDetails,
    required this.payload,
  });

  final int id;
  final String title;
  final String body;
  final tz.TZDateTime scheduledDate;
  final AndroidNotificationDetails androidDetails;
  final String? payload;
}

final class _OpsPluginClient implements NotificationPluginClient {
  bool? notificationsEnabledReturn = true;
  final List<_ScheduledCall> scheduledCalls = [];
  final List<int> cancelledIds = [];
  Object? errorOnSchedule;
  Object? errorOnCancel;

  @override
  Future<bool?> initializeAndroid({required String defaultIcon}) async => true;

  @override
  Future<void> createAndroidChannel(AndroidNotificationChannel channel) async {}

  @override
  Future<bool?> areAndroidNotificationsEnabled() async =>
      notificationsEnabledReturn;

  @override
  Future<bool?> requestAndroidNotificationsPermission() async => true;

  @override
  Future<void> zonedScheduleInexactAndroid({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required AndroidNotificationDetails androidDetails,
    String? payload,
  }) async {
    if (errorOnSchedule != null) throw errorOnSchedule!;
    scheduledCalls.add(
      _ScheduledCall(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        androidDetails: androidDetails,
        payload: payload,
      ),
    );
  }

  @override
  Future<void> cancel(int id) async {
    if (errorOnCancel != null) throw errorOnCancel!;
    cancelledIds.add(id);
  }

  @override
  Future<void> cancelAll() async {}

  @override
  Future<List<PendingNotificationRequest>>
  pendingNotificationRequests() async => const <PendingNotificationRequest>[];
}

void main() {
  setUpAll(() {
    if (tz.timeZoneDatabase.locations.isEmpty) {
      tz_data.initializeTimeZones();
    }
  });

  DesiredNotification buildDesired() {
    final planner = NotificationPlanner(
      clock: _FixedClock(DateTime.utc(2026, 12, 8, 6)),
    );
    return planner
        .plan(
          candidates: const [
            ResolutionReminderPlanCandidate(
              resolutionId: 'secret-mortgage-res',
              scheduleId: 'sched-1',
              occurrenceDate: LocalDate(2026, 12, 9),
              preferredTimeMinutes: 9 * 60,
              ianaTimezone: 'Asia/Kolkata',
              isResolutionActive: true,
              remindersEnabled: true,
            ),
          ],
          preferences: const NotificationPreferences(
            notificationsEnabled: true,
          ),
        )
        .desiredNotifications
        .single;
  }

  Future<FlutterLocalNotificationsAdapter> initAdapter(
    _OpsPluginClient client, {
    TargetPlatform platform = TargetPlatform.android,
  }) async {
    final adapter = FlutterLocalNotificationsAdapter(
      client: client,
      platformResolver: () => platform,
      isWebResolver: () => false,
    );
    await adapter.initialize();
    return adapter;
  }

  group('FlutterLocalNotificationsAdapter schedule & cancel operations', () {
    test(
      'schedules desired notification with private visibility, MVP channel, and generic copy',
      () async {
        final desired = buildDesired();
        final client = _OpsPluginClient();
        final adapter = await initAdapter(client);

        final result = await adapter.scheduleDesiredNotification(desired);

        expect(result.isSuccess, isTrue);
        expect(result.notificationId, desired.notificationId);
        expect(client.scheduledCalls, hasLength(1));

        final call = client.scheduledCalls.single;
        expect(call.id, desired.notificationId);
        expect(call.title, desired.title);
        expect(call.body, desired.body);
        expect(call.payload, desired.encodedPayload);
        expect(call.scheduledDate.location.name, 'Asia/Kolkata');
        expect(
          call.scheduledDate.millisecondsSinceEpoch,
          desired.intendedFireAtUtcMillis,
        );
        expect(
          call.androidDetails.channelId,
          AppNotificationChannels.resolutionsId,
        );
        expect(call.androidDetails.visibility, NotificationVisibility.private);
      },
    );

    test(
      'fails scheduling when OS permission is revoked and updates status',
      () async {
        final desired = buildDesired();
        final client = _OpsPluginClient()..notificationsEnabledReturn = true;
        final adapter = await initAdapter(client);

        client.notificationsEnabledReturn = false;
        final result = await adapter.scheduleDesiredNotification(desired);

        expect(result.isSuccess, isFalse);
        expect(
          result.failureReason,
          NotificationPlatformFailureReason.permissionDenied,
        );
        expect(result.errorCode, 'notification_permission_denied');
        expect(client.scheduledCalls, isEmpty);
        expect(
          adapter.currentStatus.permissionState,
          NotificationPermissionState.denied,
        );
        expect(adapter.currentStatus.areNotificationsEnabled, isFalse);
      },
    );

    test(
      'cancels notification by exact ID even when OS permission is revoked',
      () async {
        final desired = buildDesired();
        final client = _OpsPluginClient()..notificationsEnabledReturn = false;
        final adapter = await initAdapter(client);

        final result = await adapter.cancelNotificationById(
          desired.notificationId,
        );

        expect(result.isSuccess, isTrue);
        expect(result.notificationId, desired.notificationId);
        expect(client.cancelledIds, [desired.notificationId]);
      },
    );

    test(
      'maps scheduling and cancellation failures to privacy-safe codes',
      () async {
        final desired = buildDesired();
        final client = _OpsPluginClient();
        final uninitialized = FlutterLocalNotificationsAdapter(
          client: client,
          platformResolver: () => TargetPlatform.android,
          isWebResolver: () => false,
        );
        expect(
          (await uninitialized.scheduleDesiredNotification(
            desired,
          )).failureReason,
          NotificationPlatformFailureReason.notInitialized,
        );
        expect(
          (await uninitialized.cancelNotificationById(10)).failureReason,
          NotificationPlatformFailureReason.notInitialized,
        );

        final adapter = await initAdapter(client);
        expect(
          (await adapter.cancelNotificationById(0)).failureReason,
          NotificationPlatformFailureReason.invalidInput,
        );

        client.errorOnSchedule = PlatformException(
          code: 'ERR',
          message: 'Secret Habit Title leaked here',
        );
        final schedFailure = await adapter.scheduleDesiredNotification(desired);
        expect(schedFailure.isSuccess, isFalse);
        expect(
          schedFailure.failureReason,
          NotificationPlatformFailureReason.platformError,
        );
        expect(schedFailure.errorCode, 'notification_schedule_platform_error');
        expect(schedFailure.errorCode!.contains('Secret'), isFalse);

        client.errorOnSchedule = ArgumentError('must be in the future');
        expect(
          (await adapter.scheduleDesiredNotification(desired)).failureReason,
          NotificationPlatformFailureReason.invalidScheduleTime,
        );

        client.errorOnSchedule = MissingPluginException('missing');
        expect(
          (await adapter.scheduleDesiredNotification(desired)).failureReason,
          NotificationPlatformFailureReason.pluginUnavailable,
        );

        client.errorOnCancel = PlatformException(
          code: 'CANCEL_ERR',
          message: 'Secret Resolution Title leaked here',
        );
        final cancelFailure = await adapter.cancelNotificationById(
          desired.notificationId,
        );
        expect(cancelFailure.isSuccess, isFalse);
        expect(cancelFailure.errorCode, 'notification_cancel_platform_error');
        expect(cancelFailure.errorCode!.contains('Secret'), isFalse);

        client.errorOnCancel = MissingPluginException('missing');
        expect(
          (await adapter.cancelNotificationById(
            desired.notificationId,
          )).failureReason,
          NotificationPlatformFailureReason.pluginUnavailable,
        );

        final desktop = await initAdapter(
          _OpsPluginClient(),
          platform: TargetPlatform.windows,
        );
        expect(
          (await desktop.scheduleDesiredNotification(desired)).failureReason,
          NotificationPlatformFailureReason.unsupportedPlatform,
        );
      },
    );
  });
}
