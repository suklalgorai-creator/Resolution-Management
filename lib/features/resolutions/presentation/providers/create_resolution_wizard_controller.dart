import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_error_mapper.dart';
import '../../../../core/utils/local_date.dart';
import '../../domain/entities/resolution.dart';
import '../../domain/entities/resolution_schedule.dart';
import '../../domain/usecases/create_or_save_draft.dart';
import '../providers/resolution_providers.dart';

enum WizardDurationMode { preset, customDate, ongoing }

@immutable
final class CreationWizardState {
  const CreationWizardState({
    this.stepIndex = 0,
    this.title = '',
    this.description = '',
    this.motivation = '',
    this.category = ResolutionCategory.personalDevelopment,
    this.priority = ResolutionPriority.medium,
    this.durationMode = WizardDurationMode.preset,
    required this.startDate,
    this.presetDays = 90,
    this.customEndDate,
    this.hasTarget = false,
    this.targetValueText = '',
    this.targetUnit = 'Sessions',
    this.customUnitText = '',
    this.milestones = const [],
    this.recurrenceType = RecurrenceType.daily,
    this.selectedDaysMask = ResolutionSchedule.allDaysMask,
    this.weeklyTargetCount = 3,
    this.intervalDays = 2,
    this.expectedDurationText = '',
    this.dailyQuantityText = '',
    this.remindersEnabled = false,
    this.preferredTimeMinutes = 9 * 60,
    this.deadlineReminderDaysBefore,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final int stepIndex;
  final String title;
  final String description;
  final String motivation;
  final ResolutionCategory category;
  final ResolutionPriority priority;
  final WizardDurationMode durationMode;
  final LocalDate startDate;
  final int presetDays;
  final LocalDate? customEndDate;
  final bool hasTarget;
  final String targetValueText;
  final String targetUnit;
  final String customUnitText;
  final List<String> milestones;
  final RecurrenceType recurrenceType;
  final int selectedDaysMask;
  final int weeklyTargetCount;
  final int intervalDays;
  final String expectedDurationText;
  final String dailyQuantityText;
  final bool remindersEnabled;
  final int preferredTimeMinutes;
  final int? deadlineReminderDaysBefore;
  final bool isSubmitting;
  final String? errorMessage;

  static const int totalSteps = 7;

  bool get canSaveDraft => title.trim().isNotEmpty && !isSubmitting;

  LocalDate? get computedEndDate {
    return switch (durationMode) {
      WizardDurationMode.preset => startDate.addDays(presetDays - 1),
      WizardDurationMode.customDate => customEndDate ?? startDate.addDays(29),
      WizardDurationMode.ongoing => null,
    };
  }

  String get effectiveTargetUnit {
    if (targetUnit == 'Custom') {
      return customUnitText.trim();
    }
    return targetUnit;
  }

  CreationWizardState copyWith({
    int? stepIndex,
    String? title,
    String? description,
    String? motivation,
    ResolutionCategory? category,
    ResolutionPriority? priority,
    WizardDurationMode? durationMode,
    LocalDate? startDate,
    int? presetDays,
    Object? customEndDate = _wizardSentinel,
    bool? hasTarget,
    String? targetValueText,
    String? targetUnit,
    String? customUnitText,
    List<String>? milestones,
    RecurrenceType? recurrenceType,
    int? selectedDaysMask,
    int? weeklyTargetCount,
    int? intervalDays,
    String? expectedDurationText,
    String? dailyQuantityText,
    bool? remindersEnabled,
    int? preferredTimeMinutes,
    Object? deadlineReminderDaysBefore = _wizardSentinel,
    bool? isSubmitting,
    Object? errorMessage = _wizardSentinel,
  }) {
    return CreationWizardState(
      stepIndex: stepIndex ?? this.stepIndex,
      title: title ?? this.title,
      description: description ?? this.description,
      motivation: motivation ?? this.motivation,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      durationMode: durationMode ?? this.durationMode,
      startDate: startDate ?? this.startDate,
      presetDays: presetDays ?? this.presetDays,
      customEndDate: identical(customEndDate, _wizardSentinel)
          ? this.customEndDate
          : customEndDate as LocalDate?,
      hasTarget: hasTarget ?? this.hasTarget,
      targetValueText: targetValueText ?? this.targetValueText,
      targetUnit: targetUnit ?? this.targetUnit,
      customUnitText: customUnitText ?? this.customUnitText,
      milestones: milestones ?? this.milestones,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      selectedDaysMask: selectedDaysMask ?? this.selectedDaysMask,
      weeklyTargetCount: weeklyTargetCount ?? this.weeklyTargetCount,
      intervalDays: intervalDays ?? this.intervalDays,
      expectedDurationText: expectedDurationText ?? this.expectedDurationText,
      dailyQuantityText: dailyQuantityText ?? this.dailyQuantityText,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      preferredTimeMinutes: preferredTimeMinutes ?? this.preferredTimeMinutes,
      deadlineReminderDaysBefore:
          identical(deadlineReminderDaysBefore, _wizardSentinel)
          ? this.deadlineReminderDaysBefore
          : deadlineReminderDaysBefore as int?,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: identical(errorMessage, _wizardSentinel)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }
}

const Object _wizardSentinel = Object();

final creationWizardProvider =
    NotifierProvider.autoDispose<CreationWizardNotifier, CreationWizardState>(
      CreationWizardNotifier.new,
    );

final class CreationWizardNotifier extends Notifier<CreationWizardState> {
  @override
  CreationWizardState build() {
    final today = ref.read(appClockProvider).todayLocal();
    return CreationWizardState(startDate: today);
  }

  void setStep(int step) {
    state = state.copyWith(
      stepIndex: step.clamp(0, CreationWizardState.totalSteps - 1),
      errorMessage: null,
    );
  }

  void nextStep() {
    if (state.stepIndex == 0 && state.title.trim().isEmpty) {
      state = state.copyWith(
        errorMessage: 'Please enter a resolution title to continue.',
      );
      return;
    }
    setStep(state.stepIndex + 1);
  }

  void previousStep() {
    setStep(state.stepIndex - 1);
  }

  void setTitle(String value) =>
      state = state.copyWith(title: value, errorMessage: null);

  void setDescription(String value) =>
      state = state.copyWith(description: value);

  void setMotivation(String value) => state = state.copyWith(motivation: value);

  void setCategory(ResolutionCategory value) =>
      state = state.copyWith(category: value);

  void setPriority(ResolutionPriority value) =>
      state = state.copyWith(priority: value);

  void setDurationMode(WizardDurationMode mode) =>
      state = state.copyWith(durationMode: mode, errorMessage: null);

  void setStartDate(LocalDate date) =>
      state = state.copyWith(startDate: date, errorMessage: null);

  void setPresetDays(int days) => state = state.copyWith(
    durationMode: WizardDurationMode.preset,
    presetDays: days,
    errorMessage: null,
  );

  void setCustomEndDate(LocalDate date) => state = state.copyWith(
    durationMode: WizardDurationMode.customDate,
    customEndDate: date,
    errorMessage: null,
  );

  void setHasTarget(bool value) =>
      state = state.copyWith(hasTarget: value, errorMessage: null);

  void setTargetValueText(String value) =>
      state = state.copyWith(targetValueText: value, errorMessage: null);

  void setTargetUnit(String unit) =>
      state = state.copyWith(targetUnit: unit, errorMessage: null);

  void setCustomUnitText(String unit) =>
      state = state.copyWith(customUnitText: unit, errorMessage: null);

  void addMilestone(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    state = state.copyWith(milestones: [...state.milestones, trimmed]);
  }

  void removeMilestoneAt(int index) {
    final next = [...state.milestones]..removeAt(index);
    state = state.copyWith(milestones: next);
  }

  void setRecurrenceType(RecurrenceType type) {
    final defaultMask = switch (type) {
      RecurrenceType.daily => ResolutionSchedule.allDaysMask,
      RecurrenceType.selectedWeekdays =>
        state.selectedDaysMask == 0
            ? ResolutionSchedule.mondayMask |
                  ResolutionSchedule.wednesdayMask |
                  ResolutionSchedule.fridayMask
            : state.selectedDaysMask,
      RecurrenceType.weekly =>
        state.selectedDaysMask == 0
            ? ResolutionSchedule.mondayMask
            : state.selectedDaysMask,
      RecurrenceType.customInterval => 0,
    };
    state = state.copyWith(
      recurrenceType: type,
      selectedDaysMask: defaultMask,
      errorMessage: null,
    );
  }

  void toggleWeekdayBit(int bit) {
    final nextMask = state.selectedDaysMask ^ bit;
    if (nextMask == 0) return;
    state = state.copyWith(selectedDaysMask: nextMask);
  }

  void setWeeklyTargetCount(int count) =>
      state = state.copyWith(weeklyTargetCount: count.clamp(1, 7));

  void setIntervalDays(int days) =>
      state = state.copyWith(intervalDays: days.clamp(1, 365));

  void setExpectedDurationText(String value) =>
      state = state.copyWith(expectedDurationText: value);

  void setDailyQuantityText(String value) =>
      state = state.copyWith(dailyQuantityText: value);

  void setRemindersEnabled(bool value) =>
      state = state.copyWith(remindersEnabled: value);

  void setPreferredTimeMinutes(int minutes) =>
      state = state.copyWith(preferredTimeMinutes: minutes);

  void setDeadlineReminderDaysBefore(int? days) =>
      state = state.copyWith(deadlineReminderDaysBefore: days);

  Future<Resolution?> submit({required bool activate}) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);

    try {
      final parsedTarget = state.hasTarget
          ? double.tryParse(state.targetValueText.trim())
          : null;
      if (state.hasTarget && (parsedTarget == null || parsedTarget <= 0)) {
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: 'Enter a valid numeric target greater than zero.',
        );
        return null;
      }

      final expectedMinutes = int.tryParse(state.expectedDurationText.trim());
      final dailyQty = double.tryParse(state.dailyQuantityText.trim());

      final schedule = ScheduleInput(
        recurrenceType: state.recurrenceType,
        selectedDaysMask: state.selectedDaysMask,
        intervalDays: state.recurrenceType == RecurrenceType.customInterval
            ? state.intervalDays
            : null,
        weeklyTargetCount: state.recurrenceType == RecurrenceType.weekly
            ? state.weeklyTargetCount
            : null,
        preferredTimeMinutes: state.remindersEnabled
            ? state.preferredTimeMinutes
            : null,
        expectedDurationMinutes:
            (expectedMinutes != null && expectedMinutes > 0)
            ? expectedMinutes
            : null,
        dailyQuantity: (dailyQty != null && dailyQty > 0) ? dailyQty : null,
        remindersEnabled: state.remindersEnabled,
      );

      final createUseCase = ref.read(createOrSaveDraftProvider);
      final id = ref.read(uuidGeneratorProvider).v7();

      final created = await createUseCase(
        CreateResolutionCommand(
          id: id,
          title: state.title,
          description: state.description.trim().isEmpty
              ? null
              : state.description.trim(),
          motivation: state.motivation.trim().isEmpty
              ? null
              : state.motivation.trim(),
          category: state.category,
          priority: state.priority,
          startDate: state.startDate,
          endDate: state.computedEndDate,
          targetValue: parsedTarget,
          targetUnit: state.hasTarget ? state.effectiveTargetUnit : null,
          deadlineReminderDaysBefore: state.deadlineReminderDaysBefore,
          schedule: schedule,
          milestones: state.milestones
              .map((m) => MilestoneInput(title: m))
              .toList(growable: false),
          activateImmediately: activate,
        ),
      );

      state = state.copyWith(isSubmitting: false);
      return created;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: AppErrorMapper.toUserMessage(
          e,
          fallback: 'Unable to save resolution. Please try again.',
        ),
      );
      return null;
    }
  }
}
