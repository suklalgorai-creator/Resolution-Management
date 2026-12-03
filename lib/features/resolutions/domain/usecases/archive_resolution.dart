import '../../../../core/utils/clock.dart';
import '../entities/resolution.dart';
import '../entities/resolution_audit_event.dart';
import '../exceptions/domain_exceptions.dart';
import '../ports/daily_schedule_sync_port.dart';
import '../ports/resolution_reminder_port.dart';
import '../repositories/resolution_repository.dart';
import '../services/resolution_lifecycle_policy.dart';
import 'resolution_usecase_helpers.dart';

/// Moves a resolution to `Archived` while preserving all history (`BR-14`).
final class ArchiveResolution {
  const ArchiveResolution({
    required ResolutionRepository repository,
    required DailyScheduleSyncPort scheduleSyncPort,
    required ResolutionReminderPort reminderPort,
    required AppClock clock,
    required String Function() idGenerator,
  }) : _repository = repository,
       _scheduleSyncPort = scheduleSyncPort,
       _reminderPort = reminderPort,
       _clock = clock,
       _idGenerator = idGenerator;

  final ResolutionRepository _repository;
  final DailyScheduleSyncPort _scheduleSyncPort;
  final ResolutionReminderPort _reminderPort;
  final AppClock _clock;
  final String Function() _idGenerator;

  Future<Resolution> call(String resolutionId) async {
    final existing = await _repository.getById(resolutionId);
    if (existing == null) {
      throw ResolutionNotFoundException('Resolution $resolutionId not found.');
    }

    ResolutionLifecyclePolicy.assertTransitionAllowed(
      from: existing.status,
      to: ResolutionStatus.archived,
    );

    final nowMillis = _clock.nowUtc().millisecondsSinceEpoch;
    final today = _clock.todayLocal();

    final openPause = existing.status == ResolutionStatus.paused
        ? await _repository.getOpenPause(existing.id)
        : null;
    final closedPause = openPause?.close(
      resumedAtUtcMillis: nowMillis,
      resumedLocalDate: today,
      extendedDaysApplied: 0,
    );

    final updated = existing.copyWith(
      status: ResolutionStatus.archived,
      preArchiveStatus: existing.status,
      archivedAtUtcMillis: nowMillis,
      updatedAtUtcMillis: nowMillis,
    );

    final auditEvent = ResolutionAuditEvent(
      id: _idGenerator(),
      resolutionId: existing.id,
      eventType: AuditEventType.statusChanged,
      fromStatus: existing.status,
      toStatus: ResolutionStatus.archived,
      occurredAtUtcMillis: nowMillis,
    );

    await _repository.applyLifecycleTransition(
      resolution: updated,
      closedPause: closedPause,
      auditEvent: auditEvent,
    );

    if (existing.status == ResolutionStatus.active ||
        existing.status == ResolutionStatus.paused) {
      await ResolutionUseCaseHelpers.cancelTasksAndReminders(
        resolutionId: existing.id,
        fromDate: today,
        scheduleSyncPort: _scheduleSyncPort,
        reminderPort: _reminderPort,
      );
    }

    return updated;
  }
}
