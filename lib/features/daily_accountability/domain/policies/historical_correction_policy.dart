import '../../../../core/utils/local_date.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';

/// Approved historical correction policy (`Decision 3`):
/// Users may record or correct daily accountability entries only within the
/// last 30 local calendar days (`[today - 30 days, today]`).
/// Older records (`daysAgo > 30`) are read-only; future dates (`> today`)
/// cannot be logged or completed (`BR-08`).
abstract final class HistoricalCorrectionPolicy {
  static const int correctionWindowDays = 30;

  static LocalDate oldestPermittedDate(LocalDate today) =>
      today.addDays(-correctionWindowDays);

  static bool isFutureDate(LocalDate targetDate, {required LocalDate today}) =>
      targetDate > today;

  static bool isEditableDate(LocalDate targetDate, {required LocalDate today}) {
    if (targetDate > today) return false;
    final daysAgo = today.differenceInDays(targetDate);
    return daysAgo >= 0 && daysAgo <= correctionWindowDays;
  }

  static void assertEditable(LocalDate targetDate, {required LocalDate today}) {
    if (isFutureDate(targetDate, today: today)) {
      throw const DomainValidationException(
        'Future tasks cannot be completed, skipped, or modified (BR-08).',
      );
    }
    if (!isEditableDate(targetDate, today: today)) {
      throw DomainValidationException(
        'Records older than $correctionWindowDays local calendar days are '
        'read-only (oldest editable date: '
        '${oldestPermittedDate(today).toIsoString()}).',
      );
    }
  }
}
