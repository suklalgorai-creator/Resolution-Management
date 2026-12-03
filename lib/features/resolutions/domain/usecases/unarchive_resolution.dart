import '../../../../core/utils/clock.dart';
import '../entities/resolution.dart';
import '../entities/resolution_audit_event.dart';
import '../exceptions/domain_exceptions.dart';
import '../repositories/resolution_repository.dart';
import '../services/resolution_lifecycle_policy.dart';

/// Restores an `Archived` resolution (`01-prd` §5.2, `BR-14`):
/// - Prior `active` / `paused` restores to `paused` (safety review before tasks resume).
/// - Prior `draft` restores to `draft`.
/// - Prior `completed` / `not_achieved` restores to its terminal status.
final class UnarchiveResolution {
  const UnarchiveResolution({
    required ResolutionRepository repository,
    required AppClock clock,
    required String Function() idGenerator,
  }) : _repository = repository,
       _clock = clock,
       _idGenerator = idGenerator;

  final ResolutionRepository _repository;
  final AppClock _clock;
  final String Function() _idGenerator;

  Future<Resolution> call(String resolutionId) async {
    final existing = await _repository.getById(resolutionId);
    if (existing == null) {
      throw ResolutionNotFoundException('Resolution $resolutionId not found.');
    }
    if (existing.status != ResolutionStatus.archived) {
      throw InvalidLifecycleTransitionException(
        'Cannot unarchive resolution in status "${existing.status.storageKey}".',
      );
    }

    final preArchive = existing.preArchiveStatus;
    final targetStatus = switch (preArchive) {
      ResolutionStatus.active ||
      ResolutionStatus.paused => ResolutionStatus.paused,
      ResolutionStatus.draft => ResolutionStatus.draft,
      ResolutionStatus.completed => ResolutionStatus.completed,
      ResolutionStatus.notAchieved => ResolutionStatus.notAchieved,
      ResolutionStatus.archived ||
      null => throw const InvalidLifecycleTransitionException(
        'Archived resolution is missing a valid preArchiveStatus.',
      ),
    };

    ResolutionLifecyclePolicy.assertTransitionAllowed(
      from: existing.status,
      to: targetStatus,
      preArchiveStatus: preArchive,
    );

    final nowMillis = _clock.nowUtc().millisecondsSinceEpoch;
    final updated = existing.copyWith(
      status: targetStatus,
      preArchiveStatus: null,
      archivedAtUtcMillis: null,
      updatedAtUtcMillis: nowMillis,
    );

    final auditEvent = ResolutionAuditEvent(
      id: _idGenerator(),
      resolutionId: existing.id,
      eventType: AuditEventType.statusChanged,
      fromStatus: ResolutionStatus.archived,
      toStatus: targetStatus,
      occurredAtUtcMillis: nowMillis,
    );

    await _repository.applyLifecycleTransition(
      resolution: updated,
      auditEvent: auditEvent,
    );

    return updated;
  }
}
