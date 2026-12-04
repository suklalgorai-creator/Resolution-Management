import '../../../../core/utils/local_date.dart';
import '../../../daily_accountability/domain/entities/daily_task.dart';
import '../../../daily_accountability/domain/enums/activity_source_type.dart';
import '../../../daily_accountability/domain/enums/daily_task_status.dart';
import '../entities/habit.dart';
import '../entities/habit_pause_record.dart';
import 'habit_recurrence_evaluator.dart';

typedef HabitSlotCountResolver = int Function(Habit habit, LocalDate date);

/// Plan output produced by [HabitTaskGenerator] for one independent [Habit].
final class HabitGenerationPlan {
  const HabitGenerationPlan({required this.tasks, required this.validSlots});

  final List<DailyTask> tasks;
  final Set<(LocalDate, int)> validSlots;
}

/// Pure Habit task generator owning Habit recurrence -> [DailyTask] expansion
/// without importing or coupling to Resolution Management.
final class HabitTaskGenerator {
  const HabitTaskGenerator({
    HabitRecurrenceEvaluator recurrenceEvaluator =
        const HabitRecurrenceEvaluator(),
    HabitSlotCountResolver? slotCountResolver,
  }) : _recurrenceEvaluator = recurrenceEvaluator,
       _slotCountResolver = slotCountResolver ?? _defaultSlotCount;

  final HabitRecurrenceEvaluator _recurrenceEvaluator;
  final HabitSlotCountResolver _slotCountResolver;

  static int _defaultSlotCount(Habit habit, LocalDate date) => 1;

  HabitGenerationPlan generate({
    required Habit habit,
    required List<HabitPauseRecord> pauseHistory,
    required LocalDate fromDate,
    required LocalDate toDateInclusive,
    required LocalDate today,
    required String timezone,
    required int nowUtcMillis,
    required String Function() idGenerator,
  }) {
    if (habit.status != HabitStatus.active || toDateInclusive < fromDate) {
      return const HabitGenerationPlan(tasks: [], validSlots: {});
    }

    final effectiveStart = habit.startDate > fromDate
        ? habit.startDate
        : fromDate;
    if (toDateInclusive < effectiveStart) {
      return const HabitGenerationPlan(tasks: [], validSlots: {});
    }

    final tasks = <DailyTask>[];
    final validSlots = <(LocalDate, int)>{};

    var cursor = effectiveStart;
    while (cursor <= toDateInclusive) {
      final eligible = _recurrenceEvaluator.isEligibleOn(
        habit: habit,
        pauseHistory: pauseHistory,
        date: cursor,
        today: today,
      );
      if (eligible) {
        final slotCount = _slotCountResolver(habit, cursor);
        for (var slot = 0; slot < slotCount; slot++) {
          validSlots.add((cursor, slot));
          tasks.add(
            DailyTask(
              id: idGenerator(),
              sourceType: ActivitySourceType.habit,
              sourceId: habit.id,
              localDate: cursor,
              slotIndex: slot,
              titleSnapshot: habit.title,
              categorySnapshot: habit.category.storageKey,
              preferredTimeMinutes: habit.preferredTimeMinutes,
              expectedDurationMinutes: habit.expectedDurationMinutes,
              plannedQuantity: habit.targetQuantity,
              quantityUnit: habit.quantityUnit,
              status: DailyTaskStatus.notStarted,
              timezone: timezone,
              createdAtUtcMillis: nowUtcMillis,
              updatedAtUtcMillis: nowUtcMillis,
            ),
          );
        }
      }
      cursor = cursor.addDays(1);
    }

    return HabitGenerationPlan(
      tasks: List<DailyTask>.unmodifiable(tasks),
      validSlots: Set<(LocalDate, int)>.unmodifiable(validSlots),
    );
  }
}
