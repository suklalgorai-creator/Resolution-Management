import 'package:flutter/foundation.dart';

import '../data/services/notification_timezone_initializer.dart';
import '../domain/entities/notification_platform_status.dart';
import '../domain/ports/notification_platform_adapter.dart';

/// Summary of startup notification foundation initialization (`Phase 6.1`).
@immutable
final class NotificationInitResult {
  const NotificationInitResult({
    required this.attempted,
    required this.timezoneResult,
    required this.platformStatus,
    this.errorCode,
  });

  const NotificationInitResult.idle()
    : attempted = false,
      timezoneResult = null,
      platformStatus = const NotificationPlatformStatus.uninitialized(),
      errorCode = null;

  final bool attempted;
  final TimezoneInitResult? timezoneResult;
  final NotificationPlatformStatus platformStatus;
  final String? errorCode;

  bool get isReady =>
      attempted &&
      (timezoneResult?.isDatabaseInitialized ?? false) &&
      (platformStatus.isInitialized || !platformStatus.isPlatformSupported);

  bool get hasError =>
      errorCode != null ||
      platformStatus.errorCode != null ||
      (timezoneResult != null && !timezoneResult!.isDatabaseInitialized);
}

/// Coordinates idempotent, non-blocking startup initialization of:
/// 1. Timezone database & device IANA zone mapping, and
/// 2. Notification platform plugin & Android notification channels.
///
/// Never triggers permission prompts, never schedules notifications, and never
/// enables user reminder preferences automatically (`Phase 6.1`).
final class NotificationInitializer {
  NotificationInitializer({
    required NotificationTimezoneInitializer timezoneInitializer,
    required NotificationPlatformAdapter platformAdapter,
    void Function(NotificationInitResult result)? onStateChanged,
  }) : _timezoneInitializer = timezoneInitializer,
       _platformAdapter = platformAdapter,
       _onStateChanged = onStateChanged;

  final NotificationTimezoneInitializer _timezoneInitializer;
  final NotificationPlatformAdapter _platformAdapter;
  final void Function(NotificationInitResult result)? _onStateChanged;

  NotificationInitResult _lastResult = const NotificationInitResult.idle();
  Future<NotificationInitResult>? _inFlight;
  bool _hasCompletedWithoutError = false;

  NotificationInitResult get lastResult => _lastResult;

  Future<NotificationInitResult> initializeIfNeeded() {
    if (_hasCompletedWithoutError) {
      return Future<NotificationInitResult>.value(_lastResult);
    }
    final pending = _inFlight;
    if (pending != null) {
      return pending;
    }
    late final Future<NotificationInitResult> future;
    future = _runInitialize().whenComplete(() {
      if (identical(_inFlight, future)) {
        _inFlight = null;
      }
    });
    _inFlight = future;
    return future;
  }

  Future<NotificationInitResult> _runInitialize() async {
    try {
      final tzResult = await _timezoneInitializer.initialize();
      final platformStatus = await _platformAdapter.initialize();

      final result = NotificationInitResult(
        attempted: true,
        timezoneResult: tzResult,
        platformStatus: platformStatus,
        errorCode:
            platformStatus.errorCode ??
            (tzResult.isDatabaseInitialized ? null : tzResult.errorCode),
      );
      _lastResult = result;
      _hasCompletedWithoutError = !result.hasError;
      _onStateChanged?.call(result);
      return result;
    } catch (_) {
      final fallback = NotificationInitResult(
        attempted: true,
        timezoneResult: _timezoneInitializer.currentState,
        platformStatus: _platformAdapter.currentStatus,
        errorCode: 'notification_startup_failed',
      );
      _lastResult = fallback;
      _onStateChanged?.call(fallback);
      return fallback;
    }
  }
}
