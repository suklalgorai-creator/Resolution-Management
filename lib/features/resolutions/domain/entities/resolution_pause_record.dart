import '../../../../core/utils/local_date.dart';

enum PausePolicy {
  extendDeadline('extend_deadline'),
  keepDeadline('keep_deadline');

  const PausePolicy(this.storageKey);
  final String storageKey;

  static PausePolicy fromStorageKey(String key) => values.firstWhere(
    (e) => e.storageKey == key,
    orElse: () => throw ArgumentError('Unknown pause policy: $key'),
  );
}

/// Recorded pause/resume window (`BR-04`, `BR-09`, `BR-10`).
final class ResolutionPauseRecord {
  const ResolutionPauseRecord({
    required this.id,
    required this.resolutionId,
    required this.pausedAtUtcMillis,
    required this.pausedLocalDate,
    this.resumedAtUtcMillis,
    this.resumedLocalDate,
    this.reason,
    required this.pausePolicy,
    this.resumeNudgeAtUtcMillis,
    this.extendedDaysApplied = 0,
  });

  final String id;
  final String resolutionId;
  final int pausedAtUtcMillis;
  final LocalDate pausedLocalDate;
  final int? resumedAtUtcMillis;
  final LocalDate? resumedLocalDate;
  final String? reason;
  final PausePolicy pausePolicy;
  final int? resumeNudgeAtUtcMillis;
  final int extendedDaysApplied;

  bool get isCurrentlyPaused => resumedAtUtcMillis == null;

  /// Half-open `[pausedLocalDate, resumedLocalDate)` when closed;
  /// closed `[pausedLocalDate, today]` while currently paused (`03-technical-spec` §2.1).
  bool containsDate(LocalDate date, {required LocalDate today}) {
    if (date < pausedLocalDate) return false;
    if (resumedLocalDate != null) {
      return date < resumedLocalDate!;
    }
    return date <= today;
  }

  ResolutionPauseRecord close({
    required int resumedAtUtcMillis,
    required LocalDate resumedLocalDate,
    int extendedDaysApplied = 0,
  }) {
    return ResolutionPauseRecord(
      id: id,
      resolutionId: resolutionId,
      pausedAtUtcMillis: pausedAtUtcMillis,
      pausedLocalDate: pausedLocalDate,
      resumedAtUtcMillis: resumedAtUtcMillis,
      resumedLocalDate: resumedLocalDate,
      reason: reason,
      pausePolicy: pausePolicy,
      resumeNudgeAtUtcMillis: resumeNudgeAtUtcMillis,
      extendedDaysApplied: extendedDaysApplied,
    );
  }
}
