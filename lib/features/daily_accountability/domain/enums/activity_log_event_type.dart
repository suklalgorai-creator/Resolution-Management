/// Factual outcome recorded in an immutable [ActivityLog] entry.
enum ActivityLogEventType {
  completed('completed'),
  partiallyCompleted('partially_completed'),
  intentionallySkipped('intentionally_skipped'),
  missed('missed'),
  reverted('reverted');

  const ActivityLogEventType(this.storageKey);
  final String storageKey;

  static ActivityLogEventType fromStorageKey(String key) => values.firstWhere(
    (e) => e.storageKey == key,
    orElse: () => throw ArgumentError('Unknown ActivityLogEventType: $key'),
  );
}
