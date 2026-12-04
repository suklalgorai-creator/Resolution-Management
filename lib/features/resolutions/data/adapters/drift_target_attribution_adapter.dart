import '../../../daily_accountability/domain/entities/activity_log.dart';
import '../../../daily_accountability/domain/entities/daily_task.dart';
import '../../../daily_accountability/domain/enums/activity_log_event_type.dart';
import '../../../daily_accountability/domain/enums/activity_source_type.dart';
import '../../../daily_accountability/domain/ports/target_attribution_port.dart';
import '../../domain/repositories/resolution_repository.dart';
import '../../domain/usecases/record_target_progress.dart';

/// Bridges Daily Accountability execution outcomes to measurable Resolution
/// targets via [RecordTargetProgress] without bypassing module boundaries.
final class DriftTargetAttributionAdapter
    implements ActivityTargetAttributionPort {
  const DriftTargetAttributionAdapter({
    required ResolutionRepository resolutionRepository,
    required RecordTargetProgress recordTargetProgress,
  }) : _resolutionRepository = resolutionRepository,
       _recordTargetProgress = recordTargetProgress;

  final ResolutionRepository _resolutionRepository;
  final RecordTargetProgress _recordTargetProgress;

  @override
  Future<double?> syncTaskActivityProgress({
    required DailyTask task,
    required ActivityLog newLog,
    required List<String> priorTaskActivityLogIds,
  }) async {
    if (task.sourceType != ActivitySourceType.resolution) {
      return null;
    }
    final resolution = await _resolutionRepository.getById(task.sourceId);
    if (resolution == null ||
        resolution.targetValue == null ||
        resolution.targetValue! <= 0) {
      return null;
    }

    final deltaValue = _computeCompatibleDelta(
      resolutionTargetUnit: resolution.targetUnit,
      task: task,
      newLog: newLog,
    );
    if (deltaValue == null) {
      // Incompatible units (e.g., task logged duration minutes vs book count):
      // still clear any prior credit if task was skipped, missed, or reverted.
      if (priorTaskActivityLogIds.isEmpty) {
        return null;
      }
      return _recordTargetProgress.syncFromActivity(
        resolutionId: resolution.id,
        activityLogId: newLog.id,
        deltaValue: 0.0,
        loggedLocalDate: newLog.loggedLocalDate,
        note: newLog.note,
        priorTaskActivityLogIds: priorTaskActivityLogIds,
      );
    }

    return _recordTargetProgress.syncFromActivity(
      resolutionId: resolution.id,
      activityLogId: newLog.id,
      deltaValue: deltaValue,
      loggedLocalDate: newLog.loggedLocalDate,
      note: newLog.note,
      priorTaskActivityLogIds: priorTaskActivityLogIds,
    );
  }

  static double? _computeCompatibleDelta({
    required String? resolutionTargetUnit,
    required DailyTask task,
    required ActivityLog newLog,
  }) {
    switch (newLog.eventType) {
      case ActivityLogEventType.intentionallySkipped:
      case ActivityLogEventType.missed:
      case ActivityLogEventType.reverted:
        return 0.0;
      case ActivityLogEventType.completed:
      case ActivityLogEventType.partiallyCompleted:
        final qty =
            newLog.actualQuantity ??
            (newLog.eventType == ActivityLogEventType.completed
                ? task.plannedQuantity
                : null);
        if (qty == null || qty < 0) return null;
        final logUnit = (newLog.quantityUnit ?? task.quantityUnit)?.trim();
        final targetUnit = resolutionTargetUnit?.trim();
        if (targetUnit != null &&
            targetUnit.isNotEmpty &&
            logUnit != null &&
            logUnit.isNotEmpty &&
            targetUnit.toLowerCase() != logUnit.toLowerCase()) {
          return null;
        }
        return qty;
    }
  }
}
