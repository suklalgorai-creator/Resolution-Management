import '../../../../core/utils/local_date.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../enums/activity_source_type.dart';

/// Canonical idempotency key for scheduled daily tasks (`BR-17`).
final class DailyTaskSourceKey {
  const DailyTaskSourceKey({
    required this.sourceType,
    required this.sourceId,
    required this.localDate,
    this.slotIndex = 0,
  }) : assert(slotIndex >= 0);

  final ActivitySourceType sourceType;
  final String sourceId;
  final LocalDate localDate;
  final int slotIndex;

  @override
  bool operator ==(Object other) =>
      other is DailyTaskSourceKey &&
      other.sourceType == sourceType &&
      other.sourceId == sourceId &&
      other.localDate == localDate &&
      other.slotIndex == slotIndex;

  @override
  int get hashCode => Object.hash(sourceType, sourceId, localDate, slotIndex);
}

/// Validated inclusive date window for bounded repository queries (`Standards` §C).
final class BoundedDateRange {
  BoundedDateRange({required this.fromDate, required this.toDateInclusive}) {
    if (toDateInclusive < fromDate) {
      throw const DomainValidationException(
        'BoundedDateRange end date cannot precede start date.',
      );
    }
  }

  final LocalDate fromDate;
  final LocalDate toDateInclusive;

  int get dayCount => fromDate.daysInclusiveTo(toDateInclusive);
}

/// Dynamic weekly progress representation for flexible weekly targets (`Decision 1`).
/// Keeps weekly targets separate from daily task slots rather than fabricating
/// seven artificial daily tasks.
final class FlexibleWeeklyProgress {
  const FlexibleWeeklyProgress({
    required this.resolutionId,
    required this.title,
    required this.weekStartMonday,
    required this.targetCount,
    required this.completedCount,
  }) : assert(targetCount >= 1 && targetCount <= 7),
       assert(completedCount >= 0);

  final String resolutionId;
  final String title;
  final LocalDate weekStartMonday;
  final int targetCount;
  final int completedCount;

  bool get isTargetMet => completedCount >= targetCount;
  String get summaryLabel =>
      'Flexible this week — $completedCount/$targetCount completed';
}
