import '../../../../core/utils/local_date.dart';
import '../../../habits/domain/entities/habit.dart';
import '../../../habits/domain/entities/habit_lifecycle_result.dart';
import '../../../habits/domain/ports/habit_schedule_sync_port.dart';
import '../../domain/services/task_generation_coordinator.dart';

/// Production [HabitScheduleSyncPort] adapter backed by [TaskGenerationCoordinator].
///
/// Enforces single-entry serialization (`[F-1]`, `[B1-2]`):
/// - [runSerializedMutation] enters `coordinator.runSerialized` once at the
///   outer boundary before `HabitRepository.runInTransaction`.
/// - [cancelFutureTasks] and [syncHabitFromDate] invoke the coordinator's
///   internal un-serialized helpers inside that already-held lock and DB tx.
final class DriftHabitScheduleSyncAdapter implements HabitScheduleSyncPort {
  const DriftHabitScheduleSyncAdapter({
    required TaskGenerationCoordinator coordinator,
  }) : _coordinator = coordinator;

  final TaskGenerationCoordinator _coordinator;

  @override
  Future<T> runSerializedMutation<T>(Future<T> Function() action) =>
      _coordinator.runSerialized(action);

  @override
  Future<int> cancelFutureTasks({
    required String habitId,
    required LocalDate fromDate,
    required int nowUtcMillis,
  }) {
    return _coordinator.cancelHabitFutureTasksUnserialized(
      habitId: habitId,
      fromDate: fromDate,
      nowUtcMillis: nowUtcMillis,
    );
  }

  @override
  Future<HabitTaskSyncCounts> syncHabitFromDate({
    required Habit habit,
    required LocalDate fromDate,
    required int nowUtcMillis,
  }) {
    return _coordinator.syncHabitFromDateUnserialized(
      habit: habit,
      fromDate: fromDate,
      nowUtcMillis: nowUtcMillis,
    );
  }
}
