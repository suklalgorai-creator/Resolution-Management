/// Distinguishes the originating module of a scheduled daily task.
enum ActivitySourceType {
  resolution('resolution'),
  habit('habit');

  const ActivitySourceType(this.storageKey);
  final String storageKey;

  static ActivitySourceType fromStorageKey(String key) => values.firstWhere(
    (e) => e.storageKey == key,
    orElse: () => throw ArgumentError('Unknown ActivitySourceType: $key'),
  );
}
