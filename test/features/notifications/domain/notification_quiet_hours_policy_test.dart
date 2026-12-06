import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_category.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_preferences.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_quiet_hours_policy.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() {
    if (tz.timeZoneDatabase.locations.isEmpty) {
      tz_data.initializeTimeZones();
    }
  });

  const policy = NotificationQuietHoursPolicy();
  const resolver = TzNotificationTimezoneResolver();
  final defaultPrefs = NotificationPreferences.defaults(); // 22:00 - 07:00

  group('NotificationQuietHoursPolicy', () {
    test(
      'leaves daytime notifications unchanged and respects disabled flag',
      () {
        final kolkata = resolver.resolveLocation('Asia/Kolkata')!;
        final daytime = resolver.localWallClock(
          kolkata,
          const LocalDate(2026, 12, 8),
          14 * 60 + 15,
        );

        final daytimeResult = policy.resolve(
          originalLocalOccurrence: daytime,
          preferences: defaultPrefs,
          timezoneResolver: resolver,
        );
        expect(daytimeResult.wasDeferred, isFalse);
        expect(
          daytimeResult.disposition,
          NotificationDeliveryDisposition.scheduled,
        );
        expect(daytimeResult.fireAtUtcMillis, daytime.millisecondsSinceEpoch);

        final night = resolver.localWallClock(
          kolkata,
          const LocalDate(2026, 12, 8),
          23 * 60 + 30,
        );
        final disabledResult = policy.resolve(
          originalLocalOccurrence: night,
          preferences: defaultPrefs.copyWith(quietHoursEnabled: false),
          timezoneResolver: resolver,
        );
        expect(disabledResult.wasDeferred, isFalse);
        expect(disabledResult.fireAtUtcMillis, night.millisecondsSinceEpoch);
      },
    );

    test(
      'defers cross-midnight occurrences before and after midnight once',
      () {
        final london = resolver.resolveLocation('Europe/London')!;

        final lateNight = resolver.localWallClock(
          london,
          const LocalDate(2026, 12, 8),
          23 * 60 + 30,
        );
        final deferredLate = policy.resolve(
          originalLocalOccurrence: lateNight,
          preferences: defaultPrefs,
          timezoneResolver: resolver,
        );
        expect(deferredLate.wasDeferred, isTrue);
        expect(
          deferredLate.disposition,
          NotificationDeliveryDisposition.deferredOnce,
        );
        expect(deferredLate.localFireTime.year, 2026);
        expect(deferredLate.localFireTime.month, 12);
        expect(deferredLate.localFireTime.day, 9);
        expect(deferredLate.localFireTime.hour, 7);
        expect(deferredLate.localFireTime.minute, 0);

        final earlyMorning = resolver.localWallClock(
          london,
          const LocalDate(2026, 12, 9),
          2 * 60 + 15,
        );
        final deferredEarly = policy.resolve(
          originalLocalOccurrence: earlyMorning,
          preferences: defaultPrefs,
          timezoneResolver: resolver,
        );
        expect(deferredEarly.wasDeferred, isTrue);
        expect(deferredEarly.localFireTime.year, 2026);
        expect(deferredEarly.localFireTime.month, 12);
        expect(deferredEarly.localFireTime.day, 9);
        expect(deferredEarly.localFireTime.hour, 7);
        expect(deferredEarly.localFireTime.minute, 0);
      },
    );

    test('enforces half-open [start, end) boundaries and same-day windows', () {
      final utc = resolver.resolveLocation('UTC')!;

      final exactStart = resolver.localWallClock(
        utc,
        const LocalDate(2026, 12, 8),
        22 * 60,
      );
      final startResult = policy.resolve(
        originalLocalOccurrence: exactStart,
        preferences: defaultPrefs,
        timezoneResolver: resolver,
      );
      expect(startResult.wasDeferred, isTrue);
      expect(startResult.localFireTime.day, 9);
      expect(startResult.localFireTime.hour, 7);

      final exactEnd = resolver.localWallClock(
        utc,
        const LocalDate(2026, 12, 9),
        7 * 60,
      );
      final endResult = policy.resolve(
        originalLocalOccurrence: exactEnd,
        preferences: defaultPrefs,
        timezoneResolver: resolver,
      );
      expect(endResult.wasDeferred, isFalse);
      expect(endResult.fireAtUtcMillis, exactEnd.millisecondsSinceEpoch);

      final sameDayPrefs = defaultPrefs.copyWith(
        quietHoursStartMinutes: 13 * 60,
        quietHoursEndMinutes: 15 * 60,
      );
      final insideSameDay = resolver.localWallClock(
        utc,
        const LocalDate(2026, 12, 8),
        13 * 60,
      );
      final deferredSameDay = policy.resolve(
        originalLocalOccurrence: insideSameDay,
        preferences: sameDayPrefs,
        timezoneResolver: resolver,
      );
      expect(deferredSameDay.wasDeferred, isTrue);
      expect(deferredSameDay.localFireTime.day, 8);
      expect(deferredSameDay.localFireTime.hour, 15);
      expect(deferredSameDay.localFireTime.minute, 0);

      final emptyWindowPrefs = defaultPrefs.copyWith(
        quietHoursStartMinutes: 13 * 60,
        quietHoursEndMinutes: 13 * 60,
      );
      final emptyResult = policy.resolve(
        originalLocalOccurrence: insideSameDay,
        preferences: emptyWindowPrefs,
        timezoneResolver: resolver,
      );
      expect(emptyResult.wasDeferred, isFalse);
    });

    test(
      'deferral is deterministic across repeated evaluations and never loops',
      () {
        final tokyo = resolver.resolveLocation('Asia/Tokyo')!;
        final original = resolver.localWallClock(
          tokyo,
          const LocalDate(2026, 12, 8),
          22 * 60 + 45,
        );

        final first = policy.resolve(
          originalLocalOccurrence: original,
          preferences: defaultPrefs,
          timezoneResolver: resolver,
        );
        final second = policy.resolve(
          originalLocalOccurrence: original,
          preferences: defaultPrefs,
          timezoneResolver: resolver,
        );
        expect(first.fireAtUtcMillis, second.fireAtUtcMillis);
        expect(first.disposition, NotificationDeliveryDisposition.deferredOnce);

        // Re-evaluating the deferred target time stays deliverable at 07:00.
        final recheck = policy.resolve(
          originalLocalOccurrence: first.localFireTime,
          preferences: defaultPrefs,
          timezoneResolver: resolver,
        );
        expect(recheck.wasDeferred, isFalse);
        expect(recheck.fireAtUtcMillis, first.fireAtUtcMillis);
      },
    );

    test(
      'handles DST spring-forward and fall-back deterministically with tzdb',
      () {
        final newYork = resolver.resolveLocation('America/New_York')!;

        // Spring-forward: 2026-03-08 jumps 02:00 EST -> 03:00 EDT.
        // 2026-03-07 23:00 EST deferred to 2026-03-08 07:00 EDT (7h later).
        final beforeSpring = resolver.localWallClock(
          newYork,
          const LocalDate(2026, 3, 7),
          23 * 60,
        );
        final springDeferred = policy.resolve(
          originalLocalOccurrence: beforeSpring,
          preferences: defaultPrefs,
          timezoneResolver: resolver,
        );
        expect(springDeferred.wasDeferred, isTrue);
        expect(
          springDeferred.fireAtUtcMillis - beforeSpring.millisecondsSinceEpoch,
          const Duration(hours: 7).inMilliseconds,
        );
        expect(springDeferred.localFireTime.hour, 7);

        // Nonexistent 02:30 on spring-forward resolves forward onto 03:30 EDT,
        // then defers cleanly to 07:00 EDT.
        final gapTime = resolver.localWallClock(
          newYork,
          const LocalDate(2026, 3, 8),
          2 * 60 + 30,
        );
        expect(gapTime.hour, 3);
        expect(gapTime.minute, 30);
        final gapDeferred = policy.resolve(
          originalLocalOccurrence: gapTime,
          preferences: defaultPrefs,
          timezoneResolver: resolver,
        );
        expect(gapDeferred.wasDeferred, isTrue);
        expect(gapDeferred.localFireTime.hour, 7);

        // Fall-back: 2026-11-01 jumps 02:00 EDT -> 01:00 EST.
        // 2026-10-31 23:00 EDT deferred to 2026-11-01 07:00 EST (9h later).
        final beforeFall = resolver.localWallClock(
          newYork,
          const LocalDate(2026, 10, 31),
          23 * 60,
        );
        final fallDeferred = policy.resolve(
          originalLocalOccurrence: beforeFall,
          preferences: defaultPrefs,
          timezoneResolver: resolver,
        );
        expect(fallDeferred.wasDeferred, isTrue);
        expect(
          fallDeferred.fireAtUtcMillis - beforeFall.millisecondsSinceEpoch,
          const Duration(hours: 9).inMilliseconds,
        );
        expect(fallDeferred.localFireTime.hour, 7);

        // Ambiguous 01:30 on fall-back resolves deterministically via tzdb.
        final ambiguous = resolver.localWallClock(
          newYork,
          const LocalDate(2026, 11, 1),
          1 * 60 + 30,
        );
        final ambiguousResult = policy.resolve(
          originalLocalOccurrence: ambiguous,
          preferences: defaultPrefs,
          timezoneResolver: resolver,
        );
        expect(ambiguousResult.wasDeferred, isTrue);
        expect(ambiguousResult.localFireTime.day, 1);
        expect(ambiguousResult.localFireTime.hour, 7);
      },
    );
  });
}
