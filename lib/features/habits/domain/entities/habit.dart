import '../../../../core/utils/local_date.dart';
import '../../../../core/utils/weekday_mask.dart';

enum HabitStatus {
  active('active'),
  paused('paused'),
  archived('archived');

  const HabitStatus(this.storageKey);
  final String storageKey;

  static HabitStatus fromStorageKey(String key) => values.firstWhere(
    (e) => e.storageKey == key,
    orElse: () => throw ArgumentError('Unknown HabitStatus: $key'),
  );
}

enum HabitCategory {
  healthFitness('health_fitness'),
  mindfulness('mindfulness'),
  learning('learning'),
  productivity('productivity'),
  finance('finance'),
  lifestyle('lifestyle'),
  other('other');

  const HabitCategory(this.storageKey);
  final String storageKey;

  static HabitCategory fromStorageKey(String key) => values.firstWhere(
    (e) => e.storageKey == key,
    orElse: () => throw ArgumentError('Unknown HabitCategory: $key'),
  );
}

enum HabitRecurrenceType {
  daily('daily'),
  selectedWeekdays('selected_weekdays'),
  customInterval('custom_interval');

  const HabitRecurrenceType(this.storageKey);
  final String storageKey;

  static HabitRecurrenceType fromStorageKey(String key) => values.firstWhere(
    (e) => e.storageKey == key,
    orElse: () => throw ArgumentError('Unknown HabitRecurrenceType: $key'),
  );
}

/// Independent everyday Habit entity (`Decision 2`, completely decoupled from
/// Resolution lifecycle rules).
final class Habit {
  const Habit({
    required this.id,
    this.ownerId,
    required this.title,
    this.description,
    required this.category,
    required this.status,
    this.preArchiveStatus,
    this.targetQuantity,
    this.quantityUnit,
    required this.startDate,
    required this.recurrenceType,
    required this.selectedDaysMask,
    this.intervalDays,
    this.intervalAnchorDate,
    this.preferredTimeMinutes,
    this.expectedDurationMinutes,
    this.remindersEnabled = false,
    this.reminderDaysMask,
    this.reminderOffsetMinutes = 0,
    required this.timezone,
    required this.createdAtUtcMillis,
    required this.updatedAtUtcMillis,
    this.archivedAtUtcMillis,
    this.archivedLocalDate,
  });

  final String id;
  final String? ownerId;
  final String title;
  final String? description;
  final HabitCategory category;
  final HabitStatus status;
  final HabitStatus? preArchiveStatus;
  final double? targetQuantity;
  final String? quantityUnit;
  final LocalDate startDate;
  final HabitRecurrenceType recurrenceType;
  final int selectedDaysMask;
  final int? intervalDays;
  final LocalDate? intervalAnchorDate;
  final int? preferredTimeMinutes;
  final int? expectedDurationMinutes;
  final bool remindersEnabled;
  final int? reminderDaysMask;
  final int reminderOffsetMinutes;
  final String timezone;
  final int createdAtUtcMillis;
  final int updatedAtUtcMillis;
  final int? archivedAtUtcMillis;
  final LocalDate? archivedLocalDate;

  bool matchesRecurrenceOn(LocalDate date) {
    if (date < startDate) return false;
    return switch (recurrenceType) {
      HabitRecurrenceType.daily => true,
      HabitRecurrenceType.selectedWeekdays => WeekdayMask.matchesDate(
        selectedDaysMask,
        date,
      ),
      HabitRecurrenceType.customInterval => _matchesInterval(date),
    };
  }

  bool _matchesInterval(LocalDate date) {
    final step = intervalDays;
    if (step == null || step <= 0) return false;
    final anchor = intervalAnchorDate ?? startDate;
    final delta = date.differenceInDays(anchor);
    return delta >= 0 && (delta % step) == 0;
  }

  Habit copyWith({
    String? title,
    Object? description = _habitSentinel,
    HabitCategory? category,
    HabitStatus? status,
    Object? preArchiveStatus = _habitSentinel,
    Object? targetQuantity = _habitSentinel,
    Object? quantityUnit = _habitSentinel,
    LocalDate? startDate,
    HabitRecurrenceType? recurrenceType,
    int? selectedDaysMask,
    Object? intervalDays = _habitSentinel,
    Object? intervalAnchorDate = _habitSentinel,
    Object? preferredTimeMinutes = _habitSentinel,
    Object? expectedDurationMinutes = _habitSentinel,
    bool? remindersEnabled,
    Object? reminderDaysMask = _habitSentinel,
    int? reminderOffsetMinutes,
    String? timezone,
    int? updatedAtUtcMillis,
    Object? archivedAtUtcMillis = _habitSentinel,
    Object? archivedLocalDate = _habitSentinel,
  }) {
    return Habit(
      id: id,
      ownerId: ownerId,
      title: title ?? this.title,
      description: identical(description, _habitSentinel)
          ? this.description
          : description as String?,
      category: category ?? this.category,
      status: status ?? this.status,
      preArchiveStatus: identical(preArchiveStatus, _habitSentinel)
          ? this.preArchiveStatus
          : preArchiveStatus as HabitStatus?,
      targetQuantity: identical(targetQuantity, _habitSentinel)
          ? this.targetQuantity
          : targetQuantity as double?,
      quantityUnit: identical(quantityUnit, _habitSentinel)
          ? this.quantityUnit
          : quantityUnit as String?,
      startDate: startDate ?? this.startDate,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      selectedDaysMask: selectedDaysMask ?? this.selectedDaysMask,
      intervalDays: identical(intervalDays, _habitSentinel)
          ? this.intervalDays
          : intervalDays as int?,
      intervalAnchorDate: identical(intervalAnchorDate, _habitSentinel)
          ? this.intervalAnchorDate
          : intervalAnchorDate as LocalDate?,
      preferredTimeMinutes: identical(preferredTimeMinutes, _habitSentinel)
          ? this.preferredTimeMinutes
          : preferredTimeMinutes as int?,
      expectedDurationMinutes:
          identical(expectedDurationMinutes, _habitSentinel)
          ? this.expectedDurationMinutes
          : expectedDurationMinutes as int?,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderDaysMask: identical(reminderDaysMask, _habitSentinel)
          ? this.reminderDaysMask
          : reminderDaysMask as int?,
      reminderOffsetMinutes:
          reminderOffsetMinutes ?? this.reminderOffsetMinutes,
      timezone: timezone ?? this.timezone,
      createdAtUtcMillis: createdAtUtcMillis,
      updatedAtUtcMillis: updatedAtUtcMillis ?? this.updatedAtUtcMillis,
      archivedAtUtcMillis: identical(archivedAtUtcMillis, _habitSentinel)
          ? this.archivedAtUtcMillis
          : archivedAtUtcMillis as int?,
      archivedLocalDate: identical(archivedLocalDate, _habitSentinel)
          ? this.archivedLocalDate
          : archivedLocalDate as LocalDate?,
    );
  }
}

const Object _habitSentinel = Object();
