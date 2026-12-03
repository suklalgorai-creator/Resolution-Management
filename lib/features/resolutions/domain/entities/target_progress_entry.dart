import '../../../../core/utils/local_date.dart';

enum ProgressSourceType {
  dailyTask('daily_task'),
  manual('manual'),
  adjustment('adjustment');

  const ProgressSourceType(this.storageKey);
  final String storageKey;

  static ProgressSourceType fromStorageKey(String key) => values.firstWhere(
    (e) => e.storageKey == key,
    orElse: () => throw ArgumentError('Unknown progress source: $key'),
  );
}

/// Reversible progress entry contributing to `Resolution.achievedValue`.
final class TargetProgressEntry {
  const TargetProgressEntry({
    required this.id,
    required this.resolutionId,
    required this.deltaValue,
    required this.sourceType,
    this.sourceActivityLogId,
    required this.loggedLocalDate,
    this.note,
    required this.createdAtUtcMillis,
  });

  final String id;
  final String resolutionId;
  final double deltaValue;
  final ProgressSourceType sourceType;
  final String? sourceActivityLogId;
  final LocalDate loggedLocalDate;
  final String? note;
  final int createdAtUtcMillis;
}
