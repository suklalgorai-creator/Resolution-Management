import 'dart:convert';

import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../entities/resolution.dart';
import '../entities/resolution_audit_event.dart';
import '../entities/resolution_schedule.dart';
import '../exceptions/domain_exceptions.dart';
import '../ports/daily_schedule_sync_port.dart';
import '../ports/resolution_reminder_port.dart';
import '../repositories/resolution_repository.dart';
import 'create_or_save_draft.dart';
import 'resolution_usecase_helpers.dart';

final class EditResolutionCommand {
  const EditResolutionCommand({
    required this.resolutionId,
    this.title,
    this.description,
    this.clearDescription = false,
    this.motivation,
    this.clearMotivation = false,
    this.category,
    this.priority,
    this.startDate,
    this.endDate,
    this.clearEndDate = false,
    this.targetValue,
    this.clearTarget = false,
    this.targetUnit,
    this.deadlineReminderDaysBefore,
    this.schedule,
    this.scheduleEffectiveFrom,
  });

  final String resolutionId;
  final String? title;
  final String? description;
  final bool clearDescription;
  final String? motivation;
  final bool clearMotivation;
  final ResolutionCategory? category;
  final ResolutionPriority? priority;
  final LocalDate? startDate;
  final LocalDate? endDate;
  final bool clearEndDate;
  final double? targetValue;
  final bool clearTarget;
  final String? targetUnit;
  final int? deadlineReminderDaysBefore;
  final ScheduleInput? schedule;
  final LocalDate? scheduleEffectiveFrom;
}

