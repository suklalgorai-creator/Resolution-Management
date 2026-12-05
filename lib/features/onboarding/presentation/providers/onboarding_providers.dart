import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/preferences/app_preferences.dart';
import '../../../daily_accountability/presentation/providers/daily_accountability_providers.dart';
import '../../../habits/domain/entities/habit.dart';
import '../../../habits/presentation/providers/habit_action_controller.dart';
import '../../../habits/presentation/providers/habit_providers.dart';
import '../../../resolutions/domain/entities/resolution.dart';
import '../../../resolutions/presentation/providers/resolution_providers.dart';
import 'onboarding_draft_restoration.dart';
import 'onboarding_gate_provider.dart';
import 'onboarding_save_helpers.dart';
import 'onboarding_state.dart';

export 'onboarding_gate_provider.dart';
export 'onboarding_state.dart';

final onboardingFlowProvider =
    NotifierProvider.autoDispose<OnboardingFlowController, OnboardingState>(
      OnboardingFlowController.new,
    );

/// Coordinates onboarding navigation, temporary Step 2 state, durable draft
/// ID persistence/restoration, idempotent saves, and gated completion.
final class OnboardingFlowController extends Notifier<OnboardingState> {
  Future<void>? _inFlightRestoration;
  bool _hasAttemptedInitialRestore = false;

  @override
  OnboardingState build() {
    _inFlightRestoration = null;
    _hasAttemptedInitialRestore = false;
    final prefs = ref.read(appPreferencesStoreProvider);
    final isCompleted = ref.read(onboardingCompletedProvider);
    if (isCompleted) {
      _hasAttemptedInitialRestore = true;
      return const OnboardingState();
    }

    final draftResId = safeReadDraftId(prefs.getOnboardingDraftResolutionId);
    final draftHabitId = safeReadDraftId(prefs.getOnboardingDraftHabitId);
    if (draftResId == null && draftHabitId == null) {
      _hasAttemptedInitialRestore = true;
      return const OnboardingState();
    }

    Future.microtask(restoreSavedDrafts);
    return OnboardingState(
      isRestoringDrafts: true,
      pendingResolutionId: draftResId,
      pendingHabitId: draftHabitId,
    );
  }

  /// Restores Resolution and Habit drafts once on startup from exact saved IDs.
  Future<void> restoreSavedDrafts() {
    final existingFuture = _inFlightRestoration;
    if (existingFuture != null) return existingFuture;
    if (_hasAttemptedInitialRestore) return Future<void>.value();
    if (!state.isRestoringDrafts &&
        state.pendingResolutionId == null &&
        state.pendingHabitId == null) {
      _hasAttemptedInitialRestore = true;
      return Future<void>.value();
    }

    _hasAttemptedInitialRestore = true;
    final future = _performRestoreSavedDrafts();
    _inFlightRestoration = future;
    return future;
  }

  Future<void> _performRestoreSavedDrafts() async {
    try {
      final restored = await loadOnboardingDraftRestoration(
        prefs: ref.read(appPreferencesStoreProvider),
        resolutionRepo: ref.read(resolutionRepositoryProvider),
        habitRepo: ref.read(habitRepositoryProvider),
        dailyRepo: ref.read(dailyAccountabilityRepositoryProvider),
        today: ref.read(appClockProvider).todayLocal(),
      );

      var next = state.copyWith(isRestoringDrafts: false);
      final res = restored.resolution;
      if (res != null) {
        final sig =
            '${res.title.trim()}|${(res.motivation ?? '').trim()}|'
            '${restored.resolutionTargetKind.name}|${restored.resolutionTargetText}';
        next = next.copyWith(
          pendingResolutionId: res.id,
          savedResolutionId: res.id,
          savedResolutionTitle: res.title,
          resolutionTitle: res.title,
          resolutionMotivation: res.motivation ?? '',
          resolutionTargetKind: restored.resolutionTargetKind,
          resolutionTargetText: restored.resolutionTargetText,
          savedResolutionSignature: sig,
          resolutionNeedsSyncRetry: restored.resolutionNeedsSyncRetry,
        );
      } else {
        next = next.copyWith(clearPendingResolutionId: true);
      }

      final habit = restored.habit;
      if (habit != null) {
        next = next.copyWith(
          pendingHabitId: habit.id,
          savedHabit: habit,
          habitTitle: habit.title,
          habitRecurrenceType: habit.recurrenceType,
          habitSelectedDaysMask: habit.selectedDaysMask,
          habitIntervalDays: habit.intervalDays ?? 2,
        );
      } else {
        next = next.copyWith(clearPendingHabitId: true);
      }

      state = next;
    } finally {
      _inFlightRestoration = null;
    }
  }

