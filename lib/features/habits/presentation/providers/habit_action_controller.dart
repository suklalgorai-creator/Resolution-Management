import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/sync/habit_lifecycle_providers.dart';
import '../../../../core/utils/weekday_mask.dart';
import '../../../resolutions/presentation/providers/resolution_providers.dart';
import '../../domain/entities/habit.dart';
import '../../domain/usecases/archive_habit.dart';
import '../../domain/usecases/pause_habit.dart';
import '../../domain/usecases/resume_habit.dart';
import '../../domain/usecases/unarchive_habit.dart';
import '../../domain/validators/habit_validator.dart';

/// Scoped Habit creation/editing input strictly matching existing [Habit] domain
/// fields (`HabitValidator` rules; resolution-linking and flexible weekly
/// targets remain deferred pending owner decision).
final class HabitFormInput {
  const HabitFormInput({
    required this.title,
    this.description,
    required this.category,
    required this.recurrenceType,
    this.selectedDaysMask = WeekdayMask.allDays,
    this.intervalDays,
    this.targetQuantity,
    this.quantityUnit,
    this.expectedDurationMinutes,
    this.preferredTimeMinutes,
    this.remindersEnabled = false,
  });

  final String title;
  final String? description;
  final HabitCategory category;
  final HabitRecurrenceType recurrenceType;
  final int selectedDaysMask;
  final int? intervalDays;
  final double? targetQuantity;
  final String? quantityUnit;
  final int? expectedDurationMinutes;
  final int? preferredTimeMinutes;
  final bool remindersEnabled;
}

final habitActionControllerProvider = Provider<HabitActionController>(
  (ref) => HabitActionController(ref),
);

/// Executes Habit lifecycle transitions and validated Create/Edit saves while
/// keeping Daily Accountability task generation atomically synchronized.
final class HabitActionController {
  const HabitActionController(this._ref);

  final Ref _ref;

  Future<void> pauseHabit(String habitId, {String? reason}) => _ref.read(
    pauseHabitProvider,
  )(PauseHabitCommand(habitId: habitId, reason: reason));

  Future<void> resumeHabit(String habitId) =>
      _ref.read(resumeHabitProvider)(ResumeHabitCommand(habitId: habitId));

  Future<void> archiveHabit(String habitId) =>
      _ref.read(archiveHabitProvider)(ArchiveHabitCommand(habitId: habitId));

  Future<void> unarchiveHabit(String habitId) => _ref.read(
    unarchiveHabitProvider,
  )(UnarchiveHabitCommand(habitId: habitId));

  Future<Habit> saveHabit({
    Habit? existing,
    String? habitId,
    required HabitFormInput input,
  }) async {
    final clock = _ref.read(appClockProvider);
    final uuid = _ref.read(uuidGeneratorProvider);
    final repo = _ref.read(habitRepositoryProvider);
    final syncPort = _ref.read(habitScheduleSyncPortProvider);

    final trimmedDesc = input.description?.trim();
    final trimmedUnit = input.quantityUnit?.trim();
    final effectiveMask =
        input.recurrenceType == HabitRecurrenceType.selectedWeekdays
        ? input.selectedDaysMask
        : WeekdayMask.allDays;
    final effectiveInterval =
        input.recurrenceType == HabitRecurrenceType.customInterval
        ? input.intervalDays
        : null;

    return syncPort.runSerializedMutation(() {
      return repo.runInTransaction(() async {
        final today = clock.todayLocal();
        final nowUtcMillis = clock.nowUtc().millisecondsSinceEpoch;
        final startDate = existing?.startDate ?? today;

        final habit = Habit(
          id: existing?.id ?? habitId ?? uuid.v7(),
          ownerId: existing?.ownerId,
          title: input.title.trim(),
          description: (trimmedDesc == null || trimmedDesc.isEmpty)
              ? null
              : trimmedDesc,
          category: input.category,
          status: existing?.status ?? HabitStatus.active,
          preArchiveStatus: existing?.preArchiveStatus,
          targetQuantity: input.targetQuantity,
          quantityUnit: input.targetQuantity == null
              ? null
              : (trimmedUnit == null || trimmedUnit.isEmpty
                    ? null
                    : trimmedUnit),
          startDate: startDate,
          recurrenceType: input.recurrenceType,
          selectedDaysMask: effectiveMask,
          intervalDays: effectiveInterval,
          intervalAnchorDate:
              input.recurrenceType == HabitRecurrenceType.customInterval
              ? (existing?.intervalAnchorDate ?? startDate)
              : null,
          preferredTimeMinutes: input.preferredTimeMinutes,
          expectedDurationMinutes: input.expectedDurationMinutes,
          remindersEnabled: input.remindersEnabled,
          reminderDaysMask: existing?.reminderDaysMask,
          reminderOffsetMinutes: existing?.reminderOffsetMinutes ?? 0,
          timezone: existing?.timezone ?? clock.currentTimezoneName(),
          createdAtUtcMillis: existing?.createdAtUtcMillis ?? nowUtcMillis,
          updatedAtUtcMillis: nowUtcMillis,
          archivedAtUtcMillis: existing?.archivedAtUtcMillis,
          archivedLocalDate: existing?.archivedLocalDate,
        );

        HabitValidator.validateHabit(habit);
        await repo.saveHabit(habit);
        await syncPort.syncHabitFromDate(
          habit: habit,
          fromDate: today,
          nowUtcMillis: nowUtcMillis,
        );
        return habit;
      });
    });
  }
}
