import '../../../../core/utils/local_date.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/daily_task.dart';
import '../enums/daily_task_status.dart';
import 'daily_task_lifecycle_policy.dart';

/// Explicit local-calendar rollover policy (`BR-08`, `08-daily-accountability` §4.2):
///
/// A scheduled task is eligible to be rolled over to `missed` strictly when:
/// 1. It is active (non-deleted),
/// 2. Its current status is unfinished (`not_started` or `in_progress`), AND
/// 3. Its local calendar date is strictly before the user's current `today`
///    in their resolved IANA timezone (`task.localDate < today`).
///
/// Future dates (`> today`) and the active execution day (`== today`) are never
/// automatically or manually marked missed, avoiding arbitrary clock cutoffs.
abstract final class MissedTaskPolicy {
  static bool isEligibleForRollover(
    DailyTask task, {
    required LocalDate today,
  }) {
    if (task.isDeleted) return false;
    return DailyTaskLifecyclePolicy.canTransition(
      from: task.status,
      to: DailyTaskStatus.missed,
      taskDate: task.localDate,
      today: today,
      isSystemRollover: true,
    );
  }

  static void assertEligibleForRollover(
    DailyTask task, {
    required LocalDate today,
  }) {
    if (task.isDeleted) {
      throw const ResolutionNotFoundException(
        'Deleted daily tasks cannot be rolled over to missed.',
      );
    }
    DailyTaskLifecyclePolicy.assertTransitionAllowed(
      from: task.status,
      to: DailyTaskStatus.missed,
      taskDate: task.localDate,
      today: today,
      isSystemRollover: true,
    );
  }
}
