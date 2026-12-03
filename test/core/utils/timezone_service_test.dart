import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/timezone_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
        final resolved = await service.getLocalIanaTimezone();
        expect(resolved, 'UTC');

        const customFallback = FlutterTimezoneService(
          fallbackTimezone: 'Etc/UTC',
        );
        expect(await customFallback.getLocalIanaTimezone(), 'Etc/UTC');
      },
    );
  });

  group('SystemAppClock', () {
    test('rejects non-IANA initial and updated timezone identifiers', () {
      final invalidInitClock = SystemAppClock(initialTimezone: 'IST');
      expect(invalidInitClock.currentTimezoneName(), 'UTC');

      final clock = SystemAppClock(initialTimezone: 'Asia/Kolkata');
      expect(clock.currentTimezoneName(), 'Asia/Kolkata');

      // Abbreviations and blank strings must not overwrite a valid IANA name.
      clock.updateIanaTimezone('PST');
      expect(clock.currentTimezoneName(), 'Asia/Kolkata');
      clock.updateIanaTimezone('   ');
      expect(clock.currentTimezoneName(), 'Asia/Kolkata');

      // Valid trimmed IANA updates succeed.
      clock.updateIanaTimezone('  America/Los_Angeles  ');
      expect(clock.currentTimezoneName(), 'America/Los_Angeles');
    });
  });
}
