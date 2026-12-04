import '../../../../core/utils/local_date.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/task_generation_result.dart';
import '../value_objects/daily_task_source_key.dart';

/// Pure policy defining the rolling local-calendar horizon and ISO week bounds.
final class GenerationWindowPolicy {
  const GenerationWindowPolicy();

  /// Approved 14-day rolling horizon (`today .. today + 13`).
  static const int defaultHorizonDays = 14;

  GenerationWindow computeWindow(
    LocalDate today, {
    int horizonDays = defaultHorizonDays,
  }) {
    if (horizonDays < 1) {
      throw const DomainValidationException(
        'Generation horizonDays must be at least 1.',
      );
    }
    return GenerationWindow(
      fromDate: today,
      toDateInclusive: today.addDays(horizonDays - 1),
    );
  }

  /// ISO week start (Monday) containing [date].
  static LocalDate weekStartMonday(LocalDate date) =>
      date.addDays(-(date.weekday - 1));

  /// ISO week end (Sunday) containing [date].
  static LocalDate weekEndSunday(LocalDate date) =>
      weekStartMonday(date).addDays(6);

  /// Distinct ISO week Mondays intersecting [range] in chronological order.
  static List<LocalDate> weekStartsInRange(BoundedDateRange range) {
    final starts = <LocalDate>[];
    var cursor = weekStartMonday(range.fromDate);
    final lastMonday = weekStartMonday(range.toDateInclusive);
    while (cursor <= lastMonday) {
      starts.add(cursor);
      cursor = cursor.addDays(7);
    }
    return List<LocalDate>.unmodifiable(starts);
  }
}
