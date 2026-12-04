import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../../../resolutions/domain/entities/resolution.dart';
import '../../../resolutions/domain/entities/resolution_schedule.dart';
import '../../../resolutions/domain/ports/daily_schedule_sync_port.dart';
import '../../domain/enums/activity_log_event_type.dart';
import '../../domain/enums/activity_source_type.dart';
import '../../domain/repositories/daily_accountability_repository.dart';
import '../../domain/services/task_generation_coordinator.dart';
import '../../domain/value_objects/daily_task_source_key.dart';

/// Concrete [DailyScheduleSyncPort] adapter backed by
/// [TaskGenerationCoordinator] and [DailyAccountabilityRepository].
final class DriftDailyScheduleSyncAdapter implements DailyScheduleSyncPort {
  const DriftDailyScheduleSyncAdapter({
    required TaskGenerationCoordinator coordinator,
    required DailyAccountabilityRepository dailyRepository,
    required AppClock clock,
  }) : _coordinator = coordinator,
       _dailyRepository = dailyRepository,
       _clock = clock;

  final TaskGenerationCoordinator _coordinator;
  final DailyAccountabilityRepository _dailyRepository;
  final AppClock _clock;

  @override
  Future<void> syncTasksForResolution({
    required Resolution resolution,
    required ResolutionSchedule schedule,
    required LocalDate fromDate,
    required LocalDate toDateInclusive,
  }) async {
    await _coordinator.syncResolution(
      resolution: resolution,
      fallbackSchedule: schedule,
      fromDate: fromDate,
      toDateInclusive: toDateInclusive,
    );
  }

  @override
  Future<void> cancelFutureTasks({
    required String resolutionId,
    required LocalDate fromDate,
  }) async {
    await _coordinator.cancelResolutionFutureTasks(
      resolutionId: resolutionId,
      fromDate: fromDate,
    );
  }

  @override
  Future<List<ActivityLogSummary>> getActivityHistory(
    String resolutionId, {
    LocalDate? fromDate,
    LocalDate? toDateInclusive,
    int limit = 500,
  }) async {
    final today = _clock.todayLocal();
    final boundedEnd = toDateInclusive ?? today;
    final boundedStart = fromDate ?? boundedEnd.addDays(-365);
    if (boundedEnd < boundedStart) {
      return const [];
    }

    final logs = await _dailyRepository.getActivityHistoryForSource(
      sourceType: ActivitySourceType.resolution,
      sourceId: resolutionId,
      range: BoundedDateRange(
        fromDate: boundedStart,
        toDateInclusive: boundedEnd,
      ),
      limit: limit,
    );
    if (logs.isEmpty) return const [];

    final taskStatusById = <String, DailyTaskStatus>{};
    final slotIndexByTaskId = <String, int>{};
    for (final log in logs) {
      if (!taskStatusById.containsKey(log.dailyTaskId)) {
        final task = await _dailyRepository.getTaskById(log.dailyTaskId);
        if (task != null) {
          taskStatusById[log.dailyTaskId] = task.status;
          slotIndexByTaskId[log.dailyTaskId] = task.slotIndex;
        }
      }
    }

    return logs
        .map(
          (log) => ActivityLogSummary(
            activityLogId: log.id,
            resolutionId: log.sourceId,
            localDate: log.loggedLocalDate,
            slotIndex: slotIndexByTaskId[log.dailyTaskId] ?? 0,
            status:
                taskStatusById[log.dailyTaskId] ??
                _fallbackStatusFromEvent(log.eventType),
            loggedQuantity: log.actualQuantity,
          ),
        )
        .toList(growable: false);
  }

  static DailyTaskStatus _fallbackStatusFromEvent(ActivityLogEventType event) {
    return switch (event) {
      ActivityLogEventType.completed => DailyTaskStatus.completed,
      ActivityLogEventType.partiallyCompleted =>
        DailyTaskStatus.partiallyCompleted,
      ActivityLogEventType.intentionallySkipped =>
        DailyTaskStatus.intentionallySkipped,
      ActivityLogEventType.missed => DailyTaskStatus.missed,
      ActivityLogEventType.reverted => DailyTaskStatus.notStarted,
    };
  }
}