/// Edits resolution fields and creates effective-dated schedule versions
/// without altering historical activity or target achievement (`BR-05`, `BR-11`, `BR-18`).
final class EditResolution {
  const EditResolution({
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

  Future<Resolution> call(EditResolutionCommand command) async {
    final existing = await _repository.getById(command.resolutionId);
    if (existing == null) {
      throw ResolutionNotFoundException(
        'Resolution ${command.resolutionId} not found.',
      );
    }

    if (existing.status.isTerminal) {
      throw InvalidLifecycleTransitionException(
        'Cannot edit a resolution in terminal status "${existing.status.storageKey}".',
      );
    }

    final nowMillis = _clock.nowUtc().millisecondsSinceEpoch;
    final today = _clock.todayLocal();

    final newTitle = command.title != null
        ? ResolutionUseCaseHelpers.validateTitle(command.title!)
        : existing.title;
    final newStartDate = command.startDate ?? existing.startDate;
    final newEndDate = command.clearEndDate
        ? null
        : (command.endDate ?? existing.endDate);
    final newTargetValue = command.clearTarget
        ? null
        : (command.targetValue ?? existing.targetValue);
    final newTargetUnit = command.clearTarget
        ? null
        : (command.targetUnit?.trim() ?? existing.targetUnit);

    final updated = existing.copyWith(
      title: newTitle,
      description: command.clearDescription
          ? null
          : (command.description?.trim() ?? existing.description),
      motivation: command.clearMotivation
          ? null
          : (command.motivation?.trim() ?? existing.motivation),
      category: command.category ?? existing.category,
      priority: command.priority ?? existing.priority,
      startDate: newStartDate,
      endDate: newEndDate,
      targetValue: newTargetValue,
      targetUnit: newTargetUnit,
      deadlineReminderDaysBefore:
          command.deadlineReminderDaysBefore ??
          existing.deadlineReminderDaysBefore,
      updatedAtUtcMillis: nowMillis,
    );

    ResolutionUseCaseHelpers.validateDates(
      startDate: updated.startDate,
      endDate: updated.endDate,
    );
    ResolutionUseCaseHelpers.validateTarget(
      targetValue: updated.targetValue,
      targetUnit: updated.targetUnit,
    );
    if (updated.status != ResolutionStatus.draft) {
      ResolutionUseCaseHelpers.validateReadyForActivation(updated);
    }

    ResolutionSchedule? activeSchedule;
    if (command.schedule != null) {
      final s = command.schedule!;
      final effectiveFrom = command.scheduleEffectiveFrom ?? today;
      activeSchedule = ResolutionSchedule(
        id: _idGenerator(),
        resolutionId: updated.id,
        recurrenceType: s.recurrenceType,
        selectedDaysMask: s.selectedDaysMask,
        intervalDays: s.intervalDays,
        intervalAnchorDate:
            s.intervalAnchorDate ??
            (s.recurrenceType == RecurrenceType.customInterval
                ? effectiveFrom
                : null),
        weeklyTargetCount: s.weeklyTargetCount,
        preferredTimeMinutes: s.preferredTimeMinutes,
        expectedDurationMinutes: s.expectedDurationMinutes,
        dailyQuantity: s.dailyQuantity,
        remindersEnabled: s.remindersEnabled,
        reminderDaysMask: s.reminderDaysMask,
        reminderOffsetMinutes: s.reminderOffsetMinutes,
        effectiveFrom: effectiveFrom,
        createdAtUtcMillis: nowMillis,
      );
      ResolutionUseCaseHelpers.validateSchedule(activeSchedule);

      final audit = ResolutionAuditEvent(
        id: _idGenerator(),
        resolutionId: updated.id,
        eventType: AuditEventType.scheduleUpdated,
        fromStatus: existing.status,
        toStatus: updated.status,
        metadataJson: jsonEncode({
          'effectiveFrom': effectiveFrom.toIsoString(),
          'recurrenceType': s.recurrenceType.storageKey,
        }),
        occurredAtUtcMillis: nowMillis,
      );

      await _repository.applyScheduleVersion(
        resolution: updated,
        newSchedule: activeSchedule,
        auditEvent: audit,
      );
    } else {
      final eventType = _detectPrimaryAuditEvent(existing, updated);
      final audit = ResolutionAuditEvent(
        id: _idGenerator(),
        resolutionId: updated.id,
        eventType: eventType,
        fromStatus: existing.status,
        toStatus: updated.status,
        metadataJson: _buildDiffMetadata(existing, updated),
        occurredAtUtcMillis: nowMillis,
      );
      await _repository.updateResolution(
        resolution: updated,
        auditEvent: audit,
      );
      activeSchedule = await _repository.getCurrentSchedule(updated.id);
    }

    if (updated.status == ResolutionStatus.active) {
      // Edge Case #3: If deadline shortened, cancel tasks beyond new endDate.
      if (updated.endDate != null) {
        final cancelAfter = updated.endDate!.addDays(1);
        final cancelFrom = cancelAfter > today ? cancelAfter : today;
        await _scheduleSyncPort.cancelFutureTasks(
          resolutionId: updated.id,
          fromDate: cancelFrom,
        );
      }
      await ResolutionUseCaseHelpers.syncActiveTasksAndReminders(
        resolution: updated,
        schedule: activeSchedule,
        today: today,
        scheduleSyncPort: _scheduleSyncPort,
        reminderPort: _reminderPort,
      );
    }

    return updated;
  }

  AuditEventType _detectPrimaryAuditEvent(Resolution before, Resolution after) {
    if (before.targetValue != after.targetValue ||
        before.targetUnit != after.targetUnit) {
      return AuditEventType.targetUpdated;
    }
    if (before.priority != after.priority) {
      return AuditEventType.priorityChanged;
    }
    if (before.endDate != after.endDate) {
      return AuditEventType.deadlineExtended;
    }
    return AuditEventType.statusChanged;
  }

  String _buildDiffMetadata(Resolution before, Resolution after) {
    return jsonEncode({
      if (before.targetValue != after.targetValue)
        'oldTargetValue': before.targetValue,
      if (before.targetValue != after.targetValue)
        'newTargetValue': after.targetValue,
      if (before.priority != after.priority)
        'oldPriority': before.priority.storageKey,
      if (before.priority != after.priority)
        'newPriority': after.priority.storageKey,
      if (before.endDate != after.endDate)
        'oldEndDate': before.endDate?.toIsoString(),
      if (before.endDate != after.endDate)
        'newEndDate': after.endDate?.toIsoString(),
    });
  }
}
