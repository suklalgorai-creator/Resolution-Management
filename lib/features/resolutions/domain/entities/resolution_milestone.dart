/// Ordered milestone checklist item belonging to a resolution.
final class ResolutionMilestone {
  const ResolutionMilestone({
    required this.id,
    required this.resolutionId,
    required this.title,
    this.description,
    required this.sequence,
    this.isCompleted = false,
    this.completedAtUtcMillis,
    required this.createdAtUtcMillis,
  });

  final String id;
  final String resolutionId;
  final String title;
  final String? description;
  final int sequence;
  final bool isCompleted;
  final int? completedAtUtcMillis;
  final int createdAtUtcMillis;

  ResolutionMilestone copyWith({
    String? title,
    Object? description = _milestoneSentinel,
    int? sequence,
    bool? isCompleted,
    Object? completedAtUtcMillis = _milestoneSentinel,
  }) {
    return ResolutionMilestone(
      id: id,
      resolutionId: resolutionId,
      title: title ?? this.title,
      description: identical(description, _milestoneSentinel)
          ? this.description
          : description as String?,
      sequence: sequence ?? this.sequence,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAtUtcMillis: identical(completedAtUtcMillis, _milestoneSentinel)
          ? this.completedAtUtcMillis
          : completedAtUtcMillis as int?,
      createdAtUtcMillis: createdAtUtcMillis,
    );
  }
}

const Object _milestoneSentinel = Object();
