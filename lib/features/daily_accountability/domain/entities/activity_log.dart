import '../../../../core/utils/local_date.dart';
import '../enums/activity_log_event_type.dart';
import '../enums/activity_source_type.dart';

/// Immutable factual execution record for a scheduled [DailyTask].
///
/// Multiple [ActivityLog] rows may exist per `dailyTaskId` (e.g., incremental
/// partial logs, corrections, and reversals), preserving full factual history
/// without destructive updates. At most one row has `isCurrent == true` per task.
final class ActivityLog {
  const ActivityLog({
    required this.id,
    required this.dailyTaskId,
    required this.sourceType,
    required this.sourceId,
    required this.loggedLocalDate,
    required this.eventType,
    this.actualQuantity,
    this.quantityUnit,
    this.actualDurationMinutes,
    this.note,
    this.supersedesLogId,
    this.isCurrent = true,
    required this.timezone,
    required this.occurredAtUtcMillis,
    required this.createdAtUtcMillis,
  });

  final String id;
  final String dailyTaskId;
  final ActivitySourceType sourceType;
  final String sourceId;
  final LocalDate loggedLocalDate;
  final ActivityLogEventType eventType;
  final double? actualQuantity;
  final String? quantityUnit;
  final int? actualDurationMinutes;
  final String? note;
  final String? supersedesLogId;
  final bool isCurrent;
  final String timezone;
  final int occurredAtUtcMillis;
  final int createdAtUtcMillis;
}
