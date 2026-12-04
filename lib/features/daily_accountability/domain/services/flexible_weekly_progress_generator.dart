import '../../../../core/utils/local_date.dart';
import '../../../resolutions/domain/entities/resolution.dart';
import '../../../resolutions/domain/entities/resolution_pause_record.dart';
import '../../../resolutions/domain/entities/resolution_schedule.dart';
import '../enums/activity_log_event_type.dart';
import '../enums/activity_source_type.dart';
import '../policies/generation_window_policy.dart';
import '../repositories/daily_accountability_repository.dart';
import '../value_objects/daily_task_source_key.dart';

/// Computes deduplicated [FlexibleWeeklyProgress] buckets for active flexible
/// weekly Resolutions without fabricating daily tasks (`Decision 1`).
final class FlexibleWeeklyProgressGenerator {
  const FlexibleWeeklyProgressGenerator(this._dailyRepository);

  final DailyAccountabilityRepository _dailyRepository;

  Future<List<FlexibleWeeklyProgress>> buildForResolutions({
    required List<
      ({
        Resolution resolution,
        List<ResolutionSchedule> schedules,
        List<ResolutionPauseRecord> pauseHistory,
      })
    >
    sources,
    required BoundedDateRange window,
    required LocalDate today,
  }) async {
    final weekStarts = GenerationWindowPolicy.weekStartsInRange(window);
    final itemsByKey = <(String, LocalDate), FlexibleWeeklyProgress>{};

    for (final source in sources) {
      final resolution = source.resolution;
      if (resolution.status != ResolutionStatus.active ||
          resolution.startDate == null ||
          source.schedules.isEmpty) {
        continue;
      }

      final activationAnchor = resolution.firstActivatedLocalDate;
      var activeStart = resolution.startDate!;
      if (activationAnchor != null && activationAnchor > activeStart) {
        activeStart = activationAnchor;
      }

      for (final weekMonday in weekStarts) {
        final weekSunday = weekMonday.addDays(6);
        final effectiveStart = activeStart > weekMonday
            ? activeStart
            : weekMonday;
        final endDate = resolution.endDate;
        final effectiveEnd = (endDate != null && endDate < weekSunday)
            ? endDate
            : weekSunday;

        if (effectiveEnd < effectiveStart) continue;

        final slice = _resolveFlexibleWeekSlice(
          schedules: source.schedules,
          pauseHistory: source.pauseHistory,
          fromDate: effectiveStart,
          toDateInclusive: effectiveEnd,
          today: today,
        );
        if (slice == null) continue;

        final logs = await _dailyRepository.getActivityHistoryForSource(
          sourceType: ActivitySourceType.resolution,
          sourceId: resolution.id,
          range: BoundedDateRange(
            fromDate: effectiveStart,
            toDateInclusive: effectiveEnd,
          ),
          limit: 200,
        );

        final completedCount = logs
            .where(
              (log) =>
                  log.isCurrent &&
                  log.eventType == ActivityLogEventType.completed &&
                  slice.eligibleDates.contains(log.loggedLocalDate),
            )
            .length;

        itemsByKey[(resolution.id, weekMonday)] = FlexibleWeeklyProgress(
          resolutionId: resolution.id,
          title: resolution.title,
          weekStartMonday: weekMonday,
          targetCount: slice.targetCount,
          completedCount: completedCount,
        );
      }
    }

    return List<FlexibleWeeklyProgress>.unmodifiable(itemsByKey.values);
  }

  ({int targetCount, Set<LocalDate> eligibleDates})? _resolveFlexibleWeekSlice({
    required List<ResolutionSchedule> schedules,
    required List<ResolutionPauseRecord> pauseHistory,
    required LocalDate fromDate,
    required LocalDate toDateInclusive,
    required LocalDate today,
  }) {
    final eligibleFlexibleDates = <LocalDate>{};
    ResolutionSchedule? latestActiveSchedule;

    var cursor = fromDate;
    while (cursor <= toDateInclusive) {
      final isPaused = pauseHistory.any(
        (p) => p.containsDate(cursor, today: today),
      );
      if (!isPaused) {
        final active = _latestEffectiveSchedule(schedules, cursor);
        if (active != null) {
          latestActiveSchedule = active;
          if (_isFlexibleSchedule(active)) {
            eligibleFlexibleDates.add(cursor);
          }
        }
      }
      cursor = cursor.addDays(1);
    }

    if (latestActiveSchedule == null ||
        !_isFlexibleSchedule(latestActiveSchedule) ||
        eligibleFlexibleDates.isEmpty) {
      return null;
    }

    return (
      targetCount: latestActiveSchedule.weeklyTargetCount!,
      eligibleDates: Set<LocalDate>.unmodifiable(eligibleFlexibleDates),
    );
  }

  static bool _isFlexibleSchedule(ResolutionSchedule schedule) =>
      schedule.recurrenceType == RecurrenceType.weekly &&
      schedule.weeklyTargetCount != null;

  static ResolutionSchedule? _latestEffectiveSchedule(
    List<ResolutionSchedule> schedules,
    LocalDate date,
  ) {
    ResolutionSchedule? best;
    for (final s in schedules) {
      if (!s.isEffectiveOn(date)) continue;
      if (best == null ||
          s.effectiveFrom > best.effectiveFrom ||
          (s.effectiveFrom == best.effectiveFrom &&
              s.createdAtUtcMillis > best.createdAtUtcMillis)) {
        best = s;
      }
    }
    return best;
  }
}