  void nextStep() {
    if (state.currentStep >= OnboardingState.totalNumberedSteps) return;
    state = state.copyWith(
      currentStep: state.currentStep + 1,
      clearResolutionError: true,
      clearHabitError: true,
      clearCompletionError: true,
    );
  }

  void previousStep() {
    if (state.currentStep <= 0) return;
    state = state.copyWith(
      currentStep: state.currentStep - 1,
      clearResolutionError: true,
      clearHabitError: true,
      clearCompletionError: true,
    );
  }

  void toggleFocusArea(String area) {
    final next = Set<String>.from(state.focusAreas);
    if (!next.add(area)) next.remove(area);
    state = state.copyWith(focusAreas: next);
  }

  void setAssistantTone(String tone) =>
      state = state.copyWith(assistantTone: tone);

  void setResolutionTitle(String value) => state = state.copyWith(
    resolutionTitle: value,
    clearResolutionError: true,
  );

  void setResolutionMotivation(String value) =>
      state = state.copyWith(resolutionMotivation: value);

  void setResolutionTargetKind(OnboardingTargetKind kind) {
    final currentKind = state.resolutionTargetKind;
    final shouldResetDefault =
        state.resolutionTargetText.trim().isEmpty ||
        state.resolutionTargetText.trim() == currentKind.defaultTarget;
    state = state.copyWith(
      resolutionTargetKind: kind,
      resolutionTargetText: shouldResetDefault
          ? kind.defaultTarget
          : state.resolutionTargetText,
      clearResolutionError: true,
    );
  }

  void setResolutionTargetText(String value) => state = state.copyWith(
    resolutionTargetText: value,
    clearResolutionError: true,
  );

  void setHabitTitle(String value) =>
      state = state.copyWith(habitTitle: value, clearHabitError: true);

  void setHabitRecurrenceType(HabitRecurrenceType type) =>
      state = state.copyWith(habitRecurrenceType: type, clearHabitError: true);

  void toggleHabitWeekdayBit(int bit) => state = state.copyWith(
    habitSelectedDaysMask: state.habitSelectedDaysMask ^ bit,
    clearHabitError: true,
  );

  void setHabitIntervalDays(int days) {
    if (days >= 1) {
      state = state.copyWith(habitIntervalDays: days, clearHabitError: true);
    }
  }

