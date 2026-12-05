import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/timezone_service.dart';
import 'package:resolution_assistant/features/notifications/data/services/notification_timezone_initializer.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

final class _FakeTimezoneService implements AppTimezoneService {
  _FakeTimezoneService(this.result);

  TimezoneResolutionResult result;

  @override
  Future<String> getLocalIanaTimezone() async => result.ianaTimezone;

  @override
  Future<TimezoneResolutionResult> resolveLocalIanaTimezone() async => result;
}

void main() {
  setUpAll(() {
    if (tz.timeZoneDatabase.locations.isEmpty) {
      tz_data.initializeTimeZones();
    }
  });

  group('NotificationTimezoneInitializer', () {
    test(
      'loads timezone database once, maps valid IANA zone, and updates SystemAppClock',
      () async {
        var dbLoaded = false;
        var dbLoadCalls = 0;
        final clock = SystemAppClock();
        final initializer = NotificationTimezoneInitializer(
          timezoneService: _FakeTimezoneService(
            const TimezoneResolutionResult(
              ianaTimezone: 'Asia/Kolkata',
              isFallback: false,
            ),
          ),
          clock: clock,
          isDatabaseInitialized: () => dbLoaded,
          initializeDatabase: () {
            dbLoadCalls++;
            dbLoaded = true;
          },
        );

        final first = await initializer.initialize();
        final second = await initializer.initialize();

        expect(dbLoadCalls, 1);
        expect(first.isDatabaseInitialized, isTrue);
        expect(first.resolvedTimezone, 'Asia/Kolkata');
        expect(first.isFallback, isFalse);
        expect(first.isLocationMapped, isTrue);
        expect(first.errorCode, isNull);
        expect(tz.local.name, 'Asia/Kolkata');
        expect(clock.currentTimezoneName(), 'Asia/Kolkata');
        expect(clock.isUsingFallbackTimezone, isFalse);
        expect(second.resolvedTimezone, 'Asia/Kolkata');
      },
    );

    test(
      'marks invalid timezone explicitly as fallback without masking failure',
      () async {
        final clock = SystemAppClock(
          initialTimezone: 'Asia/Kolkata',
          initialIsFallback: false,
        );
        final initializer = NotificationTimezoneInitializer(
          timezoneService: _FakeTimezoneService(
            const TimezoneResolutionResult(
              ianaTimezone: 'Invalid/Zone_Not_In_Tzdb',
              isFallback: false,
            ),
          ),
          clock: clock,
        );

        final result = await initializer.initialize();

        expect(result.isDatabaseInitialized, isTrue);
        expect(result.resolvedTimezone, 'UTC');
        expect(result.isFallback, isTrue);
        expect(result.isLocationMapped, isTrue);
        expect(result.errorCode, 'timezone_location_not_found');
        expect(clock.isUsingFallbackTimezone, isTrue);
      },
    );

    test(
      'marks missing or fallback timezone identifier as explicit fallback',
      () async {
        final clock = SystemAppClock();
        final initializer = NotificationTimezoneInitializer(
          timezoneService: _FakeTimezoneService(
            const TimezoneResolutionResult(ianaTimezone: '', isFallback: true),
          ),
          clock: clock,
        );

        final result = await initializer.initialize();

        expect(result.isDatabaseInitialized, isTrue);
        expect(result.resolvedTimezone, 'UTC');
        expect(result.isFallback, isTrue);
        expect(result.errorCode, 'timezone_fallback_used');
        expect(clock.isUsingFallbackTimezone, isTrue);
      },
    );

    test(
      'handles timezone database initialization failure safely and allows retry',
      () async {
        var shouldThrow = true;
        var loaded = false;
        final clock = SystemAppClock();
        final initializer = NotificationTimezoneInitializer(
          timezoneService: _FakeTimezoneService(
            const TimezoneResolutionResult(
              ianaTimezone: 'Europe/London',
              isFallback: false,
            ),
          ),
          clock: clock,
          isDatabaseInitialized: () => loaded,
          initializeDatabase: () {
            if (shouldThrow) {
              throw StateError('tzdb_corrupt');
            }
            loaded = true;
          },
        );

        final failed = await initializer.initialize();
        expect(failed.isDatabaseInitialized, isFalse);
        expect(failed.isFallback, isTrue);
        expect(failed.isLocationMapped, isFalse);
        expect(failed.errorCode, 'timezone_db_init_failed');

        shouldThrow = false;
        final recovered = await initializer.initialize();
        expect(recovered.isDatabaseInitialized, isTrue);
        expect(recovered.resolvedTimezone, 'Europe/London');
        expect(recovered.isFallback, isFalse);
        expect(tz.local.name, 'Europe/London');
      },
    );
  });
}
