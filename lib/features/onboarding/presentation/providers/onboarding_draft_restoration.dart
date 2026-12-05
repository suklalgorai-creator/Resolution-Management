import '../../../../core/preferences/app_preferences.dart';
import '../../../../core/utils/local_date.dart';
import '../../../daily_accountability/domain/enums/activity_source_type.dart';
import '../../../daily_accountability/domain/repositories/daily_accountability_repository.dart';
import '../../../daily_accountability/domain/value_objects/daily_task_source_key.dart';
import '../../../habits/domain/entities/habit.dart';
import '../../../habits/domain/repositories/habit_repository.dart';
import '../../../resolutions/domain/entities/resolution.dart';
import '../../../resolutions/domain/entities/resolution_schedule.dart';
import '../../../resolutions/domain/repositories/resolution_repository.dart';
import 'onboarding_state.dart';

final class RestoredOnboardingDrafts {
  const RestoredOnboardingDrafts({
    this.resolution,
    this.resolutionSchedule,
    this.resolutionTargetKind = OnboardingTargetKind.count,
    this.resolutionTargetText = '12',
    this.resolutionNeedsSyncRetry = false,
    this.habit,
  });

  final Resolution? resolution;
  final ResolutionSchedule? resolutionSchedule;
  final OnboardingTargetKind resolutionTargetKind;
  final String resolutionTargetText;
  final bool resolutionNeedsSyncRetry;
  final Habit? habit;
}

/// Restores onboarding-created Resolution and Habit independently by exact
/// persisted draft IDs (`app.onboarding_draft_resolution_id` and
/// `app.onboarding_draft_habit_id`), never inferring ownership from generic rows.
Future<RestoredOnboardingDrafts> loadOnboardingDraftRestoration({
  required AppPreferencesStore prefs,
  required ResolutionRepository resolutionRepo,
  required HabitRepository habitRepo,
  required DailyAccountabilityRepository dailyRepo,
  required LocalDate today,
}) async {
  Resolution? restoredRes;
  ResolutionSchedule? restoredSchedule;
  var targetKind = OnboardingTargetKind.count;
  var targetText = OnboardingTargetKind.count.defaultTarget;
  var needsSyncRetry = false;

  final draftResId = safeReadDraftId(prefs.getOnboardingDraftResolutionId);
  if (draftResId != null) {
    try {
      final candidate = await resolutionRepo.getById(draftResId);
      if (candidate == null || !_isEligibleOnboardingResolution(candidate)) {
        await _safeClear(() => prefs.setOnboardingDraftResolutionId(null));
      } else {
        restoredRes = candidate;
        restoredSchedule = await resolutionRepo.getCurrentSchedule(
          candidate.id,
        );
        (targetKind, targetText) = _inferTargetFields(
          candidate,
          restoredSchedule,
        );
        if (candidate.status == ResolutionStatus.active &&
            restoredSchedule != null) {
          final tasks = await dailyRepo.getTasksForSourceInRange(
            sourceType: ActivitySourceType.resolution,
            sourceId: candidate.id,
            range: BoundedDateRange(
              fromDate: today,
              toDateInclusive: today.addDays(13),
            ),
          );
          needsSyncRetry = tasks.isEmpty;
        }
      }
    } catch (_) {
      restoredRes = null;
    }
  }

  Habit? restoredHabit;
  final draftHabitId = safeReadDraftId(prefs.getOnboardingDraftHabitId);
  if (draftHabitId != null) {
    try {
      final candidateHabit = await habitRepo.getHabitById(draftHabitId);
      if (candidateHabit == null ||
          !_isEligibleOnboardingHabit(candidateHabit)) {
        await _safeClear(() => prefs.setOnboardingDraftHabitId(null));
      } else {
        restoredHabit = candidateHabit;
      }
    } catch (_) {
      restoredHabit = null;
    }
  }

  return RestoredOnboardingDrafts(
    resolution: restoredRes,
    resolutionSchedule: restoredSchedule,
    resolutionTargetKind: targetKind,
    resolutionTargetText: targetText,
    resolutionNeedsSyncRetry: needsSyncRetry,
    habit: restoredHabit,
  );
}

bool _isEligibleOnboardingResolution(Resolution resolution) =>
    resolution.status != ResolutionStatus.archived &&
    !resolution.status.isTerminal;

bool _isEligibleOnboardingHabit(Habit habit) =>
    habit.status != HabitStatus.archived;

String? safeReadDraftId(String? Function() reader) {
  try {
    final value = reader()?.trim();
    return (value == null || value.isEmpty) ? null : value;
  } catch (_) {
    return null;
  }
}

Future<void> _safeClear(Future<void> Function() action) async {
  try {
    await action();
  } catch (_) {
    // Ignore best-effort cleanup failure of stale missing draft keys.
  }
}

(OnboardingTargetKind, String) _inferTargetFields(
  Resolution resolution,
  ResolutionSchedule? schedule,
) {
  if (resolution.targetUnit == OnboardingTargetKind.milestone.unit) {
    final val = resolution.targetValue?.round();
    return (
      OnboardingTargetKind.milestone,
      (val != null && val > 0)
          ? '$val'
          : OnboardingTargetKind.milestone.defaultTarget,
    );
  }
  if (resolution.targetUnit == null &&
      schedule?.expectedDurationMinutes != null) {
    return (
      OnboardingTargetKind.duration,
      '${schedule!.expectedDurationMinutes}',
    );
  }
  final count = resolution.targetValue?.round();
  return (
    OnboardingTargetKind.count,
    (count != null && count > 0)
        ? '$count'
        : OnboardingTargetKind.count.defaultTarget,
  );
}
