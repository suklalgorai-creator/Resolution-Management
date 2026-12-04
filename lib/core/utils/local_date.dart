/// Pure calendar date value type (`YYYY-MM-DD`) free of timezone/DST drift.
final class LocalDate implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day)
    : assert(month >= 1 && month <= 12),
      assert(day >= 1 && day <= 31);

  factory LocalDate.fromDateTime(DateTime dt) =>
      LocalDate(dt.year, dt.month, dt.day);

  static final RegExp _strictIsoDatePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  factory LocalDate.parse(String iso) {
    if (!_strictIsoDatePattern.hasMatch(iso)) {
      throw FormatException(
        'Invalid LocalDate format (expected YYYY-MM-DD): $iso',
      );
    }
    final parts = iso.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final day = int.parse(parts[2]);
    final normalized = DateTime.utc(year, month, day);
    if (normalized.year != year ||
        normalized.month != month ||
        normalized.day != day) {
      throw FormatException('Calendar date out of range: $iso');
    }
    return LocalDate(year, month, day);
  }

  final int year;
  final int month;
  final int day;

  DateTime _toUtcMidnight() => DateTime.utc(year, month, day);

  /// ISO weekday: 1 = Monday .. 7 = Sunday.
  int get weekday => _toUtcMidnight().weekday;

  LocalDate addDays(int days) {
    final next = _toUtcMidnight().add(Duration(days: days));
    return LocalDate(next.year, next.month, next.day);
  }

  /// Signed calendar day difference `this - other` (in whole days).
  int differenceInDays(LocalDate other) =>
      _toUtcMidnight().difference(other._toUtcMidnight()).inDays;

  /// Inclusive calendar day span from `this` to [endInclusive].
  int daysInclusiveTo(LocalDate endInclusive) =>
      endInclusive.differenceInDays(this) + 1;

  String toIsoString() {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  bool operator <(LocalDate other) => compareTo(other) < 0;
  bool operator <=(LocalDate other) => compareTo(other) <= 0;
  bool operator >(LocalDate other) => compareTo(other) > 0;
  bool operator >=(LocalDate other) => compareTo(other) >= 0;

  @override
  int compareTo(LocalDate other) {
    final yearCmp = year.compareTo(other.year);
    if (yearCmp != 0) return yearCmp;
    final monthCmp = month.compareTo(other.month);
    if (monthCmp != 0) return monthCmp;
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIsoString();
}
