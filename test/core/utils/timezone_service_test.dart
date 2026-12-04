import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/core/utils/timezone_service.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('flutter_timezone');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('FlutterTimezoneService', () {
    test('validates IANA identifiers and rejects abbreviations', () {
      expect(FlutterTimezoneService.isPlausibleIanaIdentifier('UTC'), isTrue);
      expect(
        FlutterTimezoneService.isPlausibleIanaIdentifier('Asia/Kolkata'),
        isTrue,
      );
      expect(
        FlutterTimezoneService.isPlausibleIanaIdentifier('America/New_York'),
        isTrue,
      );
      expect(
        FlutterTimezoneService.isPlausibleIanaIdentifier('Etc/GMT+5'),
        isTrue,
      );

      expect(FlutterTimezoneService.isPlausibleIanaIdentifier(null), isFalse);
      expect(FlutterTimezoneService.isPlausibleIanaIdentifier(''), isFalse);
      expect(FlutterTimezoneService.isPlausibleIanaIdentifier('   '), isFalse);
      expect(FlutterTimezoneService.isPlausibleIanaIdentifier('IST'), isFalse);
      expect(FlutterTimezoneService.isPlausibleIanaIdentifier('PST'), isFalse);
    });

    test(
      'falls back safely to UTC when platform plugin is unavailable',
      () async {
        const service = FlutterTimezoneService();
        final result = await service.resolveLocalIanaTimezone();
        expect(result.ianaTimezone, 'UTC');
        expect(result.isFallback, isTrue);

        const customFallback = FlutterTimezoneService(
          fallbackTimezone: 'Etc/UTC',
        );
        expect(await customFallback.getLocalIanaTimezone(), 'Etc/UTC');
      },
    );

    test('resolves valid IANA identifier via mocked MethodChannel', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            expect(call.method, 'getLocalTimezone');
            return 'Asia/Kolkata';
          });

      const service = FlutterTimezoneService();
      final result = await service.resolveLocalIanaTimezone();
      expect(result.ianaTimezone, 'Asia/Kolkata');
      expect(result.isFallback, isFalse);
    });

    test(
      'falls back deterministically on PlatformException or empty/invalid zone',
      () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              throw PlatformException(code: 'UNAVAILABLE', message: 'fail');
            });
        const service = FlutterTimezoneService();
        var result = await service.resolveLocalIanaTimezone();
        expect(result.ianaTimezone, 'UTC');
        expect(result.isFallback, isTrue);

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async => 'IST');
        result = await service.resolveLocalIanaTimezone();
        expect(result.ianaTimezone, 'UTC');
        expect(result.isFallback, isTrue);

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async => '   ');
        result = await service.resolveLocalIanaTimezone();
        expect(result.ianaTimezone, 'UTC');
        expect(result.isFallback, isTrue);
      },
    );
  });

  group('SystemAppClock & AppTimezoneCoordinator', () {
    test('rejects non-IANA initial and updated timezone identifiers', () {
      final invalidInitClock = SystemAppClock(initialTimezone: 'IST');
      expect(invalidInitClock.currentTimezoneName(), 'UTC');
      expect(invalidInitClock.isUsingFallbackTimezone, isTrue);
      expect(invalidInitClock.hasResolvedTimezone, isTrue);

      final clock = SystemAppClock(initialTimezone: 'Asia/Kolkata');
      expect(clock.currentTimezoneName(), 'Asia/Kolkata');
      expect(clock.isUsingFallbackTimezone, isFalse);

      expect(clock.updateIanaTimezone('PST'), isFalse);
      expect(clock.currentTimezoneName(), 'Asia/Kolkata');
      expect(clock.updateIanaTimezone('   '), isFalse);
      expect(clock.currentTimezoneName(), 'Asia/Kolkata');

      expect(clock.updateIanaTimezone('  America/Los_Angeles  '), isTrue);
      expect(clock.currentTimezoneName(), 'America/Los_Angeles');
    });

    test(
      'aligns unresolved/fallback date with UTC and uses local date after valid IANA init',
      () async {
        // Unresolved clock aligns todayLocal with nowUtc() rather than mismatched OS date.
        final clock = SystemAppClock(
          nowUtcBuilder: () => DateTime.utc(2026, 6, 15, 22, 0),
        );
        expect(clock.hasResolvedTimezone, isFalse);
        expect(clock.isUsingFallbackTimezone, isTrue);
        expect(clock.currentTimezoneName(), 'UTC');
        expect(clock.todayLocal(), const LocalDate(2026, 6, 15));
        expect(clock.nowUtc().isUtc, isTrue);

        var currentZone = 'Asia/Kolkata';
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async => currentZone);

        final coordinator = AppTimezoneCoordinator(
          service: const FlutterTimezoneService(),
          clock: clock,
        );

        final first = await coordinator.initializeIfNeeded();
        expect(first, 'Asia/Kolkata');
        expect(clock.hasResolvedTimezone, isTrue);
        expect(clock.isUsingFallbackTimezone, isFalse);

        // Device timezone change refreshed cleanly.
        currentZone = 'Europe/London';
        final refreshed = await coordinator.refresh();
        expect(refreshed, 'Europe/London');
        expect(clock.currentTimezoneName(), 'Europe/London');
        expect(clock.isUsingFallbackTimezone, isFalse);
      },
    );
  });
}
