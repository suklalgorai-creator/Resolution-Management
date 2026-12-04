import 'dart:math' as math;

import '../../../../core/utils/local_date.dart';
import '../entities/resolution.dart';
import '../entities/resolution_pause_record.dart';
import '../entities/resolution_progress.dart';
import '../entities/resolution_schedule.dart';
import '../ports/daily_schedule_sync_port.dart';

/// Pure calculator for Activity Consistency (`01-prd` §7.2, `03-technical-spec` §2.3).
final class ActivityConsistencyCalculator {
  const ActivityConsistencyCalculator();

  ConsistencyResult calculate({
    required Resolution resolution,
    required List<ResolutionSchedule> schedules,
    required List<ResolutionPauseRecord> pauseHistory,
    required List<ActivityLogSummary> activityHistory,
    required LocalDate today,
  }) {
    final startDate = resolution.startDate;
    if (resolution.status == ResolutionStatus.draft ||
        startDate == null ||
        schedules.isEmpty) {
      return ConsistencyResult.empty();
    }

    final activationDate = resolution.firstActivatedLocalDate ?? today;
    final eligibleStart = startDate > activationDate
        ? startDate
        : activationDate;
    final endDate = resolution.endDate;
    final upperBound = (endDate != null && endDate < today) ? endDate : today;

    if (upperBound < eligibleStart) {
      return ConsistencyResult.empty();
    }

    final deduplicated = <(LocalDate, int), ActivityLogSummary>{};
    for (final log in activityHistory) {
      deduplicated[(log.localDate, log.slotIndex)] = log;
    }
    final logsByDate = <LocalDate, List<ActivityLogSummary>>{};
    for (final log in deduplicated.values) {
      logsByDate
          .putIfAbsent(log.localDate, () => <ActivityLogSummary>[])
          .add(log);
    }
    for (final list in logsByDate.values) {
      list.sort((a, b) => a.slotIndex.compareTo(b.slotIndex));
    }

    var eligibleCount = 0;
    var completedCount = 0;
    var partialCount = 0;
    var missedCount = 0;
    var skippedCount = 0;

    // Flexible weekly buckets keyed by ISO Monday start date.
    final flexibleWeekBuckets = <LocalDate, _WeeklyBucket>{};

    var cursor = eligibleStart;
    while (cursor <= upperBound) {
      final isPaused = pauseHistory.any(
        (p) => p.containsDate(cursor, today: today),
      );
      if (isPaused) {
        cursor = cursor.addDays(1);
        continue;
      }

      final schedule = _scheduleForDate(schedules, cursor);
      if (schedule == null) {
        cursor = cursor.addDays(1);
        continue;
      }

      final dayLogs = logsByDate[cursor] ?? const <ActivityLogSummary>[];

      if (schedule.recurrenceType == RecurrenceType.weekly &&
          schedule.weeklyTargetCount != null) {
        final weekMonday = cursor.addDays(-(cursor.weekday - 1));
        final bucket = flexibleWeekBuckets.putIfAbsent(
          weekMonday,
          () => _WeeklyBucket(weeklyTarget: schedule.weeklyTargetCount!),
        );
        bucket.activeDaysInWeek++;
        for (final log in dayLogs) {
          switch (log.status) {
            case DailyTaskStatus.completed:
              bucket.completedInWeek++;
            case DailyTaskStatus.partiallyCompleted:
              partialCount++;
            case DailyTaskStatus.intentionallySkipped:
              skippedCount++;
            case DailyTaskStatus.missed:
              if (cursor < today) missedCount++;
            case DailyTaskStatus.notStarted:
            case DailyTaskStatus.inProgress:
              break;
          }
        }
        cursor = cursor.addDays(1);
        continue;
      }

      if (!schedule.isScheduledOn(cursor)) {
        cursor = cursor.addDays(1);
        continue;
      }

      if (dayLogs.isEmpty) {
        // BR-08: Unresolved today never penalizes consistency.
        if (cursor < today) {
          eligibleCount++;
          missedCount++;
        }
        cursor = cursor.addDays(1);
        continue;
      }

      for (final log in dayLogs) {
        final isUnresolvedToday =
            cursor == today &&
            (log.status == DailyTaskStatus.notStarted ||
                log.status == DailyTaskStatus.inProgress);
        if (isUnresolvedToday) {
          continue;
        }

        eligibleCount++;
        switch (log.status) {
          case DailyTaskStatus.completed:
            completedCount++;
          case DailyTaskStatus.partiallyCompleted:
            partialCount++;
          case DailyTaskStatus.intentionallySkipped:
            skippedCount++;
          case DailyTaskStatus.missed:
            missedCount++;
          case DailyTaskStatus.notStarted:
          case DailyTaskStatus.inProgress:
            if (cursor < today) {
              missedCount++;
            }
        }
      }

      cursor = cursor.addDays(1);
    }

    for (final entry in flexibleWeekBuckets.entries) {
      final weekStart = entry.key;
      final bucket = entry.value;
      final weekEnd = weekStart.addDays(6);
      final isCurrentInProgressWeek = today >= weekStart && today <= weekEnd;

      // Prorate weekly target when pause/start/end narrows the active week,
      // and cap completed credits at the week's eligible target.
      final proratedTarget = math.min(
        bucket.weeklyTarget,
        bucket.activeDaysInWeek,
      );
      if (isCurrentInProgressWeek) {
        // Only count in-progress week denominator up to completions achieved so
        // far, or full prorated target once met, to avoid premature penalty.
        final achieved = math.min(bucket.completedInWeek, proratedTarget);
        if (achieved > 0) {
          eligibleCount += achieved;
          completedCount += achieved;
        }
      } else {
        eligibleCount += proratedTarget;
        completedCount += math.min(bucket.completedInWeek, proratedTarget);
      }
    }

    if (eligibleCount == 0) {
      return ConsistencyResult(
        eligibleCount: 0,
        completedCount: 0,
        partialCount: partialCount,
        missedCount: missedCount,
        skippedCount: skippedCount,
        percent: null,
      );
    }

    return ConsistencyResult(
      eligibleCount: eligibleCount,
      completedCount: completedCount,
      partialCount: partialCount,
      missedCount: missedCount,
      skippedCount: skippedCount,
      percent: (completedCount / eligibleCount) * 100.0,
    );
  }

  ResolutionSchedule? _scheduleForDate(
    List<ResolutionSchedule> schedules,
    LocalDate date,
  ) {
    for (final s in schedules) {
      if (s.isEffectiveOn(date)) return s;
    }
    return null;
  }
}

final class _WeeklyBucket {
  _WeeklyBucket({required this.weeklyTarget});

  final int weeklyTarget;
  int activeDaysInWeek = 0;
  int completedInWeek = 0;
}
