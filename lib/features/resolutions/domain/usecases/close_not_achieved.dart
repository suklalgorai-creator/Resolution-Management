import 'dart:convert';

import '../../../../core/utils/clock.dart';
import '../entities/resolution.dart';
import '../entities/resolution_audit_event.dart';
import '../exceptions/domain_exceptions.dart';
import '../ports/daily_schedule_sync_port.dart';
import '../ports/resolution_reminder_port.dart';
import '../repositories/resolution_repository.dart';
import '../services/resolution_lifecycle_policy.dart';
import 'resolution_usecase_helpers.dart';

/// Non-punitive closure without achieving the outcome (`01-prd` §8.6, `BR-13`).
final class CloseNotAchieved {
  const CloseNotAchieved({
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
    String? closureReason,
  }) async {
    final existing = await _repository.getById(resolutionId);
    if (existing == null) {
      throw ResolutionNotFoundException('Resolution $resolutionId not found.');
    }

    ResolutionLifecyclePolicy.assertTransitionAllowed(
      from: existing.status,
      to: ResolutionStatus.notAchieved,
    );

    final nowMillis = _clock.nowUtc().millisecondsSinceEpoch;
    final today = _clock.todayLocal();
    final trimmedReason = closureReason?.trim();

    final openPause = existing.status == ResolutionStatus.paused
        ? await _repository.getOpenPause(existing.id)
        : null;
    final closedPause = openPause?.close(
      resumedAtUtcMillis: nowMillis,
      resumedLocalDate: today,
      extendedDaysApplied: 0,
    );

    final updated = existing.copyWith(
      status: ResolutionStatus.notAchieved,
      closureReason: (trimmedReason != null && trimmedReason.isNotEmpty)
          ? trimmedReason
          : null,
      closedAtUtcMillis: nowMillis,
      updatedAtUtcMillis: nowMillis,
    );

    final auditEvent = ResolutionAuditEvent(
      id: _idGenerator(),
      resolutionId: existing.id,
      eventType: AuditEventType.statusChanged,
      fromStatus: existing.status,
      toStatus: ResolutionStatus.notAchieved,
      metadataJson: (trimmedReason != null && trimmedReason.isNotEmpty)
          ? jsonEncode({'closureReason': trimmedReason})
          : null,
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
