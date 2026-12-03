import '../entities/resolution.dart';

/// Privacy-safe telemetry snapshot shared with Progress Intelligence and
/// Adaptive Assistant (`03-technical-spec` §4). Explicitly omits raw `motivation`.
final class ResolutionTelemetrySnapshot {
  const ResolutionTelemetrySnapshot({
    required this.resolutionId,
    required this.status,
    required this.priority,
    this.timeProgressPercent,
    this.consistencyPercent,
    this.targetProgressPercent,
    this.milestoneProgressPercent,
    required this.pauseCount,
    this.daysUntilDeadline,
  });

  final String resolutionId;
  final ResolutionStatus status;
  final ResolutionPriority priority;
  final double? timeProgressPercent;
  final double? consistencyPercent;
  final double? targetProgressPercent;
  final double? milestoneProgressPercent;
  final int pauseCount;
  final int? daysUntilDeadline;
}

abstract interface class ResolutionSignalsProvider {
  Future<List<ResolutionTelemetrySnapshot>> getActiveTelemetrySnapshots();
}
