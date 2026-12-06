import 'package:timezone/timezone.dart' as tz;

import '../../../../core/utils/local_date.dart';
import '../../../../core/utils/timezone_service.dart';
import '../entities/notification_category.dart';
import '../entities/notification_preferences.dart';

/// Pure timezone lookup and wall-clock conversion abstraction backed by
/// `package:timezone` so domain planning stays independent of Flutter UI and
/// notification plugin classes.
abstract interface class NotificationTimezoneResolver {
  tz.Location? resolveLocation(String ianaTimezone);

  tz.TZDateTime localWallClock(
    tz.Location location,
    LocalDate date,
    int minuteOfDay,
  );

  tz.TZDateTime fromUtcMillis(tz.Location location, int utcMillis);
}

/// Default `package:timezone` implementation using the initialized tzdb.
final class TzNotificationTimezoneResolver
    implements NotificationTimezoneResolver {
  const TzNotificationTimezoneResolver();

  @override
  tz.Location? resolveLocation(String ianaTimezone) {
    final trimmed = ianaTimezone.trim();
    if (trimmed != ianaTimezone ||
        !FlutterTimezoneService.isPlausibleIanaIdentifier(trimmed)) {
      return null;
    }
    if (trimmed == 'UTC') {
      return tz.UTC;
    }
    if (tz.timeZoneDatabase.locations.isEmpty) {
      return null;
    }
    try {
      return tz.getLocation(trimmed);
    } catch (_) {
      return null;
    }
  }

  @override
  tz.TZDateTime localWallClock(
    tz.Location location,
    LocalDate date,
    int minuteOfDay,
  ) {
    return tz.TZDateTime(
      location,
      date.year,
      date.month,
      date.day,
      minuteOfDay ~/ 60,
      minuteOfDay % 60,
    );
  }

  @override
  tz.TZDateTime fromUtcMillis(tz.Location location, int utcMillis) {
    return tz.TZDateTime.fromMillisecondsSinceEpoch(location, utcMillis);
  }
}

/// Result of applying the defer-once quiet-hours rule to an original candidate.
final class QuietHoursResolution {
  const QuietHoursResolution({
    required this.fireAtUtcMillis,
    required this.localFireTime,
    required this.disposition,
  });

  final int fireAtUtcMillis;
  final tz.TZDateTime localFireTime;
  final NotificationDeliveryDisposition disposition;

  bool get wasDeferred =>
      disposition == NotificationDeliveryDisposition.deferredOnce;
}

/// Evaluates an original local notification timestamp against quiet hours and
/// defers conflicting occurrences **at most once** to the interval's local end.
///
/// Interval semantics:
/// - `[start, end)` half-open in the occurrence's IANA timezone (`start` is
///   quiet, `end` is deliverable).
/// - When `start == end`, the quiet interval is empty and nothing is deferred.
/// - When `start > end`, the window crosses midnight (`[22:00, 07:00)`).
/// - Always evaluates the original occurrence so repeated planning never shifts
///   an already-deferred occurrence into a deferral loop.
final class NotificationQuietHoursPolicy {
  const NotificationQuietHoursPolicy();

  /// Returns `true` when [minuteOfDay] (`0..1439`) falls inside the active
  /// half-open `[start, end)` quiet window of [preferences].
  bool isInQuietHours(int minuteOfDay, NotificationPreferences preferences) {
    preferences.validateOrThrow();
    if (!preferences.quietHoursEnabled) {
      return false;
    }
    if (!NotificationPreferences.isValidMinuteOfDay(minuteOfDay)) {
      return false;
    }
    final start = preferences.quietHoursStartMinutes;
    final end = preferences.quietHoursEndMinutes;
    if (start == end) {
      return false;
    }
    if (start < end) {
      return minuteOfDay >= start && minuteOfDay < end;
    }
    return minuteOfDay >= start || minuteOfDay < end;
  }

  /// Resolves the deterministic delivery instant for [originalLocalOccurrence].
  QuietHoursResolution resolve({
    required tz.TZDateTime originalLocalOccurrence,
    required NotificationPreferences preferences,
    NotificationTimezoneResolver timezoneResolver =
        const TzNotificationTimezoneResolver(),
  }) {
    preferences.validateOrThrow();
    final minuteOfDay =
        originalLocalOccurrence.hour * 60 + originalLocalOccurrence.minute;
    if (!isInQuietHours(minuteOfDay, preferences)) {
      return QuietHoursResolution(
        fireAtUtcMillis: originalLocalOccurrence.millisecondsSinceEpoch,
        localFireTime: originalLocalOccurrence,
        disposition: NotificationDeliveryDisposition.scheduled,
      );
    }

    final start = preferences.quietHoursStartMinutes;
    final end = preferences.quietHoursEndMinutes;
    final originalDate = LocalDate(
      originalLocalOccurrence.year,
      originalLocalOccurrence.month,
      originalLocalOccurrence.day,
    );

    final LocalDate endDate;
    if (start < end) {
      endDate = originalDate;
    } else if (minuteOfDay >= start) {
      endDate = originalDate.addDays(1);
    } else {
      endDate = originalDate;
    }

    final deferredLocal = timezoneResolver.localWallClock(
      originalLocalOccurrence.location,
      endDate,
      end,
    );
    return QuietHoursResolution(
      fireAtUtcMillis: deferredLocal.millisecondsSinceEpoch,
      localFireTime: deferredLocal,
      disposition: NotificationDeliveryDisposition.deferredOnce,
    );
  }
}
