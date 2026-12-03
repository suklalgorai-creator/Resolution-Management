import '../../../../core/utils/local_date.dart';
import '../entities/resolution.dart';
import '../entities/resolution_pause_record.dart';
import '../entities/resolution_progress.dart';

/// Pure calculator for Time Progress and Remaining Duration (`03-technical-spec` §2.2).
final class TimeProgressCalculator {
  const TimeProgressCalculator();

  TimeProgressResult calculate({
    required Resolution resolution,
    required List<ResolutionPauseRecord> pauseHistory,
    required LocalDate today,
  }) {
    final startDate = resolution.startDate;
    if (startDate == null) {
      return TimeProgressResult.ongoing(activeElapsedDays: 0);
    }

    final isPausedWithFreeze =
        resolution.status == ResolutionStatus.paused &&
        pauseHistory.any(
          (p) =>
              p.isCurrentlyPaused &&
              p.pausePolicy == PausePolicy.extendDeadline,
        );

    final endDate = resolution.endDate;
    if (endDate == null) {
      final elapsed = today < startDate
          ? 0
          : _countNonPausedDays(
              from: startDate,
              toInclusive: today,
              pauseHistory: pauseHistory,
              today: today,
              onlyExtendPolicy: false,
            );
      return TimeProgressResult.ongoing(
        activeElapsedDays: elapsed,
        startsInDays: today < startDate
            ? startDate.differenceInDays(today)
            : null,
        isPausedWithFrozenDeadline: isPausedWithFreeze,
      );
    }

    final totalExtendedPauseDays = pauseHistory
        .where(
          (p) =>
              !p.isCurrentlyPaused &&
              p.pausePolicy == PausePolicy.extendDeadline,
        )
        .fold<int>(0, (sum, p) => sum + p.extendedDaysApplied);

    final rawPlannedDays = startDate.daysInclusiveTo(endDate);
    final effectivePlannedDays = (rawPlannedDays - totalExtendedPauseDays)
        .clamp(1, 1 << 30);

    if (today < startDate) {
      return TimeProgressResult.dated(
        activeElapsedDays: 0,
        effectivePlannedDays: effectivePlannedDays,
        percent: 0.0,
        daysUntilDeadline: endDate.differenceInDays(today),
        startsInDays: startDate.differenceInDays(today),
        isPausedWithFrozenDeadline: isPausedWithFreeze,
      );
    }

    final upperBound = today <= endDate ? today : endDate;
    final activeElapsedDays = _countNonPausedDays(
      from: startDate,
      toInclusive: upperBound,
      pauseHistory: pauseHistory,
      today: today,
      onlyExtendPolicy: true,
    );

    final percent = ((activeElapsedDays / effectivePlannedDays) * 100.0).clamp(
      0.0,
      100.0,
    );

    return TimeProgressResult.dated(
      activeElapsedDays: activeElapsedDays,
      effectivePlannedDays: effectivePlannedDays,
      percent: percent,
      daysUntilDeadline: endDate.differenceInDays(today),
      isPausedWithFrozenDeadline: isPausedWithFreeze,
    );
  }

  int _countNonPausedDays({
    required LocalDate from,
    required LocalDate toInclusive,
    required List<ResolutionPauseRecord> pauseHistory,
    required LocalDate today,
    required bool onlyExtendPolicy,
  }) {
    if (toInclusive < from) return 0;
    var count = 0;
    var cursor = from;
    while (cursor <= toInclusive) {
      final isFrozen = pauseHistory.any(
        (p) =>
            (!onlyExtendPolicy ||
                p.pausePolicy == PausePolicy.extendDeadline) &&
            p.containsDate(cursor, today: today),
      );
      if (!isFrozen) {
        count++;
      }
      cursor = cursor.addDays(1);
    }
    return count;
  }
}
