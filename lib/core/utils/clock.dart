import 'local_date.dart';
import 'timezone_service.dart';

/// Injectable time and IANA timezone provider so date-based calculations remain
/// deterministic in tests (`BR-16`, `Decision 5`).
abstract interface class AppClock {
  DateTime nowUtc();
  LocalDate todayLocal();
  String currentTimezoneName();
}

/// Default production clock backed by UTC instant time and a resolved IANA
/// timezone identifier (never using `DateTime.now().timeZoneName`).
///
/// While unresolved or running under deterministic `'UTC'` fallback, [todayLocal]
/// aligns with UTC calendar dates (`nowUtc()`) instead of mixing `'UTC'` with an
/// inconsistent OS-local wall clock date.
final class SystemAppClock implements AppClock {
  SystemAppClock({
    String? initialTimezone,
    bool initialIsFallback = false,
    DateTime Function()? nowUtcBuilder,
    LocalDate Function()? localDateBuilder,
  }) : _nowUtcBuilder = nowUtcBuilder,
       _localDateBuilder = localDateBuilder {
    if (initialTimezone == null) {
      _cachedIanaTimezone = 'UTC';
      _hasResolvedTimezone = false;
      _isUsingFallbackTimezone = true;
    } else {
      final valid = FlutterTimezoneService.isPlausibleIanaIdentifier(
        initialTimezone,
      );
      _cachedIanaTimezone = valid ? initialTimezone.trim() : 'UTC';
      _hasResolvedTimezone = true;
      _isUsingFallbackTimezone = initialIsFallback || !valid;
    }
  }

  final DateTime Function()? _nowUtcBuilder;
  final LocalDate Function()? _localDateBuilder;

  late String _cachedIanaTimezone;
  late bool _hasResolvedTimezone;
  late bool _isUsingFallbackTimezone;

  bool get hasResolvedTimezone => _hasResolvedTimezone;
  bool get isUsingFallbackTimezone => _isUsingFallbackTimezone;

  /// Updates the cached IANA timezone from a [TimezoneResolutionResult] or raw
  /// identifier. Returns `true` if either the zone ID or fallback status changed.
  bool updateIanaTimezone(String ianaTimezone, {bool isFallback = false}) {
    final valid = FlutterTimezoneService.isPlausibleIanaIdentifier(
      ianaTimezone,
    );
    if (!valid) {
      return false;
    }
    final normalized = ianaTimezone.trim();
    final nextFallback = isFallback;
    final changed =
        !_hasResolvedTimezone ||
        _cachedIanaTimezone != normalized ||
        _isUsingFallbackTimezone != nextFallback;
    _cachedIanaTimezone = normalized;
    _hasResolvedTimezone = true;
    _isUsingFallbackTimezone = nextFallback;
    return changed;
  }

  bool applyResolution(TimezoneResolutionResult result) {
    final valid = FlutterTimezoneService.isPlausibleIanaIdentifier(
      result.ianaTimezone,
    );
    if (!valid) {
      final changed =
          !_hasResolvedTimezone ||
          _cachedIanaTimezone != 'UTC' ||
          !_isUsingFallbackTimezone;
      _cachedIanaTimezone = 'UTC';
      _hasResolvedTimezone = true;
      _isUsingFallbackTimezone = true;
      return changed;
    }
    return updateIanaTimezone(
      result.ianaTimezone,
      isFallback: result.isFallback,
    );
  }

  @override
  DateTime nowUtc() => (_nowUtcBuilder?.call() ?? DateTime.now()).toUtc();

  @override
  LocalDate todayLocal() {
    if (_localDateBuilder != null) {
      return _localDateBuilder();
    }
    if (!_hasResolvedTimezone || _isUsingFallbackTimezone) {
      return LocalDate.fromDateTime(nowUtc());
    }
    return LocalDate.fromDateTime(DateTime.now());
  }

  @override
  String currentTimezoneName() => _cachedIanaTimezone;
}
