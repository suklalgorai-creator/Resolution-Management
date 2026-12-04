import '../../../../core/utils/local_date.dart';
import '../enums/activity_source_type.dart';
import '../enums/daily_task_status.dart';
import '../value_objects/daily_task_source_key.dart';

/// Immutable domain entity representing a scheduled daily plan instance.
/// Actual execution facts live separately in [ActivityLog].
final class DailyTask {
  const DailyTask({
    required this.id,
    required this.sourceType,
    required this.sourceId,
    this.scheduleVersionId,
    required this.localDate,
    this.slotIndex = 0,
    required this.titleSnapshot,
    this.categorySnapshot,
    this.preferredTimeMinutes,
    this.expectedDurationMinutes,
    this.plannedQuantity,
    this.quantityUnit,
    required this.status,
    required this.timezone,
    required this.createdAtUtcMillis,
    required this.updatedAtUtcMillis,
    this.completedAtUtcMillis,
    this.deletedAtUtcMillis,
  }) : assert(slotIndex >= 0);

  final String id;
  final ActivitySourceType sourceType;
  final String sourceId;
  final String? scheduleVersionId;
  final LocalDate localDate;
  final int slotIndex;
  final String titleSnapshot;
  final String? categorySnapshot;
  final int? preferredTimeMinutes;
  final int? expectedDurationMinutes;
  final double? plannedQuantity;
  final String? quantityUnit;
  final DailyTaskStatus status;
  final String timezone;
  final int createdAtUtcMillis;
  final int updatedAtUtcMillis;
  final int? completedAtUtcMillis;
  final int? deletedAtUtcMillis;

  bool get isDeleted => deletedAtUtcMillis != null;

  DailyTaskSourceKey get sourceKey => DailyTaskSourceKey(
    sourceType: sourceType,
    sourceId: sourceId,
    localDate: localDate,
    slotIndex: slotIndex,
  );

  DailyTask copyWith({
    String? titleSnapshot,
    Object? scheduleVersionId = _taskSentinel,
    Object? categorySnapshot = _taskSentinel,
    Object? preferredTimeMinutes = _taskSentinel,
    Object? expectedDurationMinutes = _taskSentinel,
    Object? plannedQuantity = _taskSentinel,
    Object? quantityUnit = _taskSentinel,
    DailyTaskStatus? status,
    String? timezone,
    int? updatedAtUtcMillis,
    Object? completedAtUtcMillis = _taskSentinel,
    Object? deletedAtUtcMillis = _taskSentinel,
  }) {
    return DailyTask(
      id: id,
      sourceType: sourceType,
      sourceId: sourceId,
      scheduleVersionId: identical(scheduleVersionId, _taskSentinel)
          ? this.scheduleVersionId
          : scheduleVersionId as String?,
      localDate: localDate,
      slotIndex: slotIndex,
      titleSnapshot: titleSnapshot ?? this.titleSnapshot,
      categorySnapshot: identical(categorySnapshot, _taskSentinel)
          ? this.categorySnapshot
          : categorySnapshot as String?,
      preferredTimeMinutes: identical(preferredTimeMinutes, _taskSentinel)
          ? this.preferredTimeMinutes
          : preferredTimeMinutes as int?,
      expectedDurationMinutes: identical(expectedDurationMinutes, _taskSentinel)
          ? this.expectedDurationMinutes
          : expectedDurationMinutes as int?,
      plannedQuantity: identical(plannedQuantity, _taskSentinel)
          ? this.plannedQuantity
          : plannedQuantity as double?,
      quantityUnit: identical(quantityUnit, _taskSentinel)
          ? this.quantityUnit
          : quantityUnit as String?,
      status: status ?? this.status,
      timezone: timezone ?? this.timezone,
      createdAtUtcMillis: createdAtUtcMillis,
      updatedAtUtcMillis: updatedAtUtcMillis ?? this.updatedAtUtcMillis,
      completedAtUtcMillis: identical(completedAtUtcMillis, _taskSentinel)
          ? this.completedAtUtcMillis
          : completedAtUtcMillis as int?,
      deletedAtUtcMillis: identical(deletedAtUtcMillis, _taskSentinel)
          ? this.deletedAtUtcMillis
          : deletedAtUtcMillis as int?,
    );
  }
}

const Object _taskSentinel = Object();
