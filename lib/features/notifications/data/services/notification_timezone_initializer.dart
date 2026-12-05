import 'package:flutter/foundation.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/utils/clock.dart';
import '../../../../core/utils/timezone_service.dart';

/// Structured result of loading tzdb and resolving the device's IANA zone.
@immutable
final class TimezoneInitResult {
  const TimezoneInitResult({
    required this.isDatabaseInitialized,
    required this.resolvedTimezone,
    required this.isFallback,
    required this.isLocationMapped,
    this.errorCode,
  });

  const TimezoneInitResult.uninitialized()
    : isDatabaseInitialized = false,
      resolvedTimezone = 'UTC',
      isFallback = true,
      isLocationMapped = false,
      errorCode = null;

  final bool isDatabaseInitialized;
  final String resolvedTimezone;
  final bool isFallback;
  final bool isLocationMapped;
  final String? errorCode;
}

/// Initializes the `timezone` database and maps the device's IANA identifier
/// without silently masking timezone-resolution failures (`Phase 6.1`).
final class NotificationTimezoneInitializer {
  NotificationTimezoneInitializer({
    required AppTimezoneService timezoneService,
    SystemAppClock? clock,
    bool Function()? isDatabaseInitialized,
    void Function()? initializeDatabase,
    tz.Location Function(String locationName)? getLocation,
    void Function(tz.Location location)? setLocalLocation,
  }) : _timezoneService = timezoneService,
       _clock = clock,
       _isDatabaseInitialized =
           isDatabaseInitialized ?? _defaultIsDatabaseInitialized,
       _initializeDatabase = initializeDatabase ?? tz_data.initializeTimeZones,
       _getLocation = getLocation ?? tz.getLocation,
       _setLocalLocation = setLocalLocation ?? tz.setLocalLocation;

  final AppTimezoneService _timezoneService;
  final SystemAppClock? _clock;
  final bool Function() _isDatabaseInitialized;
  final void Function() _initializeDatabase;
  final tz.Location Function(String locationName) _getLocation;
  final void Function(tz.Location location) _setLocalLocation;

  TimezoneInitResult _currentState = const TimezoneInitResult.uninitialized();
  Future<TimezoneInitResult>? _inFlight;
  bool _hasCompletedSuccess = false;

  TimezoneInitResult get currentState => _currentState;

  static bool _defaultIsDatabaseInitialized() =>
      tz.timeZoneDatabase.locations.isNotEmpty;

  /// Idempotently loads tzdb, resolves the local IANA zone via
  /// `flutter_timezone`, and configures `tz.local`.
  Future<TimezoneInitResult> initialize() {
    if (_hasCompletedSuccess) {
      return Future<TimezoneInitResult>.value(_currentState);
    }
    final pending = _inFlight;
    if (pending != null) {
      return pending;
    }
    late final Future<TimezoneInitResult> future;
    future = _runInitialize().whenComplete(() {
      if (identical(_inFlight, future)) {
        _inFlight = null;
      }
    });
    _inFlight = future;
    return future;
  }

  Future<TimezoneInitResult> _runInitialize() async {
    try {
      if (!_isDatabaseInitialized()) {
        _initializeDatabase();
      }
    } catch (_) {
      final failed = TimezoneInitResult(
        isDatabaseInitialized: false,
        resolvedTimezone: _clock?.currentTimezoneName() ?? 'UTC',
        isFallback: true,
        isLocationMapped: false,
        errorCode: 'timezone_db_init_failed',
      );
      _currentState = failed;
      return failed;
    }

    TimezoneResolutionResult tzResolution;
    try {
      tzResolution = await _timezoneService.resolveLocalIanaTimezone();
    } catch (_) {
      tzResolution = const TimezoneResolutionResult(
        ianaTimezone: 'UTC',
        isFallback: true,
      );
    }

    final candidate = tzResolution.ianaTimezone.trim();
    final plausible =
        !tzResolution.isFallback &&
        FlutterTimezoneService.isPlausibleIanaIdentifier(candidate);

    if (!plausible) {
      return _applyFallbackLocation(errorCode: 'timezone_fallback_used');
    }

    try {
      final location = _getLocation(candidate);
      _setLocalLocation(location);
      _clock?.applyResolution(
        TimezoneResolutionResult(ianaTimezone: candidate, isFallback: false),
      );
      final ok = TimezoneInitResult(
        isDatabaseInitialized: true,
        resolvedTimezone: candidate,
        isFallback: false,
        isLocationMapped: true,
      );
      _currentState = ok;
      _hasCompletedSuccess = true;
      return ok;
    } catch (_) {
      return _applyFallbackLocation(errorCode: 'timezone_location_not_found');
    }
  }

  TimezoneInitResult _applyFallbackLocation({required String errorCode}) {
    var mappedFallback = false;
    try {
      final utcLocation = _getLocation('UTC');
      _setLocalLocation(utcLocation);
      mappedFallback = true;
    } catch (_) {
      try {
        _setLocalLocation(tz.UTC);
        mappedFallback = true;
      } catch (_) {
        mappedFallback = false;
      }
    }

    _clock?.applyResolution(
      const TimezoneResolutionResult(ianaTimezone: 'UTC', isFallback: true),
    );
    final result = TimezoneInitResult(
      isDatabaseInitialized: true,
      resolvedTimezone: 'UTC',
      isFallback: true,
      isLocationMapped: mappedFallback,
      errorCode: errorCode,
    );
    _currentState = result;
    _hasCompletedSuccess = mappedFallback;
    return result;
  }
}
