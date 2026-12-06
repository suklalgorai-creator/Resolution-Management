import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/notifications/data/services/flutter_local_notifications_adapter.dart';
import 'package:resolution_assistant/features/notifications/data/services/notification_plugin_client.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/desired_notification.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_plan_models.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_platform_operation_result.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_preferences.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/pending_notification_descriptor.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_payload_codec.dart';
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

final class _PendingPluginClient implements NotificationPluginClient {
  List<PendingNotificationRequest> pendingReturn = const [];
  final List<int> cancelledIds = [];
  Object? errorOnPending;

  @override
  Future<bool?> initializeAndroid({required String defaultIcon}) async => true;

  @override
  Future<void> createAndroidChannel(AndroidNotificationChannel channel) async {}

  @override
  Future<bool?> areAndroidNotificationsEnabled() async => true;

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
  }) async {}

  @override
  Future<void> cancel(int id) async => cancelledIds.add(id);

  @override
  Future<void> cancelAll() async {}

  @override
  Future<List<PendingNotificationRequest>> pendingNotificationRequests() async {
    if (errorOnPending != null) throw errorOnPending!;
    return pendingReturn;
  }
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
              resolutionId: 'secret-res',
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
    _PendingPluginClient client, {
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

  group('FlutterLocalNotificationsAdapter pending inspection', () {
    test(
      'maps owned requests and preserves unknown, foreign, and malformed requests',
      () async {
        final desired = buildDesired();
        final ownedMap =
            jsonDecode(desired.encodedPayload) as Map<String, dynamic>;
        final client = _PendingPluginClient()
          ..pendingReturn = [
            PendingNotificationRequest(
              desired.notificationId,
              desired.title,
              desired.body,
              desired.encodedPayload,
            ),
            PendingNotificationRequest(
              1002,
              'Future',
              'Body',
              jsonEncode(Map<String, dynamic>.from(ownedMap)..['version'] = 2),
            ),
            const PendingNotificationRequest(
              1003,
              'Broken',
              'Body',
              '{invalid',
            ),
            PendingNotificationRequest(
              1004,
              'Foreign',
              'Body',
              jsonEncode(
                Map<String, dynamic>.from(ownedMap)..['owner'] = 'other_app',
              ),
            ),
            const PendingNotificationRequest(1005, 'Legacy', 'Body', null),
          ];
        final adapter = await initAdapter(client);

        final result = await adapter.getPendingNotificationDescriptors();

        expect(result.isSuccess, isTrue);
        expect(result.hasDuplicateIds, isFalse);
        expect(result.descriptors, hasLength(5));
        expect(client.cancelledIds, isEmpty);

        expect(result.descriptors[0].isOwned, isTrue);
        expect(result.descriptors[0].notificationId, desired.notificationId);
        expect(result.descriptors[0].fingerprint, desired.fingerprint);
        expect(
          result.descriptors[1].ownership,
          PendingNotificationOwnership.unsupportedVersion,
        );
        expect(
          result.descriptors[2].ownership,
          PendingNotificationOwnership.malformedOrUnrelated,
        );
        expect(
          result.descriptors[2].payloadValidationStatus,
          NotificationPayloadParseStatus.malformedJson,
        );
        expect(
          result.descriptors[3].ownership,
          PendingNotificationOwnership.foreignOwner,
        );
        expect(
          result.descriptors[4].ownership,
          PendingNotificationOwnership.malformedOrUnrelated,
        );
      },
    );

    test(
      'flags duplicate pending IDs returned by plugin without crashing',
      () async {
        final desired = buildDesired();
        final client = _PendingPluginClient()
          ..pendingReturn = [
            PendingNotificationRequest(
              desired.notificationId,
              desired.title,
              desired.body,
              desired.encodedPayload,
            ),
            PendingNotificationRequest(
              desired.notificationId,
              desired.title,
              desired.body,
              desired.encodedPayload,
            ),
          ];
        final adapter = await initAdapter(client);

        final result = await adapter.getPendingNotificationDescriptors();
        expect(result.isSuccess, isTrue);
        expect(result.hasDuplicateIds, isTrue);
        expect(result.descriptors, hasLength(2));
      },
    );

    test(
      'reports uninitialized, unsupported, missing plugin, and platform read failures safely',
      () async {
        final client = _PendingPluginClient();
        final uninitialized = FlutterLocalNotificationsAdapter(
          client: client,
          platformResolver: () => TargetPlatform.android,
          isWebResolver: () => false,
        );
        expect(
          (await uninitialized.getPendingNotificationDescriptors())
              .failureReason,
          NotificationPlatformFailureReason.notInitialized,
        );

        final desktop = await initAdapter(
          client,
          platform: TargetPlatform.windows,
        );
        expect(
          (await desktop.getPendingNotificationDescriptors()).failureReason,
          NotificationPlatformFailureReason.unsupportedPlatform,
        );

        final adapter = await initAdapter(client);
        client.errorOnPending = MissingPluginException('missing');
        expect(
          (await adapter.getPendingNotificationDescriptors()).failureReason,
          NotificationPlatformFailureReason.pluginUnavailable,
        );

        client.errorOnPending = PlatformException(
          code: 'ERR',
          message: 'Secret Mortgage Resolution Title leaked here',
        );
        final readFailure = await adapter.getPendingNotificationDescriptors();
        expect(readFailure.isSuccess, isFalse);
        expect(
          readFailure.failureReason,
          NotificationPlatformFailureReason.platformError,
        );
        expect(
          readFailure.errorCode,
          'notification_pending_read_platform_error',
        );
        expect(readFailure.errorCode!.contains('Secret'), isFalse);
      },
    );
  });
}
