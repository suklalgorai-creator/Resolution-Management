import 'dart:convert';

import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../entities/resolution.dart';
import '../entities/resolution_audit_event.dart';
import '../exceptions/domain_exceptions.dart';
import '../ports/daily_schedule_sync_port.dart';
import '../ports/resolution_reminder_port.dart';
import '../repositories/resolution_repository.dart';
import 'resolution_usecase_helpers.dart';

final class ExtendDeadlineCommand {
  const ExtendDeadlineCommand({
    required this.resolutionId,
    required this.newEndDate,
    this.reason,
  });

  final String resolutionId;
  final LocalDate newEndDate;
  final String? reason;
}

/// Extends a resolution's deadline without resetting `startDate` or progress (`01-prd` §8.4).
final class ExtendDeadline {
  const ExtendDeadline({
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

  Future<Resolution> call(ExtendDeadlineCommand command) async {
    final existing = await _repository.getById(command.resolutionId);
    if (existing == null) {
      throw ResolutionNotFoundException(
        'Resolution ${command.resolutionId} not found.',
      );
    }

    if (existing.status.isTerminal ||
        existing.status == ResolutionStatus.archived) {
      throw InvalidLifecycleTransitionException(
        'Cannot extend deadline for resolution in status "${existing.status.storageKey}".',
      );
    }

    final today = _clock.todayLocal();
    ResolutionUseCaseHelpers.validateDates(
      startDate: existing.startDate,
      endDate: command.newEndDate,
    );
    if (command.newEndDate < today) {
      throw const DomainValidationException(
        'Extended deadline cannot be in the past.',
      );
    }
    if (existing.endDate != null && command.newEndDate <= existing.endDate!) {
      throw const DomainValidationException(
        'New deadline must be later than the current deadline.',
      );
    }

    final nowMillis = _clock.nowUtc().millisecondsSinceEpoch;
    final updated = existing.copyWith(
      endDate: command.newEndDate,
      updatedAtUtcMillis: nowMillis,
    );

    final auditEvent = ResolutionAuditEvent(
      id: _idGenerator(),
      resolutionId: existing.id,
      eventType: AuditEventType.deadlineExtended,
      fromStatus: existing.status,
      toStatus: existing.status,
      metadataJson: jsonEncode({
        'oldEndDate': existing.endDate?.toIsoString(),
        'newEndDate': command.newEndDate.toIsoString(),
        if (command.reason != null && command.reason!.trim().isNotEmpty)
          'reason': command.reason!.trim(),
      }),
      occurredAtUtcMillis: nowMillis,
    );

    await _repository.updateResolution(
      resolution: updated,
      auditEvent: auditEvent,
    );

    if (updated.status == ResolutionStatus.active) {
      final schedule = await _repository.getCurrentSchedule(updated.id);
      await ResolutionUseCaseHelpers.syncActiveTasksAndReminders(
        resolution: updated,
        schedule: schedule,
        today: today,
        scheduleSyncPort: _scheduleSyncPort,
        reminderPort: _reminderPort,
      );
    }

    return updated;
  }
}
