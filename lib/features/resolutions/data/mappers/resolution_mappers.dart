import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/local_date.dart';
import '../../domain/entities/resolution.dart';
import '../../domain/entities/resolution_audit_event.dart';
import '../../domain/entities/resolution_milestone.dart';
import '../../domain/entities/resolution_pause_record.dart';
import '../../domain/entities/resolution_schedule.dart';
import '../../domain/entities/target_progress_entry.dart';

extension ResolutionRowMapper on ResolutionRow {
  Resolution toDomain() => Resolution(
    id: id,
    ownerId: ownerId,
    title: title,
    description: description,
    motivation: motivation,
    category: category == null
        ? null
        : ResolutionCategory.fromStorageKey(category!),
    priority: ResolutionPriority.fromStorageKey(priority),
    status: ResolutionStatus.fromStorageKey(status),
    preArchiveStatus: preArchiveStatus == null
        ? null
        : ResolutionStatus.fromStorageKey(preArchiveStatus!),
    iconKey: iconKey,
    accentKey: accentKey == null
        ? null
        : ResolutionAccent.fromStorageKey(accentKey!),
    startDate: startDate == null ? null : LocalDate.parse(startDate!),
    endDate: endDate == null ? null : LocalDate.parse(endDate!),
    firstActivatedLocalDate: firstActivatedLocalDate == null
        ? null
        : LocalDate.parse(firstActivatedLocalDate!),
    timezone: timezone,
    targetValue: targetValue,
    targetUnit: targetUnit,
    achievedValue: achievedValue,
    deadlineReminderDaysBefore: deadlineReminderDaysBefore,
    closureReason: closureReason,
    createdAtUtcMillis: createdAt,
    updatedAtUtcMillis: updatedAt,
    completedAtUtcMillis: completedAt,
    closedAtUtcMillis: closedAt,
    archivedAtUtcMillis: archivedAt,
  );
}

extension ResolutionDomainMapper on Resolution {
  ResolutionsCompanion toCompanion() => ResolutionsCompanion(
    id: Value(id),
    ownerId: Value(ownerId),
    title: Value(title),
    description: Value(description),
    motivation: Value(motivation),
    category: Value(category?.storageKey),
    priority: Value(priority.storageKey),
    status: Value(status.storageKey),
    preArchiveStatus: Value(preArchiveStatus?.storageKey),
    iconKey: Value(iconKey),
    accentKey: Value(accentKey?.storageKey),
    startDate: Value(startDate?.toIsoString()),
    endDate: Value(endDate?.toIsoString()),
    firstActivatedLocalDate: Value(firstActivatedLocalDate?.toIsoString()),
    timezone: Value(timezone),
    targetValue: Value(targetValue),
    targetUnit: Value(targetUnit),
    achievedValue: Value(achievedValue),
    deadlineReminderDaysBefore: Value(deadlineReminderDaysBefore),
    closureReason: Value(closureReason),
    createdAt: Value(createdAtUtcMillis),
    updatedAt: Value(updatedAtUtcMillis),
    completedAt: Value(completedAtUtcMillis),
    closedAt: Value(closedAtUtcMillis),
    archivedAt: Value(archivedAtUtcMillis),
  );
}

extension ResolutionScheduleRowMapper on ResolutionScheduleRow {
  ResolutionSchedule toDomain() => ResolutionSchedule(
    id: id,
    resolutionId: resolutionId,
    recurrenceType: RecurrenceType.fromStorageKey(recurrenceType),
    selectedDaysMask: selectedDaysMask,
    intervalDays: intervalDays,
    intervalAnchorDate: intervalAnchorDate == null
        ? null
        : LocalDate.parse(intervalAnchorDate!),
    weeklyTargetCount: weeklyTargetCount,
    preferredTimeMinutes: preferredTimeMinutes,
    expectedDurationMinutes: expectedDurationMinutes,
    dailyQuantity: dailyQuantity,
    remindersEnabled: remindersEnabled == 1,
    reminderDaysMask: reminderDaysMask,
    reminderOffsetMinutes: reminderOffsetMinutes,
    effectiveFrom: LocalDate.parse(effectiveFrom),
    effectiveTo: effectiveTo == null ? null : LocalDate.parse(effectiveTo!),
    createdAtUtcMillis: createdAt,
  );
}

extension ResolutionScheduleDomainMapper on ResolutionSchedule {
  ResolutionSchedulesCompanion toCompanion() => ResolutionSchedulesCompanion(
    id: Value(id),
    resolutionId: Value(resolutionId),
    recurrenceType: Value(recurrenceType.storageKey),
    selectedDaysMask: Value(selectedDaysMask),
    intervalDays: Value(intervalDays),
    intervalAnchorDate: Value(intervalAnchorDate?.toIsoString()),
    weeklyTargetCount: Value(weeklyTargetCount),
    preferredTimeMinutes: Value(preferredTimeMinutes),
    expectedDurationMinutes: Value(expectedDurationMinutes),
    dailyQuantity: Value(dailyQuantity),
    remindersEnabled: Value(remindersEnabled ? 1 : 0),
    reminderDaysMask: Value(reminderDaysMask),
    reminderOffsetMinutes: Value(reminderOffsetMinutes),
    effectiveFrom: Value(effectiveFrom.toIsoString()),
    effectiveTo: Value(effectiveTo?.toIsoString()),
    createdAt: Value(createdAtUtcMillis),
  );
}

