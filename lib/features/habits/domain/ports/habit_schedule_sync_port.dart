import '../../../../core/utils/local_date.dart';
import '../entities/habit.dart';
import '../entities/habit_lifecycle_result.dart';

/// Clean-architecture port connecting `features/habits/` lifecycle mutations to
/// Daily Accountability task reconciliation without cross-module table imports.
///
/// Concurrency & lock-ordering contract (`Phase 5.4`, `[F-1]`):
/// 1. [runSerializedMutation] acquires `TaskGenerationCoordinator._serialized`
///    **once** at the outermost mutation boundary before opening a database
///    transaction via `HabitRepository.runInTransaction`.
/// 2. [cancelFutureTasks] and [syncHabitFromDate] MUST execute strictly inside
///    that active [runSerializedMutation] + transaction zone and MUST NOT
///    re-enter `_serialized`.
abstract interface class HabitScheduleSyncPort {
  /// Serializes a Habit lifecycle mutation cleanly against window/task syncs.
  Future<T> runSerializedMutation<T>(Future<T> Function() action);

  /// Soft-cancels unfinished Habit tasks (`not_started`, `in_progress`) with
  /// `localDate >= fromDate` inside the caller's active transaction zone.
  Future<int> cancelFutureTasks({
    required String habitId,
    required LocalDate fromDate,
    required int nowUtcMillis,
  });

  /// Reconciles active Habit tasks from [fromDate] forward inside the caller's
  /// active transaction zone using `habit.status` and pause history.
  Future<HabitTaskSyncCounts> syncHabitFromDate({
    required Habit habit,
    required LocalDate fromDate,
    required int nowUtcMillis,
  });
}
