import 'package:flutter/services.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

/// Resolves the device's IANA timezone identifier (`Decision 5`, `BR-16`)
/// without relying on `DateTime.now().timeZoneName` abbreviations.
abstract interface class AppTimezoneService {
  Future<String> getLocalIanaTimezone();
}

final class FlutterTimezoneService implements AppTimezoneService {
  const FlutterTimezoneService({this.fallbackTimezone = 'UTC'});

  final String fallbackTimezone;

  static bool isPlausibleIanaIdentifier(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    // Standard IANA IDs are either 'UTC', 'Etc/...', or 'Region/City'.
    return trimmed == 'UTC' || trimmed.contains('/');
  }

  @override
  Future<String> getLocalIanaTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      final id = info.identifier.trim();
      if (isPlausibleIanaIdentifier(id)) {
        return id;
      }
      return fallbackTimezone;
    } on MissingPluginException {
      return fallbackTimezone;
    } on PlatformException {
      return fallbackTimezone;
    } catch (_) {
      return fallbackTimezone;
    }
  }
}
