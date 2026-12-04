import '../../../../core/utils/local_date.dart';
import '../../../../core/utils/weekday_mask.dart';

enum RecurrenceType {
  daily('daily'),
  selectedWeekdays('selected_weekdays'),
  weekly('weekly'),
  customInterval('custom_interval');

  const RecurrenceType(this.storageKey);
  final String storageKey;

  static RecurrenceType fromStorageKey(String key) => values.firstWhere(
    (e) => e.storageKey == key,
    orElse: () => throw ArgumentError('Unknown recurrence type: $key'),
  );
}

/// Effective-dated schedule version (`BR-05`, `BR-18`).
final class ResolutionSchedule {
  const ResolutionSchedule({
    required this.id,
    required this.resolutionId,
    required this.recurrenceType,
    required this.selectedDaysMask,
    this.intervalDays,
    this.intervalAnchorDate,
    this.weeklyTargetCount,
    this.preferredTimeMinutes,
    this.expectedDurationMinutes,
    this.dailyQuantity,
    this.remindersEnabled = false,
    this.reminderDaysMask,
    this.reminderOffsetMinutes = 0,
    required this.effectiveFrom,
    this.effectiveTo,
    required this.createdAtUtcMillis,
  });

  final String id;
  final String resolutionId;
  final RecurrenceType recurrenceType;

  /// Bitmask: Mon=1, Tue=2, Wed=4, Thu=8, Fri=16, Sat=32, Sun=64; Daily=127.
  final int selectedDaysMask;
  final int? intervalDays;
  final LocalDate? intervalAnchorDate;
  final int? weeklyTargetCount;
  final int? preferredTimeMinutes;
  final int? expectedDurationMinutes;
  final double? dailyQuantity;
  final bool remindersEnabled;
  final int? reminderDaysMask;
  final int reminderOffsetMinutes;
  final LocalDate effectiveFrom;
  final LocalDate? effectiveTo;
  final int createdAtUtcMillis;

  static const int mondayMask = WeekdayMask.monday;
  static const int tuesdayMask = WeekdayMask.tuesday;
  static const int wednesdayMask = WeekdayMask.wednesday;
  static const int thursdayMask = WeekdayMask.thursday;
  static const int fridayMask = WeekdayMask.friday;
  static const int saturdayMask = WeekdayMask.saturday;
  static const int sundayMask = WeekdayMask.sunday;
  static const int allDaysMask = WeekdayMask.allDays;

  static int maskForWeekday(int isoWeekday) =>
      WeekdayMask.maskForWeekday(isoWeekday);

  bool isEffectiveOn(LocalDate date) {
    if (date < effectiveFrom) return false;
    if (effectiveTo != null && date > effectiveTo!) return false;
    return true;
  }

  /// Whether [date] is a fixed scheduled day under this rule.
  /// Note: flexible weekly (`weeklyTargetCount != null`) is evaluated by week
  /// bucket in `ActivityConsistencyCalculator`.
  bool isScheduledOn(LocalDate date) {
    if (!isEffectiveOn(date)) return false;
    return switch (recurrenceType) {
      RecurrenceType.daily => true,
      RecurrenceType.selectedWeekdays =>
        (selectedDaysMask & maskForWeekday(date.weekday)) != 0,
      RecurrenceType.weekly =>
        weeklyTargetCount == null &&
            (selectedDaysMask & maskForWeekday(date.weekday)) != 0,
      RecurrenceType.customInterval => _matchesCustomInterval(date),
    };
  }

  bool _matchesCustomInterval(LocalDate date) {
    final step = intervalDays;
    if (step == null || step <= 0) return false;
    final anchor = intervalAnchorDate ?? effectiveFrom;
    final delta = date.differenceInDays(anchor);
    return delta >= 0 && (delta % step) == 0;
  }

  ResolutionSchedule copyWith({
    LocalDate? effectiveFrom,
    Object? effectiveTo = _scheduleSentinel,
  }) {
    return ResolutionSchedule(
      id: id,
      resolutionId: resolutionId,
      recurrenceType: recurrenceType,
      selectedDaysMask: selectedDaysMask,
      intervalDays: intervalDays,
      intervalAnchorDate: intervalAnchorDate,
      weeklyTargetCount: weeklyTargetCount,
      preferredTimeMinutes: preferredTimeMinutes,
      expectedDurationMinutes: expectedDurationMinutes,
      dailyQuantity: dailyQuantity,
      remindersEnabled: remindersEnabled,
      reminderDaysMask: reminderDaysMask,
      reminderOffsetMinutes: reminderOffsetMinutes,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      effectiveTo: identical(effectiveTo, _scheduleSentinel)
          ? this.effectiveTo
          : effectiveTo as LocalDate?,
      createdAtUtcMillis: createdAtUtcMillis,
    );
  }
}

const Object _scheduleSentinel = Object();
