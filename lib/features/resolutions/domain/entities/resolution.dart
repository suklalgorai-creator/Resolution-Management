import '../../../../core/utils/local_date.dart';

enum ResolutionCategory {
  healthFitness('health_fitness'),
  education('education'),
  career('career'),
  personalDevelopment('personal_development'),
  finance('finance'),
  relationships('relationships'),
  lifestyle('lifestyle'),
  other('other');

  const ResolutionCategory(this.storageKey);
  final String storageKey;

  static ResolutionCategory fromStorageKey(String key) => values.firstWhere(
    (e) => e.storageKey == key,
    orElse: () => throw ArgumentError('Unknown category: $key'),
  );
}

enum ResolutionPriority {
  high('high', 0),
  medium('medium', 1),
  low('low', 2);

  const ResolutionPriority(this.storageKey, this.sortRank);
  final String storageKey;
  final int sortRank;

  static ResolutionPriority fromStorageKey(String key) => values.firstWhere(
    (e) => e.storageKey == key,
    orElse: () => throw ArgumentError('Unknown priority: $key'),
  );
}

enum ResolutionStatus {
  draft('draft'),
  active('active'),
  paused('paused'),
  completed('completed'),
  notAchieved('not_achieved'),
  archived('archived');

  const ResolutionStatus(this.storageKey);
  final String storageKey;

  bool get isTerminal =>
      this == ResolutionStatus.completed ||
      this == ResolutionStatus.notAchieved;

  static ResolutionStatus fromStorageKey(String key) => values.firstWhere(
    (e) => e.storageKey == key,
    orElse: () => throw ArgumentError('Unknown status: $key'),
  );
}

enum ResolutionAccent {
  blue('blue'),
  pink('pink'),
  orange('orange');

  const ResolutionAccent(this.storageKey);
  final String storageKey;

  static ResolutionAccent fromStorageKey(String key) => values.firstWhere(
    (e) => e.storageKey == key,
    orElse: () => throw ArgumentError('Unknown accent: $key'),
  );
}

/// Immutable domain entity representing a long-term personal resolution.
final class Resolution {
  const Resolution({
    required this.id,
    this.ownerId,
    required this.title,
    this.description,
    this.motivation,
    this.category,
    this.priority = ResolutionPriority.medium,
    required this.status,
    this.preArchiveStatus,
    this.iconKey,
    this.accentKey,
    this.startDate,
    this.endDate,
    this.firstActivatedLocalDate,
    required this.timezone,
    this.targetValue,
    this.targetUnit,
    this.achievedValue = 0.0,
    this.deadlineReminderDaysBefore,
    this.closureReason,
    required this.createdAtUtcMillis,
    required this.updatedAtUtcMillis,
    this.completedAtUtcMillis,
    this.closedAtUtcMillis,
    this.archivedAtUtcMillis,
  });

  final String id;
  final String? ownerId;
  final String title;
  final String? description;
  final String? motivation;
  final ResolutionCategory? category;
  final ResolutionPriority priority;
  final ResolutionStatus status;
  final ResolutionStatus? preArchiveStatus;
  final String? iconKey;
  final ResolutionAccent? accentKey;
  final LocalDate? startDate;
  final LocalDate? endDate;
  final LocalDate? firstActivatedLocalDate;
  final String timezone;
  final double? targetValue;
  final String? targetUnit;
  final double achievedValue;
  final int? deadlineReminderDaysBefore;
  final String? closureReason;
  final int createdAtUtcMillis;
  final int updatedAtUtcMillis;
  final int? completedAtUtcMillis;
  final int? closedAtUtcMillis;
  final int? archivedAtUtcMillis;

  bool get isOngoing => endDate == null;
  bool get hasMeasurableTarget => targetValue != null && targetValue! > 0;

  Resolution copyWith({
    Object? ownerId = _sentinel,
    String? title,
    Object? description = _sentinel,
    Object? motivation = _sentinel,
    Object? category = _sentinel,
    ResolutionPriority? priority,
    ResolutionStatus? status,
    Object? preArchiveStatus = _sentinel,
    Object? iconKey = _sentinel,
    Object? accentKey = _sentinel,
    Object? startDate = _sentinel,
    Object? endDate = _sentinel,
    Object? firstActivatedLocalDate = _sentinel,
    String? timezone,
    Object? targetValue = _sentinel,
    Object? targetUnit = _sentinel,
    double? achievedValue,
    Object? deadlineReminderDaysBefore = _sentinel,
    Object? closureReason = _sentinel,
    int? updatedAtUtcMillis,
    Object? completedAtUtcMillis = _sentinel,
    Object? closedAtUtcMillis = _sentinel,
    Object? archivedAtUtcMillis = _sentinel,
  }) {
    return Resolution(
      id: id,
      ownerId: identical(ownerId, _sentinel)
          ? this.ownerId
          : ownerId as String?,
      title: title ?? this.title,
      description: identical(description, _sentinel)
          ? this.description
          : description as String?,
      motivation: identical(motivation, _sentinel)
          ? this.motivation
          : motivation as String?,
      category: identical(category, _sentinel)
          ? this.category
          : category as ResolutionCategory?,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      preArchiveStatus: identical(preArchiveStatus, _sentinel)
          ? this.preArchiveStatus
          : preArchiveStatus as ResolutionStatus?,
      iconKey: identical(iconKey, _sentinel)
          ? this.iconKey
          : iconKey as String?,
      accentKey: identical(accentKey, _sentinel)
          ? this.accentKey
          : accentKey as ResolutionAccent?,
      startDate: identical(startDate, _sentinel)
          ? this.startDate
          : startDate as LocalDate?,
      endDate: identical(endDate, _sentinel)
          ? this.endDate
          : endDate as LocalDate?,
      firstActivatedLocalDate: identical(firstActivatedLocalDate, _sentinel)
          ? this.firstActivatedLocalDate
          : firstActivatedLocalDate as LocalDate?,
      timezone: timezone ?? this.timezone,
      targetValue: identical(targetValue, _sentinel)
          ? this.targetValue
          : targetValue as double?,
      targetUnit: identical(targetUnit, _sentinel)
          ? this.targetUnit
          : targetUnit as String?,
      achievedValue: achievedValue ?? this.achievedValue,
      deadlineReminderDaysBefore:
          identical(deadlineReminderDaysBefore, _sentinel)
          ? this.deadlineReminderDaysBefore
          : deadlineReminderDaysBefore as int?,
      closureReason: identical(closureReason, _sentinel)
          ? this.closureReason
          : closureReason as String?,
      createdAtUtcMillis: createdAtUtcMillis,
      updatedAtUtcMillis: updatedAtUtcMillis ?? this.updatedAtUtcMillis,
      completedAtUtcMillis: identical(completedAtUtcMillis, _sentinel)
          ? this.completedAtUtcMillis
          : completedAtUtcMillis as int?,
      closedAtUtcMillis: identical(closedAtUtcMillis, _sentinel)
          ? this.closedAtUtcMillis
          : closedAtUtcMillis as int?,
      archivedAtUtcMillis: identical(archivedAtUtcMillis, _sentinel)
          ? this.archivedAtUtcMillis
          : archivedAtUtcMillis as int?,
    );
  }
}

const Object _sentinel = Object();
