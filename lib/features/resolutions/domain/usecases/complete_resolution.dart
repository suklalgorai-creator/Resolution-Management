import '../../../../core/utils/clock.dart';
import '../entities/resolution.dart';
import '../entities/resolution_audit_event.dart';
import '../exceptions/domain_exceptions.dart';
import '../ports/daily_schedule_sync_port.dart';
import '../ports/resolution_reminder_port.dart';
import '../repositories/resolution_repository.dart';
import '../services/resolution_lifecycle_policy.dart';
import 'resolution_usecase_helpers.dart';

/// Intentionally marks a resolution `Completed` (`BR-03`, `BR-06`, `BR-19`).
final class CompleteResolution {
  const CompleteResolution({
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

  Future<Resolution> call({
    required String resolutionId,
    required bool confirmedByUser,
  }) async {
    if (!confirmedByUser) {
      throw const DomainValidationException(
        'Completion requires explicit user confirmation (BR-19).',
      );
    }

    final existing = await _repository.getById(resolutionId);
    if (existing == null) {
      throw ResolutionNotFoundException('Resolution $resolutionId not found.');
    }

    ResolutionLifecyclePolicy.assertTransitionAllowed(
      from: existing.status,
      to: ResolutionStatus.completed,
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
      status: ResolutionStatus.completed,
      completedAtUtcMillis: nowMillis,
      updatedAtUtcMillis: nowMillis,
    );

    final auditEvent = ResolutionAuditEvent(
      id: _idGenerator(),
      resolutionId: existing.id,
      eventType: AuditEventType.statusChanged,
      fromStatus: existing.status,
      toStatus: ResolutionStatus.completed,
      occurredAtUtcMillis: nowMillis,
    );

    await _repository.applyLifecycleTransition(
      resolution: updated,
      closedPause: closedPause,
      auditEvent: auditEvent,
    );

    await ResolutionUseCaseHelpers.cancelTasksAndReminders(
      resolutionId: existing.id,
      fromDate: today,
      scheduleSyncPort: _scheduleSyncPort,
      reminderPort: _reminderPort,
    );

    return updated;
  }
}
