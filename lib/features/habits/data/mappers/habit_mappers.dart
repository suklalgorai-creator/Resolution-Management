import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/local_date.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_pause_record.dart';

extension HabitRowMapper on HabitRow {
  Habit toDomain() => Habit(
    id: id,
    ownerId: ownerId,
    title: title,
    description: description,
    category: HabitCategory.fromStorageKey(category),
    status: HabitStatus.fromStorageKey(status),
    preArchiveStatus: preArchiveStatus == null
        ? null
        : HabitStatus.fromStorageKey(preArchiveStatus!),
    targetQuantity: targetQuantity,
    quantityUnit: quantityUnit,
    startDate: LocalDate.parse(startDate),
    recurrenceType: HabitRecurrenceType.fromStorageKey(recurrenceType),
    selectedDaysMask: selectedDaysMask,
    intervalDays: intervalDays,
    intervalAnchorDate: intervalAnchorDate == null
        ? null
        : LocalDate.parse(intervalAnchorDate!),
    preferredTimeMinutes: preferredTimeMinutes,
    expectedDurationMinutes: expectedDurationMinutes,
    remindersEnabled: remindersEnabled == 1,
    reminderDaysMask: reminderDaysMask,
    reminderOffsetMinutes: reminderOffsetMinutes,
    timezone: timezone,
    createdAtUtcMillis: createdAt,
    updatedAtUtcMillis: updatedAt,
    archivedAtUtcMillis: archivedAt,
    archivedLocalDate: archivedLocalDate == null
        ? null
        : LocalDate.parse(archivedLocalDate!),
  );
}

extension HabitDomainMapper on Habit {
  HabitsCompanion toCompanion() => HabitsCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    title: Value(title),
    description: Value(description),
    category: Value(category.storageKey),
    status: Value(status.storageKey),
    preArchiveStatus: Value(preArchiveStatus?.storageKey),
    targetQuantity: Value(targetQuantity),
    quantityUnit: Value(quantityUnit),
    startDate: Value(startDate.toIsoString()),
    recurrenceType: Value(recurrenceType.storageKey),
    selectedDaysMask: Value(selectedDaysMask),
    intervalDays: Value(intervalDays),
    intervalAnchorDate: Value(intervalAnchorDate?.toIsoString()),
    preferredTimeMinutes: Value(preferredTimeMinutes),
    expectedDurationMinutes: Value(expectedDurationMinutes),
    remindersEnabled: Value(remindersEnabled ? 1 : 0),
    reminderDaysMask: Value(reminderDaysMask),
    reminderOffsetMinutes: Value(reminderOffsetMinutes),
    timezone: Value(timezone),
    createdAt: Value(createdAtUtcMillis),
    updatedAt: Value(updatedAtUtcMillis),
    archivedAt: Value(archivedAtUtcMillis),
    archivedLocalDate: Value(archivedLocalDate?.toIsoString()),
  );
}

extension HabitPauseRowMapper on HabitPauseRow {
  HabitPauseRecord toDomain() => HabitPauseRecord(
    id: id,
    habitId: habitId,
    pausedAtUtcMillis: pausedAt,
    pausedLocalDate: LocalDate.parse(pausedLocalDate),
    resumedAtUtcMillis: resumedAt,
    resumedLocalDate: resumedLocalDate == null
        ? null
        : LocalDate.parse(resumedLocalDate!),
    reason: reason,
  );
}

extension HabitPauseDomainMapper on HabitPauseRecord {
  HabitPauseHistoryCompanion toCompanion() => HabitPauseHistoryCompanion(
    id: Value(id),
    habitId: Value(habitId),
    pausedAt: Value(pausedAtUtcMillis),
    pausedLocalDate: Value(pausedLocalDate.toIsoString()),
    resumedAt: Value(resumedAtUtcMillis),
    resumedLocalDate: Value(resumedLocalDate?.toIsoString()),
    reason: Value(reason),
  );
}
