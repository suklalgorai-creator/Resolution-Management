import '../../../../core/utils/local_date.dart';
import '../../../daily_accountability/domain/enums/daily_task_status.dart';
import '../entities/resolution.dart';
import '../entities/resolution_schedule.dart';

export '../../../daily_accountability/domain/enums/daily_task_status.dart';

final class ActivityLogSummary {
  const ActivityLogSummary({
    required this.activityLogId,
    required this.resolutionId,
    required this.localDate,
    required this.status,
    this.slotIndex = 0,
    this.loggedQuantity,
  });

  final String activityLogId;
  final String resolutionId;
  final LocalDate localDate;
  final DailyTaskStatus status;
  final int slotIndex;
  final double? loggedQuantity;
}

/// Port implemented by the Daily Accountability module (`03-technical-spec` §4).
/// Resolution Management never directly owns `DailyTask` or `ActivityLog` rows.
abstract interface class DailyScheduleSyncPort {
  /// Idempotently generates/updates tasks keyed by `(resolutionId, localDate, slotIndex)`.
  Future<void> syncTasksForResolution({
    required Resolution resolution,
    required ResolutionSchedule schedule,
    required LocalDate fromDate,
    required LocalDate toDateInclusive,
  });

  /// Cancels uncompleted future tasks (`>= fromDate`) on Pause, Complete,
  /// Not Achieved, or Archive (`BR-03`, `BR-04`).
  Future<void> cancelFutureTasks({
    required String resolutionId,
    required LocalDate fromDate,
  });

  /// Bounded read-only activity log history for Detail Screen and Consistency math.
  Future<List<ActivityLogSummary>> getActivityHistory(
    String resolutionId, {
    LocalDate? fromDate,
    LocalDate? toDateInclusive,
    int limit = 500,
  });
}
