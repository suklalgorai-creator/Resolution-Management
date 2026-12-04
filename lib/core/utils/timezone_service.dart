import 'package:flutter/services.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

/// Structured timezone resolution result distinguishing a genuine device IANA
/// zone from a deterministic fallback (`UTC`).
final class TimezoneResolutionResult {
  const TimezoneResolutionResult({
    required this.ianaTimezone,
    required this.isFallback,
  });

  final String ianaTimezone;
  final bool isFallback;
}

/// Resolves the device's IANA timezone identifier (`Decision 5`, `BR-16`)
/// without relying on `DateTime.now().timeZoneName` abbreviations.
abstract interface class AppTimezoneService {
  Future<String> getLocalIanaTimezone();

  Future<TimezoneResolutionResult> resolveLocalIanaTimezone() async {
    final id = await getLocalIanaTimezone();
    return TimezoneResolutionResult(
      ianaTimezone: id,
      isFallback: !FlutterTimezoneService.isPlausibleIanaIdentifier(id),
    );
  }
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
    final result = await resolveLocalIanaTimezone();
    return result.ianaTimezone;
  }

  @override
  Future<TimezoneResolutionResult> resolveLocalIanaTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      final id = info.identifier.trim();
      if (isPlausibleIanaIdentifier(id)) {
        return TimezoneResolutionResult(ianaTimezone: id, isFallback: false);
      }
      return TimezoneResolutionResult(
        ianaTimezone: fallbackTimezone,
        isFallback: true,
      );
    } on MissingPluginException {
      return TimezoneResolutionResult(
        ianaTimezone: fallbackTimezone,
        isFallback: true,
      );
    } on PlatformException {
      return TimezoneResolutionResult(
        ianaTimezone: fallbackTimezone,
        isFallback: true,
      );
    } catch (_) {
      return TimezoneResolutionResult(
        ianaTimezone: fallbackTimezone,
        isFallback: true,
      );
    }
  }
}
