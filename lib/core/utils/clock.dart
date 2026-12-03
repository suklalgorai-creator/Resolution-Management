import 'local_date.dart';
import 'timezone_service.dart';

/// Injectable time and IANA timezone provider so date-based calculations remain
/// deterministic in tests (`BR-16`, `Decision 5`).
abstract interface class AppClock {
  DateTime nowUtc();
  LocalDate todayLocal();
  String currentTimezoneName();
}

/// Default production clock backed by system time and an updated IANA timezone
/// identifier (never using `DateTime.now().timeZoneName`).
final class SystemAppClock implements AppClock {
  SystemAppClock({String initialTimezone = 'UTC'})
    : _cachedIanaTimezone =
          FlutterTimezoneService.isPlausibleIanaIdentifier(initialTimezone)
          ? initialTimezone
          : 'UTC';

  String _cachedIanaTimezone;

  void updateIanaTimezone(String ianaTimezone) {
    if (FlutterTimezoneService.isPlausibleIanaIdentifier(ianaTimezone)) {
      _cachedIanaTimezone = ianaTimezone.trim();
    }
  }

  @override
  DateTime nowUtc() => DateTime.now().toUtc();

  @override
  LocalDate todayLocal() => LocalDate.fromDateTime(DateTime.now());

  @override
  String currentTimezoneName() => _cachedIanaTimezone;
}
