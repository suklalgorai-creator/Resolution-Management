import '../../../../core/utils/local_date.dart';

/// Independent time progress result (`01-prd` §7.1, `03-technical-spec` §2.2).
final class TimeProgressResult {
  const TimeProgressResult._({
    required this.isOngoing,
    required this.activeElapsedDays,
    this.effectivePlannedDays,
    this.percent,
    this.daysUntilDeadline,
    this.startsInDays,
    required this.isPausedWithFrozenDeadline,
  });

  factory TimeProgressResult.dated({
    required int activeElapsedDays,
    required int effectivePlannedDays,
    required double percent,
    required int daysUntilDeadline,
    int? startsInDays,
    bool isPausedWithFrozenDeadline = false,
  }) => TimeProgressResult._(
    isOngoing: false,
    activeElapsedDays: activeElapsedDays,
    effectivePlannedDays: effectivePlannedDays,
    percent: percent,
    daysUntilDeadline: daysUntilDeadline,
    startsInDays: startsInDays,
    isPausedWithFrozenDeadline: isPausedWithFrozenDeadline,
  );

  factory TimeProgressResult.ongoing({
    required int activeElapsedDays,
    int? startsInDays,
    bool isPausedWithFrozenDeadline = false,
  }) => TimeProgressResult._(
    isOngoing: true,
    activeElapsedDays: activeElapsedDays,
    startsInDays: startsInDays,
    isPausedWithFrozenDeadline: isPausedWithFrozenDeadline,
  );

  final bool isOngoing;
  final int activeElapsedDays;
  final int? effectivePlannedDays;
  final double? percent;
  final int? daysUntilDeadline;
  final int? startsInDays;
  final bool isPausedWithFrozenDeadline;

  bool get isOverdue => daysUntilDeadline != null && daysUntilDeadline! < 0;
  bool get hasNotStarted => startsInDays != null && startsInDays! > 0;
}

/// Independent activity consistency result (`01-prd` §7.2, `03-technical-spec` §2.3).
final class ConsistencyResult {
  const ConsistencyResult({
    required this.eligibleCount,
    required this.completedCount,
    required this.partialCount,
    required this.missedCount,
    required this.skippedCount,
    this.percent,
  });

  factory ConsistencyResult.empty() => const ConsistencyResult(
    eligibleCount: 0,
    completedCount: 0,
    partialCount: 0,
    missedCount: 0,
    skippedCount: 0,
    percent: null,
  );

  final int eligibleCount;
  final int completedCount;
  final int partialCount;
  final int missedCount;
  final int skippedCount;

  /// Null when `eligibleCount == 0` ("No scheduled sessions yet").
  final double? percent;
}

/// Independent measurable target progress (`01-prd` §7.3, `03-technical-spec` §2.4).
final class TargetProgressResult {
  const TargetProgressResult({
    required this.hasTarget,
    this.targetValue,
    required this.achievedValue,
    this.targetUnit,
    this.rawPercent,
    this.barFraction,
    this.isOvershot = false,
  });

  factory TargetProgressResult.none({double achievedValue = 0.0}) =>
      TargetProgressResult(hasTarget: false, achievedValue: achievedValue);

  final bool hasTarget;
  final double? targetValue;
  final double achievedValue;
  final String? targetUnit;
  final double? rawPercent;
  final double? barFraction;
  final bool isOvershot;
}

/// Independent milestone checklist progress (`01-prd` §7.4, `03-technical-spec` §2.5).
final class MilestoneProgressResult {
  const MilestoneProgressResult({
    required this.hasMilestones,
    required this.totalCount,
    required this.completedCount,
    this.percent,
  });

  factory MilestoneProgressResult.none() => const MilestoneProgressResult(
    hasMilestones: false,
    totalCount: 0,
    completedCount: 0,
  );

  final bool hasMilestones;
  final int totalCount;
  final int completedCount;
  final double? percent;
}

/// Container holding all four independent progress dimensions (`BR-07`).
final class ResolutionProgressSummary {
  const ResolutionProgressSummary({
    required this.asOfDate,
    required this.timeProgress,
    required this.consistency,
    required this.targetProgress,
    required this.milestoneProgress,
  });

  final LocalDate asOfDate;
  final TimeProgressResult timeProgress;
  final ConsistencyResult consistency;
  final TargetProgressResult targetProgress;
  final MilestoneProgressResult milestoneProgress;
}
