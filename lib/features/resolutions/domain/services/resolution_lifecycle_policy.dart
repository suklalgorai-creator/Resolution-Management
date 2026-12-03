import '../entities/resolution.dart';
import '../exceptions/domain_exceptions.dart';

/// Enforces the audited 6x6 lifecycle transition matrix (`01-prd` §5.2, `04-consistency-audit` §2.1).
abstract final class ResolutionLifecyclePolicy {
  static bool canTransition({
    required ResolutionStatus from,
    required ResolutionStatus to,
    ResolutionStatus? preArchiveStatus,
  }) {
    if (from == to) return false;
    return switch (from) {
      ResolutionStatus.draft =>
        to == ResolutionStatus.active || to == ResolutionStatus.archived,
      ResolutionStatus.active =>
        to == ResolutionStatus.paused ||
            to == ResolutionStatus.completed ||
            to == ResolutionStatus.notAchieved ||
            to == ResolutionStatus.archived,
      ResolutionStatus.paused =>
        to == ResolutionStatus.active ||
            to == ResolutionStatus.completed ||
            to == ResolutionStatus.notAchieved ||
            to == ResolutionStatus.archived,
      ResolutionStatus.completed => to == ResolutionStatus.archived,
      ResolutionStatus.notAchieved => to == ResolutionStatus.archived,
      ResolutionStatus.archived => _canUnarchiveTo(
        to: to,
        preArchiveStatus: preArchiveStatus,
      ),
    };
  }

  static bool _canUnarchiveTo({
    required ResolutionStatus to,
    ResolutionStatus? preArchiveStatus,
  }) {
    if (preArchiveStatus == null) return false;
    return switch (preArchiveStatus) {
      ResolutionStatus.active ||
      ResolutionStatus.paused => to == ResolutionStatus.paused,
      ResolutionStatus.draft => to == ResolutionStatus.draft,
      ResolutionStatus.completed => to == ResolutionStatus.completed,
      ResolutionStatus.notAchieved => to == ResolutionStatus.notAchieved,
      ResolutionStatus.archived => false,
    };
  }

  static void assertTransitionAllowed({
    required ResolutionStatus from,
    required ResolutionStatus to,
    ResolutionStatus? preArchiveStatus,
  }) {
    if (!canTransition(
      from: from,
      to: to,
      preArchiveStatus: preArchiveStatus,
    )) {
      throw InvalidLifecycleTransitionException(
        'Lifecycle transition "${from.storageKey}" -> "${to.storageKey}" is not allowed.',
      );
    }
  }
}
