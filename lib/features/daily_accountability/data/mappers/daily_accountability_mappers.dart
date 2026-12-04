import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/local_date.dart';
import '../../domain/entities/activity_log.dart';
import '../../domain/entities/daily_task.dart';
import '../../domain/enums/activity_log_event_type.dart';
import '../../domain/enums/activity_source_type.dart';
import '../../domain/enums/daily_task_status.dart';

extension DailyTaskRowMapper on DailyTaskRow {
  DailyTask toDomain() => DailyTask(
    id: id,
    sourceType: ActivitySourceType.fromStorageKey(sourceType),
    sourceId: sourceId,
    scheduleVersionId: scheduleVersionId,
    localDate: LocalDate.parse(localDate),
    slotIndex: slotIndex,
    titleSnapshot: titleSnapshot,
    categorySnapshot: categorySnapshot,
    preferredTimeMinutes: preferredTimeMinutes,
    expectedDurationMinutes: expectedDurationMinutes,
    plannedQuantity: plannedQuantity,
    quantityUnit: quantityUnit,
    status: DailyTaskStatus.fromStorageKey(status),
    timezone: timezone,
    createdAtUtcMillis: createdAt,
    updatedAtUtcMillis: updatedAt,
    completedAtUtcMillis: completedAt,
    deletedAtUtcMillis: deletedAt,
  );
}

extension DailyTaskDomainMapper on DailyTask {
  DailyTasksCompanion toCompanion() => DailyTasksCompanion(
    id: Value(id),
    sourceType: Value(sourceType.storageKey),
    sourceId: Value(sourceId),
    scheduleVersionId: Value(scheduleVersionId),
    localDate: Value(localDate.toIsoString()),
    slotIndex: Value(slotIndex),
    titleSnapshot: Value(titleSnapshot),
    categorySnapshot: Value(categorySnapshot),
    preferredTimeMinutes: Value(preferredTimeMinutes),
    expectedDurationMinutes: Value(expectedDurationMinutes),
    plannedQuantity: Value(plannedQuantity),
    quantityUnit: Value(quantityUnit),
    status: Value(status.storageKey),
    timezone: Value(timezone),
    createdAt: Value(createdAtUtcMillis),
    updatedAt: Value(updatedAtUtcMillis),
    completedAt: Value(completedAtUtcMillis),
    deletedAt: Value(deletedAtUtcMillis),
  );
}

extension ActivityLogRowMapper on ActivityLogRow {
  ActivityLog toDomain() => ActivityLog(
    id: id,
    dailyTaskId: dailyTaskId,
    sourceType: ActivitySourceType.fromStorageKey(sourceType),
    sourceId: sourceId,
    loggedLocalDate: LocalDate.parse(loggedLocalDate),
    eventType: ActivityLogEventType.fromStorageKey(eventType),
    actualQuantity: actualQuantity,
    quantityUnit: quantityUnit,
    actualDurationMinutes: actualDurationMinutes,
    note: note,
    supersedesLogId: supersedesLogId,
    isCurrent: isCurrent == 1,
    timezone: timezone,
    occurredAtUtcMillis: occurredAt,
    createdAtUtcMillis: createdAt,
  );
}

extension ActivityLogDomainMapper on ActivityLog {
  ActivityLogsCompanion toCompanion() => ActivityLogsCompanion(
    id: Value(id),
    dailyTaskId: Value(dailyTaskId),
    sourceType: Value(sourceType.storageKey),
    sourceId: Value(sourceId),
    loggedLocalDate: Value(loggedLocalDate.toIsoString()),
    eventType: Value(eventType.storageKey),
    actualQuantity: Value(actualQuantity),
    quantityUnit: Value(quantityUnit),
    actualDurationMinutes: Value(actualDurationMinutes),
    note: Value(note),
    supersedesLogId: Value(supersedesLogId),
    isCurrent: Value(isCurrent ? 1 : 0),
    timezone: Value(timezone),
    occurredAt: Value(occurredAtUtcMillis),
    createdAt: Value(createdAtUtcMillis),
  );
}
