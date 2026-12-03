/// Canonical lifecycle statuses for scheduled daily tasks (`01-prd` §9, `BR-08`).
enum DailyTaskStatus {
  notStarted('not_started'),
  inProgress('in_progress'),
  completed('completed'),
  partiallyCompleted('partially_completed'),
  missed('missed'),
  intentionallySkipped('intentionally_skipped');

  const DailyTaskStatus(this.storageKey);
  final String storageKey;

  bool get isResolved =>
      this == DailyTaskStatus.completed ||
      this == DailyTaskStatus.partiallyCompleted ||
      this == DailyTaskStatus.intentionallySkipped ||
      this == DailyTaskStatus.missed;

  bool get isUnfinished =>
      this == DailyTaskStatus.notStarted || this == DailyTaskStatus.inProgress;

  static DailyTaskStatus fromStorageKey(String key) => values.firstWhere(
    (e) => e.storageKey == key,
    orElse: () => throw ArgumentError('Unknown DailyTaskStatus: $key'),
  );
}
