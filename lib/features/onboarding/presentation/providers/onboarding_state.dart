import 'package:flutter/foundation.dart';

import '../../../../core/utils/weekday_mask.dart';
import '../../../habits/domain/entities/habit.dart';

enum OnboardingTargetKind {
  count('Count', 'items', '12'),
  duration('Duration', 'min / day', '20'),
  milestone('Milestone-based', 'milestones', '3');

  const OnboardingTargetKind(this.label, this.unit, this.defaultTarget);
  final String label;
  final String unit;
  final String defaultTarget;
}

@immutable
final class OnboardingState {
  const OnboardingState({
    this.currentStep = 0,
    this.isRestoringDrafts = false,
    this.focusAreas = const <String>{},
    this.assistantTone = 'Gentle & Encouraging',
    this.resolutionTitle = '',
    this.resolutionMotivation = '',
    this.resolutionTargetKind = OnboardingTargetKind.count,
    this.resolutionTargetText = '12',
    this.pendingResolutionId,
    this.savedResolutionId,
    this.savedResolutionTitle,
    this.savedResolutionSignature,
    this.resolutionNeedsSyncRetry = false,
    this.resolutionError,
    this.isSavingResolution = false,
    this.habitTitle = '',
    this.habitRecurrenceType = HabitRecurrenceType.daily,
    this.habitSelectedDaysMask = WeekdayMask.allDays,
    this.habitIntervalDays = 2,
    this.pendingHabitId,
    this.savedHabit,
    this.habitError,
    this.isSavingHabit = false,
    this.isCompleting = false,
    this.completionError,
  });

  static const int totalNumberedSteps = 7;

  /// `0` = Welcome entry; `1..7` = numbered onboarding steps (`1 of 7` .. `7 of 7`).
  final int currentStep;
  final bool isRestoringDrafts;

  /// Temporary in-memory selections (never persisted per Batch 7 decision #1).
  final Set<String> focusAreas;
  final String assistantTone;

  final String resolutionTitle;
  final String resolutionMotivation;
  final OnboardingTargetKind resolutionTargetKind;
  final String resolutionTargetText;
  final String? pendingResolutionId;
  final String? savedResolutionId;
  final String? savedResolutionTitle;
  final String? savedResolutionSignature;
  final bool resolutionNeedsSyncRetry;
  final String? resolutionError;
  final bool isSavingResolution;

  final String habitTitle;
  final HabitRecurrenceType habitRecurrenceType;
  final int habitSelectedDaysMask;
  final int habitIntervalDays;
  final String? pendingHabitId;
  final Habit? savedHabit;
  final String? habitError;
  final bool isSavingHabit;

  final bool isCompleting;
  final String? completionError;

  String get currentResolutionSignature =>
      '${resolutionTitle.trim()}|${resolutionMotivation.trim()}|'
      '${resolutionTargetKind.name}|${resolutionTargetText.trim()}';

  OnboardingState copyWith({
    int? currentStep,
    bool? isRestoringDrafts,
    Set<String>? focusAreas,
    String? assistantTone,
    String? resolutionTitle,
    String? resolutionMotivation,
    OnboardingTargetKind? resolutionTargetKind,
    String? resolutionTargetText,
    String? pendingResolutionId,
    bool clearPendingResolutionId = false,
    String? savedResolutionId,
    String? savedResolutionTitle,
    String? savedResolutionSignature,
    bool? resolutionNeedsSyncRetry,
    String? resolutionError,
    bool clearResolutionError = false,
    bool? isSavingResolution,
    String? habitTitle,
    HabitRecurrenceType? habitRecurrenceType,
    int? habitSelectedDaysMask,
    int? habitIntervalDays,
    String? pendingHabitId,
    bool clearPendingHabitId = false,
    Habit? savedHabit,
    String? habitError,
    bool clearHabitError = false,
    bool? isSavingHabit,
    bool? isCompleting,
    String? completionError,
    bool clearCompletionError = false,
  }) {
    return OnboardingState(
      currentStep: currentStep ?? this.currentStep,
      isRestoringDrafts: isRestoringDrafts ?? this.isRestoringDrafts,
      focusAreas: focusAreas ?? this.focusAreas,
      assistantTone: assistantTone ?? this.assistantTone,
      resolutionTitle: resolutionTitle ?? this.resolutionTitle,
      resolutionMotivation: resolutionMotivation ?? this.resolutionMotivation,
      resolutionTargetKind: resolutionTargetKind ?? this.resolutionTargetKind,
      resolutionTargetText: resolutionTargetText ?? this.resolutionTargetText,
      pendingResolutionId: clearPendingResolutionId
          ? null
          : (pendingResolutionId ?? this.pendingResolutionId),
      savedResolutionId: savedResolutionId ?? this.savedResolutionId,
      savedResolutionTitle: savedResolutionTitle ?? this.savedResolutionTitle,
      savedResolutionSignature:
          savedResolutionSignature ?? this.savedResolutionSignature,
      resolutionNeedsSyncRetry:
          resolutionNeedsSyncRetry ?? this.resolutionNeedsSyncRetry,
      resolutionError: clearResolutionError
          ? null
          : (resolutionError ?? this.resolutionError),
      isSavingResolution: isSavingResolution ?? this.isSavingResolution,
      habitTitle: habitTitle ?? this.habitTitle,
      habitRecurrenceType: habitRecurrenceType ?? this.habitRecurrenceType,
      habitSelectedDaysMask:
          habitSelectedDaysMask ?? this.habitSelectedDaysMask,
      habitIntervalDays: habitIntervalDays ?? this.habitIntervalDays,
      pendingHabitId: clearPendingHabitId
          ? null
          : (pendingHabitId ?? this.pendingHabitId),
      savedHabit: savedHabit ?? this.savedHabit,
      habitError: clearHabitError ? null : (habitError ?? this.habitError),
      isSavingHabit: isSavingHabit ?? this.isSavingHabit,
      isCompleting: isCompleting ?? this.isCompleting,
      completionError: clearCompletionError
          ? null
          : (completionError ?? this.completionError),
    );
  }
}
