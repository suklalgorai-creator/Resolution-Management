import '../entities/activity_log.dart';
import '../entities/daily_task.dart';

/// Cross-module port allowing Daily Accountability execution workflows to
/// synchronize measurable Resolution target progress without writing directly to
/// Resolution tables (`08-daily-accountability-architecture` §3).
abstract interface class ActivityTargetAttributionPort {
  /// Synchronizes target progress attribution for [task] and [newLog] inside
  /// the caller's active database transaction, replacing any attribution tied
  /// to [priorTaskActivityLogIds] so superseding logs never double-count.
  ///
  /// Returns the updated `achievedValue` when measurable target attribution
  /// applied, or `null` when the task's source has no compatible measurable
  /// target (e.g. Habits or qualitative/milestone-only Resolutions).
  Future<double?> syncTaskActivityProgress({
    required DailyTask task,
    required ActivityLog newLog,
    required List<String> priorTaskActivityLogIds,
  });
}

/// Default no-op adapter for isolated tests or non-target contexts.
final class NoopActivityTargetAttributionPort
    implements ActivityTargetAttributionPort {
  const NoopActivityTargetAttributionPort();

  @override
  Future<double?> syncTaskActivityProgress({
    required DailyTask task,
    required ActivityLog newLog,
    required List<String> priorTaskActivityLogIds,
  }) async => null;
}
