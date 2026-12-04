import 'local_date.dart';

/// Shared ISO weekday bitmask helpers (`Mon = 1 << 0` .. `Sun = 1 << 6`).
abstract final class WeekdayMask {
  static const int monday = 1 << 0;
  static const int tuesday = 1 << 1;
  static const int wednesday = 1 << 2;
  static const int thursday = 1 << 3;
  static const int friday = 1 << 4;
  static const int saturday = 1 << 5;
  static const int sunday = 1 << 6;
  static const int allDays = 127;

  static int maskForWeekday(int isoWeekday) {
    assert(isoWeekday >= 1 && isoWeekday <= 7);
    return 1 << (isoWeekday - 1);
  }

  static bool matchesDate(int mask, LocalDate date) =>
      (mask & maskForWeekday(date.weekday)) != 0;
}
