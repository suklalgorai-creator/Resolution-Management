import '../../../../core/utils/local_date.dart';
import '../../../../core/utils/weekday_mask.dart';
import '../../../habits/domain/entities/habit.dart';
import '../../../habits/domain/repositories/habit_repository.dart';
import '../../../habits/presentation/providers/habit_action_controller.dart';
import '../../../resolutions/domain/entities/resolution.dart';
import '../../../resolutions/domain/entities/resolution_schedule.dart';
import '../../../resolutions/domain/ports/daily_schedule_sync_port.dart';
import '../../../resolutions/domain/ports/resolution_reminder_port.dart';
import '../../../resolutions/domain/repositories/resolution_repository.dart';
import '../../../resolutions/domain/usecases/create_or_save_draft.dart';
import '../../../resolutions/domain/usecases/edit_resolution.dart';
import '../../../resolutions/domain/usecases/resolution_usecase_helpers.dart';
import 'onboarding_state.dart';

Future<({String id, String title})> persistOnboardingResolution({
  required ResolutionRepository repo,
  required CreateOrSaveDraft createOrSaveDraft,
  required EditResolution editResolution,
  required DailyScheduleSyncPort scheduleSyncPort,
  required ResolutionReminderPort reminderPort,
  required LocalDate today,
  required String resolutionId,
  required OnboardingState state,
  required double parsedTarget,
}) async {
  final trimmedTitle = state.resolutionTitle.trim();
  final trimmedMotivation = state.resolutionMotivation.trim();
  final kind = state.resolutionTargetKind;

  final targetValue = kind == OnboardingTargetKind.duration
      ? null
      : parsedTarget;
  final targetUnit = kind == OnboardingTargetKind.duration ? null : kind.unit;
  final durationMinutes = kind == OnboardingTargetKind.duration
      ? parsedTarget.round().clamp(1, 480)
      : null;
  final schedule = ScheduleInput(
    recurrenceType: RecurrenceType.daily,
    selectedDaysMask: WeekdayMask.allDays,
    expectedDurationMinutes: durationMinutes,
    dailyQuantity: kind == OnboardingTargetKind.count ? 1 : null,
  );

  final existing = await repo.getById(resolutionId);
  if (existing == null) {
    final milestones = kind == OnboardingTargetKind.milestone
        ? List.generate(
            parsedTarget.round().clamp(1, 5),
            (i) => MilestoneInput(
              title: i == 0 ? trimmedTitle : 'Milestone ${i + 1}',
            ),
          )
        : const <MilestoneInput>[];
    final created = await createOrSaveDraft(
      CreateResolutionCommand(
        id: resolutionId,
        title: trimmedTitle,
        motivation: trimmedMotivation.isEmpty ? null : trimmedMotivation,
        category: inferOnboardingResolutionCategory(state.focusAreas),
        startDate: today,
        targetValue: targetValue,
        targetUnit: targetUnit,
        schedule: schedule,
        milestones: milestones,
        activateImmediately: true,
      ),
    );
    return (id: created.id, title: created.title);
  }

  if (state.resolutionNeedsSyncRetry &&
      state.savedResolutionSignature == state.currentResolutionSignature) {
    final existingSchedule = await repo.getCurrentSchedule(existing.id);
    await ResolutionUseCaseHelpers.syncActiveTasksAndReminders(
      resolution: existing,
      schedule: existingSchedule,
      today: today,
      scheduleSyncPort: scheduleSyncPort,
      reminderPort: reminderPort,
    );
    return (id: existing.id, title: existing.title);
  }

  final updated = await editResolution(
    EditResolutionCommand(
      resolutionId: resolutionId,
      title: trimmedTitle,
      motivation: trimmedMotivation.isEmpty ? null : trimmedMotivation,
      clearMotivation: trimmedMotivation.isEmpty,
      targetValue: targetValue,
      clearTarget: targetValue == null,
      targetUnit: targetUnit,
      schedule: schedule,
    ),
  );
  return (id: updated.id, title: updated.title);
}

Future<Habit> persistOnboardingHabit({
  required HabitRepository habitRepo,
  required HabitActionController controller,
  required String habitId,
  required OnboardingState state,
}) async {
  final existingHabit =
      state.savedHabit ?? await habitRepo.getHabitById(habitId);
  return controller.saveHabit(
    existing: existingHabit,
    habitId: habitId,
    input: HabitFormInput(
      title: state.habitTitle.trim(),
      category: inferOnboardingHabitCategory(state.focusAreas),
      recurrenceType: state.habitRecurrenceType,
      selectedDaysMask: state.habitSelectedDaysMask,
      intervalDays:
          state.habitRecurrenceType == HabitRecurrenceType.customInterval
          ? state.habitIntervalDays
          : null,
    ),
  );
}

ResolutionCategory inferOnboardingResolutionCategory(Set<String> areas) {
  if (areas.contains('Health & Energy')) {
    return ResolutionCategory.healthFitness;
  }
  if (areas.contains('Deep Work')) return ResolutionCategory.career;
  if (areas.contains('Learning')) return ResolutionCategory.education;
  if (areas.contains('Personal Finance')) return ResolutionCategory.finance;
  return ResolutionCategory.personalDevelopment;
}

HabitCategory inferOnboardingHabitCategory(Set<String> areas) {
  if (areas.contains('Health & Energy')) return HabitCategory.healthFitness;
  if (areas.contains('Mindfulness')) return HabitCategory.mindfulness;
  if (areas.contains('Learning')) return HabitCategory.learning;
  if (areas.contains('Deep Work')) return HabitCategory.productivity;
  if (areas.contains('Personal Finance')) return HabitCategory.finance;
  return HabitCategory.lifestyle;
}
