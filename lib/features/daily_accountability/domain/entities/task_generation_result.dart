import '../../../../core/utils/local_date.dart';
import '../value_objects/daily_task_source_key.dart';

/// Inclusive local calendar window for rolling task generation.
final class GenerationWindow {
  GenerationWindow({required this.fromDate, required this.toDateInclusive})
    : assert(toDateInclusive >= fromDate);

  final LocalDate fromDate;
  final LocalDate toDateInclusive;

  int get dayCount => fromDate.daysInclusiveTo(toDateInclusive);

  bool contains(LocalDate date) => date >= fromDate && date <= toDateInclusive;

  BoundedDateRange toBoundedDateRange() =>
      BoundedDateRange(fromDate: fromDate, toDateInclusive: toDateInclusive);
}

/// Structured metrics returned by a deterministic Phase 5.2 generation run.
final class TaskGenerationResult {
  const TaskGenerationResult({
    required this.window,
    required this.resolvedTimezone,
    required this.isFallbackTimezone,
    required this.expectedDailyTaskCount,
    required this.insertedCount,
    required this.updatedCount,
    required this.unchangedCount,
    required this.cancelledObsoleteCount,
    required this.flexibleWeeklyItems,
  });

  final GenerationWindow window;
  final String resolvedTimezone;
  final bool isFallbackTimezone;
  final int expectedDailyTaskCount;
  final int insertedCount;
  final int updatedCount;
  final int unchangedCount;
  final int cancelledObsoleteCount;
  final List<FlexibleWeeklyProgress> flexibleWeeklyItems;

  int get flexibleWeeklyCount => flexibleWeeklyItems.length;
}
