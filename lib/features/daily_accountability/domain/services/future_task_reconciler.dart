import '../../../../core/utils/local_date.dart';
import '../entities/daily_task.dart';
import '../enums/activity_source_type.dart';
import '../repositories/daily_accountability_repository.dart';
import '../value_objects/daily_task_source_key.dart';

/// Soft-cancels obsolete unfinished future tasks for one source inside a date
/// range without affecting completed/resolved rows or `ActivityLog` history.
final class FutureTaskReconciler {
  const FutureTaskReconciler(this._repository);

  final DailyAccountabilityRepository _repository;

  /// Pure domain selector returning IDs of active unfinished tasks in [existing]
  /// whose `(localDate, slotIndex)` is no longer in [validSlots].
  static List<String> selectObsoleteUnfinishedTaskIds(
    List<DailyTask> existing, {
    required Set<(LocalDate, int)> validSlots,
  }) {
    final obsoleteIds = <String>[];
    for (final task in existing) {
      if (!task.status.isUnfinished) continue;
      if (!validSlots.contains((task.localDate, task.slotIndex))) {
        obsoleteIds.add(task.id);
      }
    }
    return obsoleteIds;
  }

  Future<int> reconcileSource({
    required ActivitySourceType sourceType,
    required String sourceId,
    required LocalDate fromDate,
    required LocalDate toDateInclusive,
    required Set<(LocalDate, int)> validSlots,
    required int nowUtcMillis,
  }) async {
    if (toDateInclusive < fromDate) return 0;

    final existing = await _repository.getTasksForSourceInRange(
      sourceType: sourceType,
      sourceId: sourceId,
      range: BoundedDateRange(
        fromDate: fromDate,
        toDateInclusive: toDateInclusive,
      ),
    );

    final obsoleteIds = selectObsoleteUnfinishedTaskIds(
      existing,
      validSlots: validSlots,
    );
    if (obsoleteIds.isEmpty) return 0;
    return _repository.cancelUnfinishedTasksByIds(
      taskIds: obsoleteIds,
      nowUtcMillis: nowUtcMillis,
    );
  }
}