extension ResolutionMilestoneRowMapper on ResolutionMilestoneRow {
  ResolutionMilestone toDomain() => ResolutionMilestone(
    id: id,
    resolutionId: resolutionId,
    title: title,
    description: description,
    sequence: sequence,
    isCompleted: isCompleted == 1,
    completedAtUtcMillis: completedAt,
    createdAtUtcMillis: createdAt,
  );
}

extension ResolutionMilestoneDomainMapper on ResolutionMilestone {
  ResolutionMilestonesCompanion toCompanion() => ResolutionMilestonesCompanion(
    id: Value(id),
    resolutionId: Value(resolutionId),
    title: Value(title),
    description: Value(description),
    sequence: Value(sequence),
    isCompleted: Value(isCompleted ? 1 : 0),
    completedAt: Value(completedAtUtcMillis),
    createdAt: Value(createdAtUtcMillis),
  );
}

extension ResolutionPauseRowMapper on ResolutionPauseRow {
  ResolutionPauseRecord toDomain() => ResolutionPauseRecord(
    id: id,
    resolutionId: resolutionId,
    pausedAtUtcMillis: pausedAt,
    pausedLocalDate: LocalDate.parse(pausedLocalDate),
    resumedAtUtcMillis: resumedAt,
    resumedLocalDate: resumedLocalDate == null
        ? null
        : LocalDate.parse(resumedLocalDate!),
    reason: reason,
    pausePolicy: PausePolicy.fromStorageKey(pausePolicy),
    resumeNudgeAtUtcMillis: resumeNudgeAt,
    extendedDaysApplied: extendedDaysApplied,
  );
}

extension ResolutionPauseDomainMapper on ResolutionPauseRecord {
  ResolutionPauseHistoryCompanion toCompanion() =>
      ResolutionPauseHistoryCompanion(
        id: Value(id),
        resolutionId: Value(resolutionId),
        pausedAt: Value(pausedAtUtcMillis),
        pausedLocalDate: Value(pausedLocalDate.toIsoString()),
        resumedAt: Value(resumedAtUtcMillis),
        resumedLocalDate: Value(resumedLocalDate?.toIsoString()),
        reason: Value(reason),
        pausePolicy: Value(pausePolicy.storageKey),
        resumeNudgeAt: Value(resumeNudgeAtUtcMillis),
        extendedDaysApplied: Value(extendedDaysApplied),
      );
}

extension ResolutionAuditEventRowMapper on ResolutionAuditEventRow {
  ResolutionAuditEvent toDomain() => ResolutionAuditEvent(
    id: id,
    resolutionId: resolutionId,
    eventType: AuditEventType.fromStorageKey(eventType),
    fromStatus: fromStatus == null
        ? null
        : ResolutionStatus.fromStorageKey(fromStatus!),
    toStatus: ResolutionStatus.fromStorageKey(toStatus),
    metadataJson: metadataJson,
    occurredAtUtcMillis: occurredAt,
  );
}

extension ResolutionAuditEventDomainMapper on ResolutionAuditEvent {
  ResolutionAuditEventsCompanion toCompanion() =>
      ResolutionAuditEventsCompanion(
        id: Value(id),
        resolutionId: Value(resolutionId),
        eventType: Value(eventType.storageKey),
        fromStatus: Value(fromStatus?.storageKey),
        toStatus: Value(toStatus.storageKey),
        metadataJson: Value(metadataJson),
        occurredAt: Value(occurredAtUtcMillis),
      );
}

extension TargetProgressLogRowMapper on TargetProgressLogRow {
  TargetProgressEntry toDomain() => TargetProgressEntry(
    id: id,
    resolutionId: resolutionId,
    deltaValue: deltaValue,
    sourceType: ProgressSourceType.fromStorageKey(sourceType),
    sourceActivityLogId: sourceActivityLogId,
    loggedLocalDate: LocalDate.parse(loggedLocalDate),
    note: note,
    createdAtUtcMillis: createdAt,
  );
}

extension TargetProgressEntryDomainMapper on TargetProgressEntry {
  TargetProgressLogsCompanion toCompanion() => TargetProgressLogsCompanion(
    id: Value(id),
    resolutionId: Value(resolutionId),
    deltaValue: Value(deltaValue),
    sourceType: Value(sourceType.storageKey),
    sourceActivityLogId: Value(sourceActivityLogId),
    loggedLocalDate: Value(loggedLocalDate.toIsoString()),
    note: Value(note),
    createdAt: Value(createdAtUtcMillis),
  );
}
