import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Narrow plugin delegate enabling isolated unit tests for
/// `FlutterLocalNotificationsAdapter` without touching global method channels.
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
  Future<List<PendingNotificationRequest>> pendingNotificationRequests();
}

/// Default `flutter_local_notifications` client implementation (`Phase 6.1–6.2`).
final class DefaultNotificationPluginClient
    implements NotificationPluginClient {
  DefaultNotificationPluginClient([FlutterLocalNotificationsPlugin? plugin])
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
  Future<List<PendingNotificationRequest>> pendingNotificationRequests() =>
      _plugin.pendingNotificationRequests();
}
