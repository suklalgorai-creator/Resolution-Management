import '../../../../core/utils/clock.dart';
import '../entities/resolution.dart';
import '../entities/resolution_audit_event.dart';
import '../exceptions/domain_exceptions.dart';
import '../ports/daily_schedule_sync_port.dart';
import '../ports/resolution_reminder_port.dart';
import '../repositories/resolution_repository.dart';
import '../services/resolution_lifecycle_policy.dart';
import 'resolution_usecase_helpers.dart';

/// Activates a `Draft` resolution (`BR-01`, `BR-02`, `BR-10`).
final class ActivateResolution {
  const ActivateResolution({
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
      to: ResolutionStatus.active,
    );

    final today = _clock.todayLocal();
    final nowMillis = _clock.nowUtc().millisecondsSinceEpoch;

    final updated = existing.copyWith(
      status: ResolutionStatus.active,
      startDate: existing.startDate ?? today,
      firstActivatedLocalDate: existing.firstActivatedLocalDate ?? today,
      timezone: _clock.currentTimezoneName(),
      updatedAtUtcMillis: nowMillis,
    );

    ResolutionUseCaseHelpers.validateReadyForActivation(updated);

    final auditEvent = ResolutionAuditEvent(
      id: _idGenerator(),
      resolutionId: updated.id,
      eventType: AuditEventType.statusChanged,
      fromStatus: existing.status,
      toStatus: ResolutionStatus.active,
      occurredAtUtcMillis: nowMillis,
    );

    await _repository.updateResolution(
      resolution: updated,
      auditEvent: auditEvent,
    );

    final currentSchedule = await _repository.getCurrentSchedule(updated.id);
    await ResolutionUseCaseHelpers.syncActiveTasksAndReminders(
      resolution: updated,
      schedule: currentSchedule,
      today: today,
      scheduleSyncPort: _scheduleSyncPort,
      reminderPort: _reminderPort,
    );

    return updated;
  }
}
