import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/activity_execution_result.dart';
import '../entities/activity_log.dart';
import '../enums/activity_source_type.dart';
import '../repositories/daily_accountability_repository.dart';
import '../value_objects/daily_task_source_key.dart';

/// Read-only audit history retrieval for a task or bounded activity source.
final class GetTaskActivityHistory {
  const GetTaskActivityHistory(this._dailyRepository);

  final DailyAccountabilityRepository _dailyRepository;

  Future<TaskActivityHistoryView> forTask(String dailyTaskId) async {
    final task = await _dailyRepository.getTaskById(dailyTaskId);
    if (task == null) {
      throw ResolutionNotFoundException('DailyTask "$dailyTaskId" not found.');
    }

    final history = await _dailyRepository.getActivityLogsForTask(dailyTaskId);
    final currentMatches = history
        .where((log) => log.isCurrent)
        .toList(growable: false);
    if (currentMatches.length > 1) {
      throw const DomainValidationException(
        'ActivityLog invariant violated: multiple current logs exist.',
      );
    }

    return TaskActivityHistoryView(
      task: task,
      currentLog: currentMatches.isEmpty ? null : currentMatches.single,
      historyNewestFirst: List<ActivityLog>.unmodifiable(history),
    );
  }

  Future<List<ActivityLog>> forSource({
    required ActivitySourceType sourceType,
    required String sourceId,
    required BoundedDateRange range,
    int limit = 100,
    int offset = 0,
  }) {
    return _dailyRepository.getActivityHistoryForSource(
      sourceType: sourceType,
      sourceId: sourceId,
      range: range,
      limit: limit,
      offset: offset,
    );
  }
}
