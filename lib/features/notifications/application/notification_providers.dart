import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/preferences/app_preferences.dart';
import '../../resolutions/presentation/providers/resolution_providers.dart';
import '../data/services/flutter_local_notifications_adapter.dart';
import '../data/services/notification_permission_service.dart';
import '../data/services/notification_timezone_initializer.dart';
import '../domain/entities/notification_preferences.dart';
import '../domain/ports/notification_platform_adapter.dart';
import 'notification_initializer.dart';

final notificationTimezoneInitializerProvider =
    Provider<NotificationTimezoneInitializer>(
      (ref) => NotificationTimezoneInitializer(
        timezoneService: ref.watch(appTimezoneServiceProvider),
        clock: ref.watch(systemAppClockProvider),
      ),
    );

final notificationPlatformAdapterProvider =
    Provider<NotificationPlatformAdapter>(
      (ref) => FlutterLocalNotificationsAdapter(),
    );

final notificationPermissionServiceProvider =
    Provider<NotificationPermissionService>(
      (ref) => NotificationPermissionService(
        ref.watch(notificationPlatformAdapterProvider),
      ),
    );

final class NotificationInitStateNotifier
    extends Notifier<NotificationInitResult> {
  @override
  NotificationInitResult build() => const NotificationInitResult.idle();

  void setResult(NotificationInitResult result) {
    state = result;
  }
}

final notificationInitStateProvider =
    NotifierProvider<NotificationInitStateNotifier, NotificationInitResult>(
      NotificationInitStateNotifier.new,
    );

final notificationInitializerProvider = Provider<NotificationInitializer>((
  ref,
) {
  return NotificationInitializer(
    timezoneInitializer: ref.watch(notificationTimezoneInitializerProvider),
    platformAdapter: ref.watch(notificationPlatformAdapterProvider),
    onStateChanged: (result) {
      if (ref.mounted) {
        ref.read(notificationInitStateProvider.notifier).setResult(result);
      }
    },
  );
});

/// Single-source Riverpod provider for durable [NotificationPreferences].
final class NotificationPreferencesNotifier
    extends Notifier<NotificationPreferences> {
  @override
  NotificationPreferences build() =>
      ref.watch(appPreferencesStoreProvider).getNotificationPreferences();

  Future<void> updatePreferences(NotificationPreferences next) async {
    next.validateOrThrow();
    await ref
        .read(appPreferencesStoreProvider)
        .setNotificationPreferences(next);
    if (ref.mounted) {
      state = next;
    }
  }
}

final notificationPreferencesProvider =
    NotifierProvider<NotificationPreferencesNotifier, NotificationPreferences>(
      NotificationPreferencesNotifier.new,
    );
