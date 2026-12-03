import '../../../../core/utils/clock.dart';
import '../entities/resolution.dart';
import '../entities/resolution_milestone.dart';
import '../exceptions/domain_exceptions.dart';
import '../repositories/resolution_repository.dart';

/// Toggles completion state of a milestone checklist item while keeping
/// terminal/archived resolutions immutable (`BR-10`).
final class ToggleMilestone {
  const ToggleMilestone({
    required ResolutionRepository repository,
    required AppClock clock,
  }) : _repository = repository,
       _clock = clock;

  final ResolutionRepository _repository;
  final AppClock _clock;

  Future<ResolutionMilestone> call(String milestoneId) async {
    final existing = await _repository.getMilestoneById(milestoneId);
    if (existing == null) {
      throw ResolutionNotFoundException('Milestone $milestoneId not found.');
    }

    final parent = await _repository.getById(existing.resolutionId);
    if (parent == null) {
      throw ResolutionNotFoundException(
        'Parent resolution ${existing.resolutionId} not found.',
      );
    }

    if (parent.status.isTerminal ||
        parent.status == ResolutionStatus.archived) {
      throw InvalidLifecycleTransitionException(
        'Cannot modify milestones when resolution is "${parent.status.storageKey}".',
      );
    }

    final nextCompleted = !existing.isCompleted;
    final updated = existing.copyWith(
      isCompleted: nextCompleted,
      completedAtUtcMillis: nextCompleted
          ? _clock.nowUtc().millisecondsSinceEpoch
          : null,
    );

    await _repository.updateMilestone(updated);
    return updated;
  }
}
