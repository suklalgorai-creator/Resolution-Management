import '../entities/resolution_milestone.dart';
import '../entities/resolution_progress.dart';

/// Pure calculator for Milestone Progress (`03-technical-spec` §2.5).
final class MilestoneProgressCalculator {
  const MilestoneProgressCalculator();

  MilestoneProgressResult calculate(List<ResolutionMilestone> milestones) {
    if (milestones.isEmpty) {
      return MilestoneProgressResult.none();
    }
    final completed = milestones.where((m) => m.isCompleted).length;
    return MilestoneProgressResult(
      hasMilestones: true,
      totalCount: milestones.length,
      completedCount: completed,
      percent: (completed / milestones.length) * 100.0,
    );
  }
}
