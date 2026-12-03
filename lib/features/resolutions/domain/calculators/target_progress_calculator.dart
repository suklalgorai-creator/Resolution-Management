import '../entities/resolution.dart';
import '../entities/resolution_progress.dart';

/// Pure calculator for Measurable Target Progress (`03-technical-spec` §2.4).
final class TargetProgressCalculator {
  const TargetProgressCalculator();

  TargetProgressResult calculate(Resolution resolution) {
    final target = resolution.targetValue;
    final achieved = resolution.achievedValue < 0
        ? 0.0
        : resolution.achievedValue;
    if (target == null || target <= 0) {
      return TargetProgressResult.none(achievedValue: achieved);
    }

    final rawPercent = (achieved / target) * 100.0;
    final barFraction = (achieved / target).clamp(0.0, 1.0);

    return TargetProgressResult(
      hasTarget: true,
      targetValue: target,
      achievedValue: achieved,
      targetUnit: resolution.targetUnit,
      rawPercent: rawPercent,
      barFraction: barFraction,
      isOvershot: achieved > target,
    );
  }
}
