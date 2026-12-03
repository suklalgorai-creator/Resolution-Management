import 'dart:convert';

import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../entities/resolution.dart';
import '../entities/resolution_audit_event.dart';
import '../entities/resolution_pause_record.dart';
import '../entities/resolution_schedule.dart';
import '../exceptions/domain_exceptions.dart';
import '../ports/daily_schedule_sync_port.dart';
import '../ports/resolution_reminder_port.dart';
import '../repositories/resolution_repository.dart';
import '../services/resolution_lifecycle_policy.dart';
import 'create_or_save_draft.dart';
import 'resolution_usecase_helpers.dart';

final class ResumeResolutionCommand {
  const ResumeResolutionCommand({
    required this.resolutionId,
    this.newEndDate,
    this.convertToOngoing = false,
    this.updatedSchedule,
  });

  final String resolutionId;
  final LocalDate? newEndDate;
  final bool convertToOngoing;
  final ScheduleInput? updatedSchedule;
}

/// Resumes a `Paused` resolution (`01-prd` §8.3, Edge Case #5, `BR-04`).
final class ResumeResolution {
  const ResumeResolution({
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

  Future<Resolution> call(ResumeResolutionCommand command) async {
    final existing = await _repository.getById(command.resolutionId);
    if (existing == null) {
      throw ResolutionNotFoundException(
        'Resolution ${command.resolutionId} not found.',
      );
    }

    ResolutionLifecyclePolicy.assertTransitionAllowed(
      from: existing.status,
      to: ResolutionStatus.active,
    );

    final openPause = await _repository.getOpenPause(existing.id);
    if (openPause == null) {
      throw const DomainValidationException(
        'Paused resolution has no open pause record to close.',
      );
    }

    final nowMillis = _clock.nowUtc().millisecondsSinceEpoch;
    final today = _clock.todayLocal();

    var extendedDays = 0;
    LocalDate? projectedEndDate = existing.endDate;
    if (openPause.pausePolicy == PausePolicy.extendDeadline &&
        existing.endDate != null &&
        existing.startDate != null) {
      final overlapStart = openPause.pausedLocalDate > existing.startDate!
          ? openPause.pausedLocalDate
          : existing.startDate!;
      if (today > overlapStart) {
        extendedDays = today.differenceInDays(overlapStart);
        projectedEndDate = existing.endDate!.addDays(extendedDays);
      }
    }

    LocalDate? finalEndDate;
    if (command.convertToOngoing) {
      finalEndDate = null;
    } else if (command.newEndDate != null) {
      ResolutionUseCaseHelpers.validateDates(
        startDate: existing.startDate,
        endDate: command.newEndDate,
      );
      if (command.newEndDate! < today) {
        throw const DomainValidationException(
          'New deadline on resume cannot be earlier than today.',
        );
      }
      finalEndDate = command.newEndDate;
    } else {
      finalEndDate = projectedEndDate;
      // Edge Case #5: resuming after original/projected deadline requires explicit action.
      if (finalEndDate != null && today > finalEndDate) {
        throw const DomainValidationException(
          'Resolution deadline has already passed. Extend the deadline or '
          'convert to ongoing before resuming.',
        );
      }
    }

    final updated = existing.copyWith(
      status: ResolutionStatus.active,
      endDate: finalEndDate,
      firstActivatedLocalDate: existing.firstActivatedLocalDate ?? today,
      timezone: _clock.currentTimezoneName(),
      updatedAtUtcMillis: nowMillis,
    );

    final closedPause = openPause.close(
      resumedAtUtcMillis: nowMillis,
      resumedLocalDate: today,
      extendedDaysApplied: extendedDays,
    );

    ResolutionSchedule? newSchedule;
    if (command.updatedSchedule != null) {
      final s = command.updatedSchedule!;
      newSchedule = ResolutionSchedule(
        id: _idGenerator(),
        resolutionId: existing.id,
        recurrenceType: s.recurrenceType,
        selectedDaysMask: s.selectedDaysMask,
        intervalDays: s.intervalDays,
        intervalAnchorDate:
            s.intervalAnchorDate ??
            (s.recurrenceType == RecurrenceType.customInterval ? today : null),
        weeklyTargetCount: s.weeklyTargetCount,
        preferredTimeMinutes: s.preferredTimeMinutes,
        expectedDurationMinutes: s.expectedDurationMinutes,
        dailyQuantity: s.dailyQuantity,
        remindersEnabled: s.remindersEnabled,
        reminderDaysMask: s.reminderDaysMask,
        reminderOffsetMinutes: s.reminderOffsetMinutes,
        effectiveFrom: today,
        createdAtUtcMillis: nowMillis,
      );
      ResolutionUseCaseHelpers.validateSchedule(newSchedule);
    }

    final auditEvent = ResolutionAuditEvent(
      id: _idGenerator(),
      resolutionId: existing.id,
      eventType: AuditEventType.statusChanged,
      fromStatus: existing.status,
      toStatus: ResolutionStatus.active,
      metadataJson: jsonEncode({
        'extendedDaysApplied': extendedDays,
        'endDate': finalEndDate?.toIsoString(),
      }),
      occurredAtUtcMillis: nowMillis,
    );

    await _repository.applyResume(
      resolution: updated,
      closedPause: closedPause,
      newSchedule: newSchedule,
      auditEvent: auditEvent,
    );

    final activeSchedule =
        newSchedule ?? await _repository.getCurrentSchedule(existing.id);

    await ResolutionUseCaseHelpers.syncActiveTasksAndReminders(
      resolution: updated,
      schedule: activeSchedule,
      today: today,
      scheduleSyncPort: _scheduleSyncPort,
      reminderPort: _reminderPort,
    );

    return updated;
  }
}
