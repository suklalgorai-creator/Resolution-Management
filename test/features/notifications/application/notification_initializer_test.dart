import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/app/app.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/preferences/app_preferences.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/timezone_service.dart';
import 'package:resolution_assistant/features/notifications/application/notification_providers.dart';
import 'package:resolution_assistant/features/notifications/data/services/notification_timezone_initializer.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/desired_notification.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_channel_spec.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_platform_operation_result.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_platform_status.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/pending_notification_descriptor.dart';
import 'package:resolution_assistant/features/notifications/domain/ports/notification_platform_adapter.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

final class _FakeAdapter implements NotificationPlatformAdapter {
  int initializeCalls = 0;
  int requestPermissionCalls = 0;
  int scheduleCalls = 0;
  bool shouldFail = false;

  NotificationPlatformStatus _status =
      const NotificationPlatformStatus.uninitialized();

  @override
  NotificationPlatformStatus get currentStatus => _status;

  @override
  Future<NotificationPlatformStatus> initialize() async {
    initializeCalls++;
    if (shouldFail) {
      _status = const NotificationPlatformStatus(
        isPlatformSupported: true,
        isInitialized: false,
        permissionState: NotificationPermissionState.unknown,
        areNotificationsEnabled: false,
        channelsInitialized: false,
        errorCode: 'simulated_init_error',
      );
      return _status;
    }
    _status = const NotificationPlatformStatus(
      isPlatformSupported: true,
      isInitialized: true,
      permissionState: NotificationPermissionState.denied,
      areNotificationsEnabled: false,
      channelsInitialized: true,
      supportsInexactScheduling: true,
    );
    return _status;
  }

  @override
  Future<void> initializeChannels(
    List<NotificationChannelSpec> channels,
  ) async {}

  @override
  Future<NotificationPermissionState> checkPermissionStatus() async =>
      _status.permissionState;

  @override
  Future<NotificationPermissionState> requestPermission() async {
    requestPermissionCalls++;
    return NotificationPermissionState.granted;
  }

  @override
  Future<bool> areNotificationsEnabled() async =>
      _status.areNotificationsEnabled;

  @override
  Future<NotificationPlatformStatus> refreshStatus() async => _status;

  @override
  Future<PendingNotificationsReadResult>
  getPendingNotificationDescriptors() async =>
      PendingNotificationsReadResult.success(
        const <PendingNotificationDescriptor>[],
      );

  @override
  Future<NotificationPlatformOpResult> scheduleDesiredNotification(
    DesiredNotification notification,
  ) async {
    scheduleCalls++;
    return NotificationPlatformOpResult.success(notification.notificationId);
  }

  @override
  Future<NotificationPlatformOpResult> cancelNotificationById(
    int notificationId,
  ) async => NotificationPlatformOpResult.success(notificationId);

  @override
  Future<void> scheduleInexactZoned(NotificationScheduleCommand command) async {
    scheduleCalls++;
  }

  @override
  Future<void> cancel(int notificationId) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<List<int>> getPendingNotificationIds() async => const <int>[];
}

final class _StaticTimezoneService implements AppTimezoneService {
  const _StaticTimezoneService(this.zone);
  final String zone;

  @override
  Future<String> getLocalIanaTimezone() async => zone;

  @override
  Future<TimezoneResolutionResult> resolveLocalIanaTimezone() async =>
      TimezoneResolutionResult(ianaTimezone: zone, isFallback: false);
}

void main() {
  setUpAll(() {
    if (tz.timeZoneDatabase.locations.isEmpty) {
      tz_data.initializeTimeZones();
    }
  });

  group('NotificationInitializer & App startup integration', () {
    test(
      'initializes idempotently without requesting permissions or scheduling reminders',
      () async {
        final fakeAdapter = _FakeAdapter();
        final prefs = InMemoryAppPreferencesStore();
        final container = ProviderContainer(
          overrides: [
            appPreferencesStoreProvider.overrideWithValue(prefs),
            appTimezoneServiceProvider.overrideWithValue(
              const _StaticTimezoneService('Asia/Kolkata'),
            ),
            notificationPlatformAdapterProvider.overrideWithValue(fakeAdapter),
          ],
        );
        addTearDown(container.dispose);

        final first = await container
            .read(notificationInitializerProvider)
            .initializeIfNeeded();
        final second = await container
            .read(notificationInitializerProvider)
            .initializeIfNeeded();

        expect(first.isReady, isTrue);
        expect(first.hasError, isFalse);
        expect(first.timezoneResult?.resolvedTimezone, 'Asia/Kolkata');
        expect(second.isReady, isTrue);
        expect(fakeAdapter.initializeCalls, 1);
        expect(fakeAdapter.requestPermissionCalls, 0);
        expect(fakeAdapter.scheduleCalls, 0);
        expect(
          prefs.getNotificationPreferences().notificationsEnabled,
          isFalse,
        );
        expect(container.read(notificationInitStateProvider).isReady, isTrue);
      },
    );

    testWidgets(
      'startup failure does not crash app or block /today, and retries cleanly later',
      (tester) async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);

        final fakeAdapter = _FakeAdapter()..shouldFail = true;
        final prefs = InMemoryAppPreferencesStore(
          initialOnboardingCompleted: true,
        );
        final clock = SystemAppClock(initialTimezone: 'Asia/Kolkata');

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            appPreferencesStoreProvider.overrideWithValue(prefs),
            appTimezoneServiceProvider.overrideWithValue(
              const _StaticTimezoneService('Asia/Kolkata'),
            ),
            systemAppClockProvider.overrideWithValue(clock),
            notificationPlatformAdapterProvider.overrideWithValue(fakeAdapter),
            notificationTimezoneInitializerProvider.overrideWithValue(
              NotificationTimezoneInitializer(
                timezoneService: const _StaticTimezoneService('Asia/Kolkata'),
                clock: clock,
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const ResolutionAssistantApp(),
          ),
        );
        await tester.pumpAndSettle();

        // /today rendered cleanly despite simulated notification init error.
        expect(find.text('Today'), findsWidgets);
        final failedState = container.read(notificationInitStateProvider);
        expect(failedState.attempted, isTrue);
        expect(failedState.hasError, isTrue);
        expect(failedState.errorCode, 'simulated_init_error');
        expect(fakeAdapter.requestPermissionCalls, 0);
        expect(fakeAdapter.scheduleCalls, 0);

        // Retrying after fault clears recovers cleanly.
        fakeAdapter.shouldFail = false;
        final recovered = await container
            .read(notificationInitializerProvider)
            .initializeIfNeeded();
        expect(recovered.isReady, isTrue);
        expect(recovered.hasError, isFalse);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );
  });
}
