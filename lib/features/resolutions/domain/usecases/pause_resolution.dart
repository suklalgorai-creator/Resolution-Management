import 'dart:convert';

import '../../../../core/utils/clock.dart';
import '../entities/resolution.dart';
import '../entities/resolution_audit_event.dart';
import '../entities/resolution_pause_record.dart';
import '../exceptions/domain_exceptions.dart';
import '../ports/daily_schedule_sync_port.dart';
import '../ports/resolution_reminder_port.dart';
import '../repositories/resolution_repository.dart';
import '../services/resolution_lifecycle_policy.dart';
import 'resolution_usecase_helpers.dart';

final class PauseResolutionCommand {
  const PauseResolutionCommand({
    required this.resolutionId,
    this.pausePolicy = PausePolicy.extendDeadline,
    this.reason,
    this.resumeNudgeAtUtcMillis,
  });

  final String resolutionId;
  final PausePolicy pausePolicy;
  final String? reason;
  final int? resumeNudgeAtUtcMillis;
}

/// Pauses an `Active` resolution (`BR-04`, `BR-09`, `BR-10`).
final class PauseResolution {
  const PauseResolution({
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

  Future<Resolution> call(PauseResolutionCommand command) async {
    final existing = await _repository.getById(command.resolutionId);
    if (existing == null) {
      throw ResolutionNotFoundException(
        'Resolution ${command.resolutionId} not found.',
      );
    }

    ResolutionLifecyclePolicy.assertTransitionAllowed(
      from: existing.status,
      to: ResolutionStatus.paused,
    );

    final nowMillis = _clock.nowUtc().millisecondsSinceEpoch;
    final today = _clock.todayLocal();

    final updated = existing.copyWith(
      status: ResolutionStatus.paused,
      updatedAtUtcMillis: nowMillis,
    );

    final pauseRecord = ResolutionPauseRecord(
      id: _idGenerator(),
      resolutionId: existing.id,
      pausedAtUtcMillis: nowMillis,
      pausedLocalDate: today,
      reason: command.reason?.trim(),
      pausePolicy: command.pausePolicy,
      resumeNudgeAtUtcMillis: command.resumeNudgeAtUtcMillis,
    );

    final auditEvent = ResolutionAuditEvent(
      id: _idGenerator(),
      resolutionId: existing.id,
      eventType: AuditEventType.statusChanged,
      fromStatus: existing.status,
      toStatus: ResolutionStatus.paused,
      metadataJson: jsonEncode({
        'pausePolicy': command.pausePolicy.storageKey,
        if (command.reason != null && command.reason!.trim().isNotEmpty)
          'reason': command.reason!.trim(),
      }),
      occurredAtUtcMillis: nowMillis,
    );

    await _repository.applyPause(
      resolution: updated,
      pauseRecord: pauseRecord,
      auditEvent: auditEvent,
    );

    await ResolutionUseCaseHelpers.cancelTasksAndReminders(
      resolutionId: existing.id,
      fromDate: today,
      scheduleSyncPort: _scheduleSyncPort,
      reminderPort: _reminderPort,
    );

    if (command.resumeNudgeAtUtcMillis != null) {
      await _reminderPort.scheduleResumeNudge(
        resolutionId: existing.id,
        triggerAtUtc: DateTime.fromMillisecondsSinceEpoch(
          command.resumeNudgeAtUtcMillis!,
          isUtc: true,
        ),
      );
    }

    return updated;
  }
}
