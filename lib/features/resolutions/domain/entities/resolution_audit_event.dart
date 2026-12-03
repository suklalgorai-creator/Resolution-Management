import 'resolution.dart';

enum AuditEventType {
  created('created'),
  statusChanged('status_changed'),
  deadlineExtended('deadline_extended'),
  targetUpdated('target_updated'),
  scheduleUpdated('schedule_updated'),
  priorityChanged('priority_changed');

  const AuditEventType(this.storageKey);
  final String storageKey;

  static AuditEventType fromStorageKey(String key) => values.firstWhere(
    (e) => e.storageKey == key,
    orElse: () => throw ArgumentError('Unknown audit event type: $key'),
  );
}

/// Immutable history record of lifecycle or plan revisions (`BR-10`, `BR-11`).
final class ResolutionAuditEvent {
  const ResolutionAuditEvent({
    required this.id,
    required this.resolutionId,
    required this.eventType,
    this.fromStatus,
    required this.toStatus,
    this.metadataJson,
    required this.occurredAtUtcMillis,
  });

  final String id;
  final String resolutionId;
  final AuditEventType eventType;
  final ResolutionStatus? fromStatus;
  final ResolutionStatus toStatus;
  final String? metadataJson;
  final int occurredAtUtcMillis;
}