  Future<bool> saveResolutionAndContinue() async {
    if (state.isSavingResolution) return false;
    final trimmedTitle = state.resolutionTitle.trim();
    if (trimmedTitle.isEmpty || trimmedTitle.length > 120) {
      state = state.copyWith(
        resolutionError: 'Enter a resolution title (1–120 characters).',
      );
      return false;
    }

    final parsedTarget = double.tryParse(state.resolutionTargetText.trim());
    if (parsedTarget == null || parsedTarget <= 0) {
      state = state.copyWith(
        resolutionError: 'Enter a numeric target greater than zero.',
      );
      return false;
    }

    if (state.savedResolutionId != null &&
        !state.resolutionNeedsSyncRetry &&
        state.savedResolutionSignature == state.currentResolutionSignature) {
      nextStep();
      return true;
    }

    final targetResolutionId =
        state.savedResolutionId ??
        state.pendingResolutionId ??
        ref.read(uuidGeneratorProvider).v7();

    state = state.copyWith(
      pendingResolutionId: targetResolutionId,
      isSavingResolution: true,
      clearResolutionError: true,
    );

    final prefs = ref.read(appPreferencesStoreProvider);
    try {
      if (safeReadDraftId(prefs.getOnboardingDraftResolutionId) !=
          targetResolutionId) {
        await prefs.setOnboardingDraftResolutionId(targetResolutionId);
      }
    } catch (_) {
      state = state.copyWith(
        isSavingResolution: false,
        resolutionError:
            'Could not persist your draft setup ID locally. Tap Save & Continue to try again.',
      );
      return false;
    }

    final repo = ref.read(resolutionRepositoryProvider);
    try {
      final result = await persistOnboardingResolution(
        repo: repo,
        createOrSaveDraft: ref.read(createOrSaveDraftProvider),
        editResolution: ref.read(editResolutionProvider),
        scheduleSyncPort: ref.read(dailyScheduleSyncPortProvider),
        reminderPort: ref.read(resolutionReminderPortProvider),
        today: ref.read(appClockProvider).todayLocal(),
        resolutionId: targetResolutionId,
        state: state,
        parsedTarget: parsedTarget,
      );
      state = state.copyWith(
        isSavingResolution: false,
        savedResolutionId: result.id,
        savedResolutionTitle: result.title,
        savedResolutionSignature: state.currentResolutionSignature,
        resolutionNeedsSyncRetry: false,
      );
      nextStep();
      return true;
    } catch (error) {
      Resolution? persisted;
      try {
        persisted = await repo.getById(targetResolutionId);
      } catch (_) {
        persisted = null;
      }

      if (persisted != null) {
        state = state.copyWith(
          isSavingResolution: false,
          savedResolutionId: persisted.id,
          savedResolutionTitle: persisted.title,
          savedResolutionSignature: state.currentResolutionSignature,
          resolutionNeedsSyncRetry: true,
          resolutionError:
              'Resolution was saved, but scheduling daily tasks failed. Tap Save & Continue to retry syncing.',
        );
      } else {
        state = state.copyWith(
          isSavingResolution: false,
          resolutionNeedsSyncRetry: false,
          resolutionError:
              'Could not save your resolution before committing ($error). Please try again.',
        );
      }
      return false;
    }
  }

  Future<bool> saveHabitAndContinue() async {
    if (state.isSavingHabit) return false;
    final trimmedTitle = state.habitTitle.trim();
    if (trimmedTitle.isEmpty || trimmedTitle.length > 120) {
      state = state.copyWith(
        habitError: 'Enter a habit name (1–120 characters).',
      );
      return false;
    }
    if (state.habitRecurrenceType == HabitRecurrenceType.selectedWeekdays &&
        (state.habitSelectedDaysMask & 127) == 0) {
      state = state.copyWith(
        habitError: 'Select at least one weekday for your habit.',
      );
      return false;
    }

    final targetHabitId =
        state.savedHabit?.id ??
        state.pendingHabitId ??
        ref.read(uuidGeneratorProvider).v7();

    state = state.copyWith(
      pendingHabitId: targetHabitId,
      isSavingHabit: true,
      clearHabitError: true,
    );

    final prefs = ref.read(appPreferencesStoreProvider);
    try {
      if (safeReadDraftId(prefs.getOnboardingDraftHabitId) != targetHabitId) {
        await prefs.setOnboardingDraftHabitId(targetHabitId);
      }
    } catch (_) {
      state = state.copyWith(
        isSavingHabit: false,
        habitError:
            'Could not persist your habit draft ID locally. Tap Save & Continue to try again.',
      );
      return false;
    }

    try {
      final saved = await persistOnboardingHabit(
        habitRepo: ref.read(habitRepositoryProvider),
        controller: ref.read(habitActionControllerProvider),
        habitId: targetHabitId,
        state: state,
      );
      state = state.copyWith(isSavingHabit: false, savedHabit: saved);
      nextStep();
      return true;
    } catch (error) {
      state = state.copyWith(
        isSavingHabit: false,
        habitError: 'Could not save your habit: $error',
      );
      return false;
    }
  }

  Future<bool> finishOnboarding() async {
    if (state.isCompleting) return false;
    state = state.copyWith(isCompleting: true, clearCompletionError: true);
    try {
      await ref.read(onboardingCompletedProvider.notifier).completeOnboarding();
      state = state.copyWith(isCompleting: false);
      return true;
    } catch (_) {
      state = state.copyWith(
        isCompleting: false,
        completionError:
            'Could not save onboarding completion locally. Please try again.',
      );
      return false;
    }
  }
}
