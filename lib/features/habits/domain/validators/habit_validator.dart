import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/habit.dart';
import '../entities/habit_pause_record.dart';

/// Pure domain validation for [Habit] and [HabitPauseRecord] (`BR-01`, `Standards` §B).
abstract final class HabitValidator {
  static void validateHabit(Habit habit) {
    final trimmedTitle = habit.title.trim();
    if (trimmedTitle.isEmpty || trimmedTitle.length > 120) {
      throw const DomainValidationException(
        'Habit title must be between 1 and 120 non-whitespace characters.',
      );
    }
    if (habit.timezone.trim().isEmpty) {
      throw const DomainValidationException('Habit timezone cannot be empty.');
    }
    if (habit.recurrenceType == HabitRecurrenceType.selectedWeekdays &&
        (habit.selectedDaysMask & 127) == 0) {
      throw const DomainValidationException(
        'Selected weekday habits require at least one active weekday.',
      );
    }
    if (habit.recurrenceType == HabitRecurrenceType.customInterval &&
        (habit.intervalDays == null || habit.intervalDays! < 1)) {
      throw const DomainValidationException(
        'Custom interval habits require intervalDays >= 1.',
      );
    }
    if (habit.intervalDays != null && habit.intervalDays! < 1) {
      throw const DomainValidationException(
        'Habit intervalDays must be greater than or equal to 1.',
      );
    }
    if (habit.targetQuantity != null && habit.targetQuantity! <= 0) {
      throw const DomainValidationException(
        'Habit targetQuantity must be greater than zero.',
      );
    }
    if (habit.targetQuantity != null &&
        (habit.quantityUnit == null || habit.quantityUnit!.trim().isEmpty)) {
      throw const DomainValidationException(
        'Habit quantityUnit is required when targetQuantity is set.',
      );
    }
    if (habit.preferredTimeMinutes != null &&
        (habit.preferredTimeMinutes! < 0 ||
            habit.preferredTimeMinutes! > 1439)) {
      throw const DomainValidationException(
        'Habit preferredTimeMinutes must be between 0 and 1439.',
      );
    }
    if (habit.expectedDurationMinutes != null &&
        habit.expectedDurationMinutes! <= 0) {
      throw const DomainValidationException(
        'Habit expectedDurationMinutes must be greater than zero.',
      );
    }
    if (habit.status == HabitStatus.archived &&
        habit.preArchiveStatus == HabitStatus.archived) {
      throw const DomainValidationException(
        'Habit preArchiveStatus cannot be archived.',
      );
    }
    if (habit.status != HabitStatus.archived &&
        habit.archivedLocalDate != null) {
      throw const DomainValidationException(
        'Non-archived Habit must have archivedLocalDate set to null.',
      );
    }
  }

  static void validatePauseRecord(HabitPauseRecord pause) {
    if (pause.habitId.trim().isEmpty) {
      throw const DomainValidationException(
        'HabitPauseRecord habitId cannot be empty.',
      );
    }
    if ((pause.resumedAtUtcMillis == null) !=
        (pause.resumedLocalDate == null)) {
      throw const DomainValidationException(
        'HabitPauseRecord resume timestamp and local date must both be set or null.',
      );
    }
    if (pause.resumedAtUtcMillis != null &&
        pause.resumedAtUtcMillis! < pause.pausedAtUtcMillis) {
      throw const DomainValidationException(
        'HabitPauseRecord resumedAtUtcMillis cannot precede pausedAtUtcMillis.',
      );
    }
    if (pause.resumedLocalDate != null &&
        pause.resumedLocalDate! < pause.pausedLocalDate) {
      throw const DomainValidationException(
        'HabitPauseRecord resumedLocalDate cannot precede pausedLocalDate.',
      );
    }
  }
}
