// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ResolutionsTable extends Resolutions
    with TableInfo<$ResolutionsTable, ResolutionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResolutionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _motivationMeta = const VerificationMeta(
    'motivation',
  );
  @override
  late final GeneratedColumn<String> motivation = GeneratedColumn<String>(
    'motivation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('medium'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _preArchiveStatusMeta = const VerificationMeta(
    'preArchiveStatus',
  );
  @override
  late final GeneratedColumn<String> preArchiveStatus = GeneratedColumn<String>(
    'pre_archive_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accentKeyMeta = const VerificationMeta(
    'accentKey',
  );
  @override
  late final GeneratedColumn<String> accentKey = GeneratedColumn<String>(
    'accent_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstActivatedLocalDateMeta =
      const VerificationMeta('firstActivatedLocalDate');
  @override
  late final GeneratedColumn<String> firstActivatedLocalDate =
      GeneratedColumn<String>(
        'first_activated_local_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetValueMeta = const VerificationMeta(
    'targetValue',
  );
  @override
  late final GeneratedColumn<double> targetValue = GeneratedColumn<double>(
    'target_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetUnitMeta = const VerificationMeta(
    'targetUnit',
  );
  @override
  late final GeneratedColumn<String> targetUnit = GeneratedColumn<String>(
    'target_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _achievedValueMeta = const VerificationMeta(
    'achievedValue',
  );
  @override
  late final GeneratedColumn<double> achievedValue = GeneratedColumn<double>(
    'achieved_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _deadlineReminderDaysBeforeMeta =
      const VerificationMeta('deadlineReminderDaysBefore');
  @override
  late final GeneratedColumn<int> deadlineReminderDaysBefore =
      GeneratedColumn<int>(
        'deadline_reminder_days_before',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _closureReasonMeta = const VerificationMeta(
    'closureReason',
  );
  @override
  late final GeneratedColumn<String> closureReason = GeneratedColumn<String>(
    'closure_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<int> closedAt = GeneratedColumn<int>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    title,
    description,
    motivation,
    category,
    priority,
    status,
    preArchiveStatus,
    iconKey,
    accentKey,
    startDate,
    endDate,
    firstActivatedLocalDate,
    timezone,
    targetValue,
    targetUnit,
    achievedValue,
    deadlineReminderDaysBefore,
    closureReason,
    createdAt,
    updatedAt,
    completedAt,
    closedAt,
    archivedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'resolutions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ResolutionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('motivation')) {
      context.handle(
        _motivationMeta,
        motivation.isAcceptableOrUnknown(data['motivation']!, _motivationMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('pre_archive_status')) {
      context.handle(
        _preArchiveStatusMeta,
        preArchiveStatus.isAcceptableOrUnknown(
          data['pre_archive_status']!,
          _preArchiveStatusMeta,
        ),
      );
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('accent_key')) {
      context.handle(
        _accentKeyMeta,
        accentKey.isAcceptableOrUnknown(data['accent_key']!, _accentKeyMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('first_activated_local_date')) {
      context.handle(
        _firstActivatedLocalDateMeta,
        firstActivatedLocalDate.isAcceptableOrUnknown(
          data['first_activated_local_date']!,
          _firstActivatedLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('target_value')) {
      context.handle(
        _targetValueMeta,
        targetValue.isAcceptableOrUnknown(
          data['target_value']!,
          _targetValueMeta,
        ),
      );
    }
    if (data.containsKey('target_unit')) {
      context.handle(
        _targetUnitMeta,
        targetUnit.isAcceptableOrUnknown(data['target_unit']!, _targetUnitMeta),
      );
    }
    if (data.containsKey('achieved_value')) {
      context.handle(
        _achievedValueMeta,
        achievedValue.isAcceptableOrUnknown(
          data['achieved_value']!,
          _achievedValueMeta,
        ),
      );
    }
    if (data.containsKey('deadline_reminder_days_before')) {
      context.handle(
        _deadlineReminderDaysBeforeMeta,
        deadlineReminderDaysBefore.isAcceptableOrUnknown(
          data['deadline_reminder_days_before']!,
          _deadlineReminderDaysBeforeMeta,
        ),
      );
    }
    if (data.containsKey('closure_reason')) {
      context.handle(
        _closureReasonMeta,
        closureReason.isAcceptableOrUnknown(
          data['closure_reason']!,
          _closureReasonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ResolutionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ResolutionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      motivation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivation'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      preArchiveStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pre_archive_status'],
      ),
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      ),
      accentKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accent_key'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      ),
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
      firstActivatedLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_activated_local_date'],
      ),
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      targetValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_value'],
      ),
      targetUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_unit'],
      ),
      achievedValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}achieved_value'],
      )!,
      deadlineReminderDaysBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deadline_reminder_days_before'],
      ),
      closureReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}closure_reason'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      ),
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}closed_at'],
      ),
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ResolutionsTable createAlias(String alias) {
    return $ResolutionsTable(attachedDatabase, alias);
  }
}

class ResolutionRow extends DataClass implements Insertable<ResolutionRow> {
  final String id;
  final String? ownerId;
  final String title;
  final String? description;
  final String? motivation;
  final String? category;
  final String priority;
  final String status;
  final String? preArchiveStatus;
  final String? iconKey;
  final String? accentKey;
  final String? startDate;
  final String? endDate;
  final String? firstActivatedLocalDate;
  final String timezone;
  final double? targetValue;
  final String? targetUnit;
  final double achievedValue;
  final int? deadlineReminderDaysBefore;
  final String? closureReason;
  final int createdAt;
  final int updatedAt;
  final int? completedAt;
  final int? closedAt;
  final int? archivedAt;
  final int? deletedAt;
  const ResolutionRow({
    required this.id,
    this.ownerId,
    required this.title,
    this.description,
    this.motivation,
    this.category,
    required this.priority,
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
    required this.achievedValue,
    this.deadlineReminderDaysBefore,
    this.closureReason,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.closedAt,
    this.archivedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || motivation != null) {
      map['motivation'] = Variable<String>(motivation);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['priority'] = Variable<String>(priority);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || preArchiveStatus != null) {
      map['pre_archive_status'] = Variable<String>(preArchiveStatus);
    }
    if (!nullToAbsent || iconKey != null) {
      map['icon_key'] = Variable<String>(iconKey);
    }
    if (!nullToAbsent || accentKey != null) {
      map['accent_key'] = Variable<String>(accentKey);
    }
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<String>(startDate);
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    if (!nullToAbsent || firstActivatedLocalDate != null) {
      map['first_activated_local_date'] = Variable<String>(
        firstActivatedLocalDate,
      );
    }
    map['timezone'] = Variable<String>(timezone);
    if (!nullToAbsent || targetValue != null) {
      map['target_value'] = Variable<double>(targetValue);
    }
    if (!nullToAbsent || targetUnit != null) {
      map['target_unit'] = Variable<String>(targetUnit);
    }
    map['achieved_value'] = Variable<double>(achievedValue);
    if (!nullToAbsent || deadlineReminderDaysBefore != null) {
      map['deadline_reminder_days_before'] = Variable<int>(
        deadlineReminderDaysBefore,
      );
    }
    if (!nullToAbsent || closureReason != null) {
      map['closure_reason'] = Variable<String>(closureReason);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(completedAt);
    }
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<int>(closedAt);
    }
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  ResolutionsCompanion toCompanion(bool nullToAbsent) {
    return ResolutionsCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      motivation: motivation == null && nullToAbsent
          ? const Value.absent()
          : Value(motivation),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      priority: Value(priority),
      status: Value(status),
      preArchiveStatus: preArchiveStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(preArchiveStatus),
      iconKey: iconKey == null && nullToAbsent
          ? const Value.absent()
          : Value(iconKey),
      accentKey: accentKey == null && nullToAbsent
          ? const Value.absent()
          : Value(accentKey),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      firstActivatedLocalDate: firstActivatedLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(firstActivatedLocalDate),
      timezone: Value(timezone),
      targetValue: targetValue == null && nullToAbsent
          ? const Value.absent()
          : Value(targetValue),
      targetUnit: targetUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(targetUnit),
      achievedValue: Value(achievedValue),
      deadlineReminderDaysBefore:
          deadlineReminderDaysBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(deadlineReminderDaysBefore),
      closureReason: closureReason == null && nullToAbsent
          ? const Value.absent()
          : Value(closureReason),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ResolutionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ResolutionRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      motivation: serializer.fromJson<String?>(json['motivation']),
      category: serializer.fromJson<String?>(json['category']),
      priority: serializer.fromJson<String>(json['priority']),
      status: serializer.fromJson<String>(json['status']),
      preArchiveStatus: serializer.fromJson<String?>(json['preArchiveStatus']),
      iconKey: serializer.fromJson<String?>(json['iconKey']),
      accentKey: serializer.fromJson<String?>(json['accentKey']),
      startDate: serializer.fromJson<String?>(json['startDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      firstActivatedLocalDate: serializer.fromJson<String?>(
        json['firstActivatedLocalDate'],
      ),
      timezone: serializer.fromJson<String>(json['timezone']),
      targetValue: serializer.fromJson<double?>(json['targetValue']),
      targetUnit: serializer.fromJson<String?>(json['targetUnit']),
      achievedValue: serializer.fromJson<double>(json['achievedValue']),
      deadlineReminderDaysBefore: serializer.fromJson<int?>(
        json['deadlineReminderDaysBefore'],
      ),
      closureReason: serializer.fromJson<String?>(json['closureReason']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      completedAt: serializer.fromJson<int?>(json['completedAt']),
      closedAt: serializer.fromJson<int?>(json['closedAt']),
      archivedAt: serializer.fromJson<int?>(json['archivedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String?>(ownerId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'motivation': serializer.toJson<String?>(motivation),
      'category': serializer.toJson<String?>(category),
      'priority': serializer.toJson<String>(priority),
      'status': serializer.toJson<String>(status),
      'preArchiveStatus': serializer.toJson<String?>(preArchiveStatus),
      'iconKey': serializer.toJson<String?>(iconKey),
      'accentKey': serializer.toJson<String?>(accentKey),
      'startDate': serializer.toJson<String?>(startDate),
      'endDate': serializer.toJson<String?>(endDate),
      'firstActivatedLocalDate': serializer.toJson<String?>(
        firstActivatedLocalDate,
      ),
      'timezone': serializer.toJson<String>(timezone),
      'targetValue': serializer.toJson<double?>(targetValue),
      'targetUnit': serializer.toJson<String?>(targetUnit),
      'achievedValue': serializer.toJson<double>(achievedValue),
      'deadlineReminderDaysBefore': serializer.toJson<int?>(
        deadlineReminderDaysBefore,
      ),
      'closureReason': serializer.toJson<String?>(closureReason),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'completedAt': serializer.toJson<int?>(completedAt),
      'closedAt': serializer.toJson<int?>(closedAt),
      'archivedAt': serializer.toJson<int?>(archivedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  ResolutionRow copyWith({
    String? id,
    Value<String?> ownerId = const Value.absent(),
    String? title,
    Value<String?> description = const Value.absent(),
    Value<String?> motivation = const Value.absent(),
    Value<String?> category = const Value.absent(),
    String? priority,
    String? status,
    Value<String?> preArchiveStatus = const Value.absent(),
    Value<String?> iconKey = const Value.absent(),
    Value<String?> accentKey = const Value.absent(),
    Value<String?> startDate = const Value.absent(),
    Value<String?> endDate = const Value.absent(),
    Value<String?> firstActivatedLocalDate = const Value.absent(),
    String? timezone,
    Value<double?> targetValue = const Value.absent(),
    Value<String?> targetUnit = const Value.absent(),
    double? achievedValue,
    Value<int?> deadlineReminderDaysBefore = const Value.absent(),
    Value<String?> closureReason = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> completedAt = const Value.absent(),
    Value<int?> closedAt = const Value.absent(),
    Value<int?> archivedAt = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
  }) => ResolutionRow(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    motivation: motivation.present ? motivation.value : this.motivation,
    category: category.present ? category.value : this.category,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    preArchiveStatus: preArchiveStatus.present
        ? preArchiveStatus.value
        : this.preArchiveStatus,
    iconKey: iconKey.present ? iconKey.value : this.iconKey,
    accentKey: accentKey.present ? accentKey.value : this.accentKey,
    startDate: startDate.present ? startDate.value : this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    firstActivatedLocalDate: firstActivatedLocalDate.present
        ? firstActivatedLocalDate.value
        : this.firstActivatedLocalDate,
    timezone: timezone ?? this.timezone,
    targetValue: targetValue.present ? targetValue.value : this.targetValue,
    targetUnit: targetUnit.present ? targetUnit.value : this.targetUnit,
    achievedValue: achievedValue ?? this.achievedValue,
    deadlineReminderDaysBefore: deadlineReminderDaysBefore.present
        ? deadlineReminderDaysBefore.value
        : this.deadlineReminderDaysBefore,
    closureReason: closureReason.present
        ? closureReason.value
        : this.closureReason,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  ResolutionRow copyWithCompanion(ResolutionsCompanion data) {
    return ResolutionRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      motivation: data.motivation.present
          ? data.motivation.value
          : this.motivation,
      category: data.category.present ? data.category.value : this.category,
      priority: data.priority.present ? data.priority.value : this.priority,
      status: data.status.present ? data.status.value : this.status,
      preArchiveStatus: data.preArchiveStatus.present
          ? data.preArchiveStatus.value
          : this.preArchiveStatus,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      accentKey: data.accentKey.present ? data.accentKey.value : this.accentKey,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      firstActivatedLocalDate: data.firstActivatedLocalDate.present
          ? data.firstActivatedLocalDate.value
          : this.firstActivatedLocalDate,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      targetValue: data.targetValue.present
          ? data.targetValue.value
          : this.targetValue,
      targetUnit: data.targetUnit.present
          ? data.targetUnit.value
          : this.targetUnit,
      achievedValue: data.achievedValue.present
          ? data.achievedValue.value
          : this.achievedValue,
      deadlineReminderDaysBefore: data.deadlineReminderDaysBefore.present
          ? data.deadlineReminderDaysBefore.value
          : this.deadlineReminderDaysBefore,
      closureReason: data.closureReason.present
          ? data.closureReason.value
          : this.closureReason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ResolutionRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('motivation: $motivation, ')
          ..write('category: $category, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('preArchiveStatus: $preArchiveStatus, ')
          ..write('iconKey: $iconKey, ')
          ..write('accentKey: $accentKey, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('firstActivatedLocalDate: $firstActivatedLocalDate, ')
          ..write('timezone: $timezone, ')
          ..write('targetValue: $targetValue, ')
          ..write('targetUnit: $targetUnit, ')
          ..write('achievedValue: $achievedValue, ')
          ..write('deadlineReminderDaysBefore: $deadlineReminderDaysBefore, ')
          ..write('closureReason: $closureReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ownerId,
    title,
    description,
    motivation,
    category,
    priority,
    status,
    preArchiveStatus,
    iconKey,
    accentKey,
    startDate,
    endDate,
    firstActivatedLocalDate,
    timezone,
    targetValue,
    targetUnit,
    achievedValue,
    deadlineReminderDaysBefore,
    closureReason,
    createdAt,
    updatedAt,
    completedAt,
    closedAt,
    archivedAt,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ResolutionRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.title == this.title &&
          other.description == this.description &&
          other.motivation == this.motivation &&
          other.category == this.category &&
          other.priority == this.priority &&
          other.status == this.status &&
          other.preArchiveStatus == this.preArchiveStatus &&
          other.iconKey == this.iconKey &&
          other.accentKey == this.accentKey &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.firstActivatedLocalDate == this.firstActivatedLocalDate &&
          other.timezone == this.timezone &&
          other.targetValue == this.targetValue &&
          other.targetUnit == this.targetUnit &&
          other.achievedValue == this.achievedValue &&
          other.deadlineReminderDaysBefore == this.deadlineReminderDaysBefore &&
          other.closureReason == this.closureReason &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.completedAt == this.completedAt &&
          other.closedAt == this.closedAt &&
          other.archivedAt == this.archivedAt &&
          other.deletedAt == this.deletedAt);
}

class ResolutionsCompanion extends UpdateCompanion<ResolutionRow> {
  final Value<String> id;
  final Value<String?> ownerId;
  final Value<String> title;
  final Value<String?> description;
  final Value<String?> motivation;
  final Value<String?> category;
  final Value<String> priority;
  final Value<String> status;
  final Value<String?> preArchiveStatus;
  final Value<String?> iconKey;
  final Value<String?> accentKey;
  final Value<String?> startDate;
  final Value<String?> endDate;
  final Value<String?> firstActivatedLocalDate;
  final Value<String> timezone;
  final Value<double?> targetValue;
  final Value<String?> targetUnit;
  final Value<double> achievedValue;
  final Value<int?> deadlineReminderDaysBefore;
  final Value<String?> closureReason;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> completedAt;
  final Value<int?> closedAt;
  final Value<int?> archivedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const ResolutionsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.motivation = const Value.absent(),
    this.category = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.preArchiveStatus = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.accentKey = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.firstActivatedLocalDate = const Value.absent(),
    this.timezone = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.targetUnit = const Value.absent(),
    this.achievedValue = const Value.absent(),
    this.deadlineReminderDaysBefore = const Value.absent(),
    this.closureReason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ResolutionsCompanion.insert({
    required String id,
    this.ownerId = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    this.motivation = const Value.absent(),
    this.category = const Value.absent(),
    this.priority = const Value.absent(),
    required String status,
    this.preArchiveStatus = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.accentKey = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.firstActivatedLocalDate = const Value.absent(),
    required String timezone,
    this.targetValue = const Value.absent(),
    this.targetUnit = const Value.absent(),
    this.achievedValue = const Value.absent(),
    this.deadlineReminderDaysBefore = const Value.absent(),
    this.closureReason = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.completedAt = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       status = Value(status),
       timezone = Value(timezone),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ResolutionRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? motivation,
    Expression<String>? category,
    Expression<String>? priority,
    Expression<String>? status,
    Expression<String>? preArchiveStatus,
    Expression<String>? iconKey,
    Expression<String>? accentKey,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? firstActivatedLocalDate,
    Expression<String>? timezone,
    Expression<double>? targetValue,
    Expression<String>? targetUnit,
    Expression<double>? achievedValue,
    Expression<int>? deadlineReminderDaysBefore,
    Expression<String>? closureReason,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? completedAt,
    Expression<int>? closedAt,
    Expression<int>? archivedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (motivation != null) 'motivation': motivation,
      if (category != null) 'category': category,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (preArchiveStatus != null) 'pre_archive_status': preArchiveStatus,
      if (iconKey != null) 'icon_key': iconKey,
      if (accentKey != null) 'accent_key': accentKey,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (firstActivatedLocalDate != null)
        'first_activated_local_date': firstActivatedLocalDate,
      if (timezone != null) 'timezone': timezone,
      if (targetValue != null) 'target_value': targetValue,
      if (targetUnit != null) 'target_unit': targetUnit,
      if (achievedValue != null) 'achieved_value': achievedValue,
      if (deadlineReminderDaysBefore != null)
        'deadline_reminder_days_before': deadlineReminderDaysBefore,
      if (closureReason != null) 'closure_reason': closureReason,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (closedAt != null) 'closed_at': closedAt,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ResolutionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerId,
    Value<String>? title,
    Value<String?>? description,
    Value<String?>? motivation,
    Value<String?>? category,
    Value<String>? priority,
    Value<String>? status,
    Value<String?>? preArchiveStatus,
    Value<String?>? iconKey,
    Value<String?>? accentKey,
    Value<String?>? startDate,
    Value<String?>? endDate,
    Value<String?>? firstActivatedLocalDate,
    Value<String>? timezone,
    Value<double?>? targetValue,
    Value<String?>? targetUnit,
    Value<double>? achievedValue,
    Value<int?>? deadlineReminderDaysBefore,
    Value<String?>? closureReason,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? completedAt,
    Value<int?>? closedAt,
    Value<int?>? archivedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ResolutionsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      description: description ?? this.description,
      motivation: motivation ?? this.motivation,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      preArchiveStatus: preArchiveStatus ?? this.preArchiveStatus,
      iconKey: iconKey ?? this.iconKey,
      accentKey: accentKey ?? this.accentKey,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      firstActivatedLocalDate:
          firstActivatedLocalDate ?? this.firstActivatedLocalDate,
      timezone: timezone ?? this.timezone,
      targetValue: targetValue ?? this.targetValue,
      targetUnit: targetUnit ?? this.targetUnit,
      achievedValue: achievedValue ?? this.achievedValue,
      deadlineReminderDaysBefore:
          deadlineReminderDaysBefore ?? this.deadlineReminderDaysBefore,
      closureReason: closureReason ?? this.closureReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      closedAt: closedAt ?? this.closedAt,
      archivedAt: archivedAt ?? this.archivedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (motivation.present) {
      map['motivation'] = Variable<String>(motivation.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (preArchiveStatus.present) {
      map['pre_archive_status'] = Variable<String>(preArchiveStatus.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (accentKey.present) {
      map['accent_key'] = Variable<String>(accentKey.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (firstActivatedLocalDate.present) {
      map['first_activated_local_date'] = Variable<String>(
        firstActivatedLocalDate.value,
      );
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (targetValue.present) {
      map['target_value'] = Variable<double>(targetValue.value);
    }
    if (targetUnit.present) {
      map['target_unit'] = Variable<String>(targetUnit.value);
    }
    if (achievedValue.present) {
      map['achieved_value'] = Variable<double>(achievedValue.value);
    }
    if (deadlineReminderDaysBefore.present) {
      map['deadline_reminder_days_before'] = Variable<int>(
        deadlineReminderDaysBefore.value,
      );
    }
    if (closureReason.present) {
      map['closure_reason'] = Variable<String>(closureReason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<int>(closedAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResolutionsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('motivation: $motivation, ')
          ..write('category: $category, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('preArchiveStatus: $preArchiveStatus, ')
          ..write('iconKey: $iconKey, ')
          ..write('accentKey: $accentKey, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('firstActivatedLocalDate: $firstActivatedLocalDate, ')
          ..write('timezone: $timezone, ')
          ..write('targetValue: $targetValue, ')
          ..write('targetUnit: $targetUnit, ')
          ..write('achievedValue: $achievedValue, ')
          ..write('deadlineReminderDaysBefore: $deadlineReminderDaysBefore, ')
          ..write('closureReason: $closureReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('closedAt: $closedAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ResolutionSchedulesTable extends ResolutionSchedules
    with TableInfo<$ResolutionSchedulesTable, ResolutionScheduleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResolutionSchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolutionIdMeta = const VerificationMeta(
    'resolutionId',
  );
  @override
  late final GeneratedColumn<String> resolutionId = GeneratedColumn<String>(
    'resolution_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES resolutions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _recurrenceTypeMeta = const VerificationMeta(
    'recurrenceType',
  );
  @override
  late final GeneratedColumn<String> recurrenceType = GeneratedColumn<String>(
    'recurrence_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedDaysMaskMeta = const VerificationMeta(
    'selectedDaysMask',
  );
  @override
  late final GeneratedColumn<int> selectedDaysMask = GeneratedColumn<int>(
    'selected_days_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalAnchorDateMeta =
      const VerificationMeta('intervalAnchorDate');
  @override
  late final GeneratedColumn<String> intervalAnchorDate =
      GeneratedColumn<String>(
        'interval_anchor_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _weeklyTargetCountMeta = const VerificationMeta(
    'weeklyTargetCount',
  );
  @override
  late final GeneratedColumn<int> weeklyTargetCount = GeneratedColumn<int>(
    'weekly_target_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preferredTimeMinutesMeta =
      const VerificationMeta('preferredTimeMinutes');
  @override
  late final GeneratedColumn<int> preferredTimeMinutes = GeneratedColumn<int>(
    'preferred_time_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expectedDurationMinutesMeta =
      const VerificationMeta('expectedDurationMinutes');
  @override
  late final GeneratedColumn<int> expectedDurationMinutes =
      GeneratedColumn<int>(
        'expected_duration_minutes',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _dailyQuantityMeta = const VerificationMeta(
    'dailyQuantity',
  );
  @override
  late final GeneratedColumn<double> dailyQuantity = GeneratedColumn<double>(
    'daily_quantity',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remindersEnabledMeta = const VerificationMeta(
    'remindersEnabled',
  );
  @override
  late final GeneratedColumn<int> remindersEnabled = GeneratedColumn<int>(
    'reminders_enabled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _reminderDaysMaskMeta = const VerificationMeta(
    'reminderDaysMask',
  );
  @override
  late final GeneratedColumn<int> reminderDaysMask = GeneratedColumn<int>(
    'reminder_days_mask',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderOffsetMinutesMeta =
      const VerificationMeta('reminderOffsetMinutes');
  @override
  late final GeneratedColumn<int> reminderOffsetMinutes = GeneratedColumn<int>(
    'reminder_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _effectiveFromMeta = const VerificationMeta(
    'effectiveFrom',
  );
  @override
  late final GeneratedColumn<String> effectiveFrom = GeneratedColumn<String>(
    'effective_from',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effectiveToMeta = const VerificationMeta(
    'effectiveTo',
  );
  @override
  late final GeneratedColumn<String> effectiveTo = GeneratedColumn<String>(
    'effective_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    resolutionId,
    recurrenceType,
    selectedDaysMask,
    intervalDays,
    intervalAnchorDate,
    weeklyTargetCount,
    preferredTimeMinutes,
    expectedDurationMinutes,
    dailyQuantity,
    remindersEnabled,
    reminderDaysMask,
    reminderOffsetMinutes,
    effectiveFrom,
    effectiveTo,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'resolution_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<ResolutionScheduleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('resolution_id')) {
      context.handle(
        _resolutionIdMeta,
        resolutionId.isAcceptableOrUnknown(
          data['resolution_id']!,
          _resolutionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resolutionIdMeta);
    }
    if (data.containsKey('recurrence_type')) {
      context.handle(
        _recurrenceTypeMeta,
        recurrenceType.isAcceptableOrUnknown(
          data['recurrence_type']!,
          _recurrenceTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recurrenceTypeMeta);
    }
    if (data.containsKey('selected_days_mask')) {
      context.handle(
        _selectedDaysMaskMeta,
        selectedDaysMask.isAcceptableOrUnknown(
          data['selected_days_mask']!,
          _selectedDaysMaskMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_selectedDaysMaskMeta);
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('interval_anchor_date')) {
      context.handle(
        _intervalAnchorDateMeta,
        intervalAnchorDate.isAcceptableOrUnknown(
          data['interval_anchor_date']!,
          _intervalAnchorDateMeta,
        ),
      );
    }
    if (data.containsKey('weekly_target_count')) {
      context.handle(
        _weeklyTargetCountMeta,
        weeklyTargetCount.isAcceptableOrUnknown(
          data['weekly_target_count']!,
          _weeklyTargetCountMeta,
        ),
      );
    }
    if (data.containsKey('preferred_time_minutes')) {
      context.handle(
        _preferredTimeMinutesMeta,
        preferredTimeMinutes.isAcceptableOrUnknown(
          data['preferred_time_minutes']!,
          _preferredTimeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('expected_duration_minutes')) {
      context.handle(
        _expectedDurationMinutesMeta,
        expectedDurationMinutes.isAcceptableOrUnknown(
          data['expected_duration_minutes']!,
          _expectedDurationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('daily_quantity')) {
      context.handle(
        _dailyQuantityMeta,
        dailyQuantity.isAcceptableOrUnknown(
          data['daily_quantity']!,
          _dailyQuantityMeta,
        ),
      );
    }
    if (data.containsKey('reminders_enabled')) {
      context.handle(
        _remindersEnabledMeta,
        remindersEnabled.isAcceptableOrUnknown(
          data['reminders_enabled']!,
          _remindersEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reminder_days_mask')) {
      context.handle(
        _reminderDaysMaskMeta,
        reminderDaysMask.isAcceptableOrUnknown(
          data['reminder_days_mask']!,
          _reminderDaysMaskMeta,
        ),
      );
    }
    if (data.containsKey('reminder_offset_minutes')) {
      context.handle(
        _reminderOffsetMinutesMeta,
        reminderOffsetMinutes.isAcceptableOrUnknown(
          data['reminder_offset_minutes']!,
          _reminderOffsetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('effective_from')) {
      context.handle(
        _effectiveFromMeta,
        effectiveFrom.isAcceptableOrUnknown(
          data['effective_from']!,
          _effectiveFromMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveFromMeta);
    }
    if (data.containsKey('effective_to')) {
      context.handle(
        _effectiveToMeta,
        effectiveTo.isAcceptableOrUnknown(
          data['effective_to']!,
          _effectiveToMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ResolutionScheduleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ResolutionScheduleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      resolutionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolution_id'],
      )!,
      recurrenceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence_type'],
      )!,
      selectedDaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}selected_days_mask'],
      )!,
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      ),
      intervalAnchorDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interval_anchor_date'],
      ),
      weeklyTargetCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_target_count'],
      ),
      preferredTimeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preferred_time_minutes'],
      ),
      expectedDurationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_duration_minutes'],
      ),
      dailyQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}daily_quantity'],
      ),
      remindersEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminders_enabled'],
      )!,
      reminderDaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_days_mask'],
      ),
      reminderOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_offset_minutes'],
      )!,
      effectiveFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_from'],
      )!,
      effectiveTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_to'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ResolutionSchedulesTable createAlias(String alias) {
    return $ResolutionSchedulesTable(attachedDatabase, alias);
  }
}

class ResolutionScheduleRow extends DataClass
    implements Insertable<ResolutionScheduleRow> {
  final String id;
  final String resolutionId;
  final String recurrenceType;
  final int selectedDaysMask;
  final int? intervalDays;
  final String? intervalAnchorDate;
  final int? weeklyTargetCount;
  final int? preferredTimeMinutes;
  final int? expectedDurationMinutes;
  final double? dailyQuantity;
  final int remindersEnabled;
  final int? reminderDaysMask;
  final int reminderOffsetMinutes;
  final String effectiveFrom;
  final String? effectiveTo;
  final int createdAt;
  const ResolutionScheduleRow({
    required this.id,
    required this.resolutionId,
    required this.recurrenceType,
    required this.selectedDaysMask,
    this.intervalDays,
    this.intervalAnchorDate,
    this.weeklyTargetCount,
    this.preferredTimeMinutes,
    this.expectedDurationMinutes,
    this.dailyQuantity,
    required this.remindersEnabled,
    this.reminderDaysMask,
    required this.reminderOffsetMinutes,
    required this.effectiveFrom,
    this.effectiveTo,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['resolution_id'] = Variable<String>(resolutionId);
    map['recurrence_type'] = Variable<String>(recurrenceType);
    map['selected_days_mask'] = Variable<int>(selectedDaysMask);
    if (!nullToAbsent || intervalDays != null) {
      map['interval_days'] = Variable<int>(intervalDays);
    }
    if (!nullToAbsent || intervalAnchorDate != null) {
      map['interval_anchor_date'] = Variable<String>(intervalAnchorDate);
    }
    if (!nullToAbsent || weeklyTargetCount != null) {
      map['weekly_target_count'] = Variable<int>(weeklyTargetCount);
    }
    if (!nullToAbsent || preferredTimeMinutes != null) {
      map['preferred_time_minutes'] = Variable<int>(preferredTimeMinutes);
    }
    if (!nullToAbsent || expectedDurationMinutes != null) {
      map['expected_duration_minutes'] = Variable<int>(expectedDurationMinutes);
    }
    if (!nullToAbsent || dailyQuantity != null) {
      map['daily_quantity'] = Variable<double>(dailyQuantity);
    }
    map['reminders_enabled'] = Variable<int>(remindersEnabled);
    if (!nullToAbsent || reminderDaysMask != null) {
      map['reminder_days_mask'] = Variable<int>(reminderDaysMask);
    }
    map['reminder_offset_minutes'] = Variable<int>(reminderOffsetMinutes);
    map['effective_from'] = Variable<String>(effectiveFrom);
    if (!nullToAbsent || effectiveTo != null) {
      map['effective_to'] = Variable<String>(effectiveTo);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ResolutionSchedulesCompanion toCompanion(bool nullToAbsent) {
    return ResolutionSchedulesCompanion(
      id: Value(id),
      resolutionId: Value(resolutionId),
      recurrenceType: Value(recurrenceType),
      selectedDaysMask: Value(selectedDaysMask),
      intervalDays: intervalDays == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalDays),
      intervalAnchorDate: intervalAnchorDate == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalAnchorDate),
      weeklyTargetCount: weeklyTargetCount == null && nullToAbsent
          ? const Value.absent()
          : Value(weeklyTargetCount),
      preferredTimeMinutes: preferredTimeMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredTimeMinutes),
      expectedDurationMinutes: expectedDurationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedDurationMinutes),
      dailyQuantity: dailyQuantity == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyQuantity),
      remindersEnabled: Value(remindersEnabled),
      reminderDaysMask: reminderDaysMask == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderDaysMask),
      reminderOffsetMinutes: Value(reminderOffsetMinutes),
      effectiveFrom: Value(effectiveFrom),
      effectiveTo: effectiveTo == null && nullToAbsent
          ? const Value.absent()
          : Value(effectiveTo),
      createdAt: Value(createdAt),
    );
  }

  factory ResolutionScheduleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ResolutionScheduleRow(
      id: serializer.fromJson<String>(json['id']),
      resolutionId: serializer.fromJson<String>(json['resolutionId']),
      recurrenceType: serializer.fromJson<String>(json['recurrenceType']),
      selectedDaysMask: serializer.fromJson<int>(json['selectedDaysMask']),
      intervalDays: serializer.fromJson<int?>(json['intervalDays']),
      intervalAnchorDate: serializer.fromJson<String?>(
        json['intervalAnchorDate'],
      ),
      weeklyTargetCount: serializer.fromJson<int?>(json['weeklyTargetCount']),
      preferredTimeMinutes: serializer.fromJson<int?>(
        json['preferredTimeMinutes'],
      ),
      expectedDurationMinutes: serializer.fromJson<int?>(
        json['expectedDurationMinutes'],
      ),
      dailyQuantity: serializer.fromJson<double?>(json['dailyQuantity']),
      remindersEnabled: serializer.fromJson<int>(json['remindersEnabled']),
      reminderDaysMask: serializer.fromJson<int?>(json['reminderDaysMask']),
      reminderOffsetMinutes: serializer.fromJson<int>(
        json['reminderOffsetMinutes'],
      ),
      effectiveFrom: serializer.fromJson<String>(json['effectiveFrom']),
      effectiveTo: serializer.fromJson<String?>(json['effectiveTo']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'resolutionId': serializer.toJson<String>(resolutionId),
      'recurrenceType': serializer.toJson<String>(recurrenceType),
      'selectedDaysMask': serializer.toJson<int>(selectedDaysMask),
      'intervalDays': serializer.toJson<int?>(intervalDays),
      'intervalAnchorDate': serializer.toJson<String?>(intervalAnchorDate),
      'weeklyTargetCount': serializer.toJson<int?>(weeklyTargetCount),
      'preferredTimeMinutes': serializer.toJson<int?>(preferredTimeMinutes),
      'expectedDurationMinutes': serializer.toJson<int?>(
        expectedDurationMinutes,
      ),
      'dailyQuantity': serializer.toJson<double?>(dailyQuantity),
      'remindersEnabled': serializer.toJson<int>(remindersEnabled),
      'reminderDaysMask': serializer.toJson<int?>(reminderDaysMask),
      'reminderOffsetMinutes': serializer.toJson<int>(reminderOffsetMinutes),
      'effectiveFrom': serializer.toJson<String>(effectiveFrom),
      'effectiveTo': serializer.toJson<String?>(effectiveTo),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  ResolutionScheduleRow copyWith({
    String? id,
    String? resolutionId,
    String? recurrenceType,
    int? selectedDaysMask,
    Value<int?> intervalDays = const Value.absent(),
    Value<String?> intervalAnchorDate = const Value.absent(),
    Value<int?> weeklyTargetCount = const Value.absent(),
    Value<int?> preferredTimeMinutes = const Value.absent(),
    Value<int?> expectedDurationMinutes = const Value.absent(),
    Value<double?> dailyQuantity = const Value.absent(),
    int? remindersEnabled,
    Value<int?> reminderDaysMask = const Value.absent(),
    int? reminderOffsetMinutes,
    String? effectiveFrom,
    Value<String?> effectiveTo = const Value.absent(),
    int? createdAt,
  }) => ResolutionScheduleRow(
    id: id ?? this.id,
    resolutionId: resolutionId ?? this.resolutionId,
    recurrenceType: recurrenceType ?? this.recurrenceType,
    selectedDaysMask: selectedDaysMask ?? this.selectedDaysMask,
    intervalDays: intervalDays.present ? intervalDays.value : this.intervalDays,
    intervalAnchorDate: intervalAnchorDate.present
        ? intervalAnchorDate.value
        : this.intervalAnchorDate,
    weeklyTargetCount: weeklyTargetCount.present
        ? weeklyTargetCount.value
        : this.weeklyTargetCount,
    preferredTimeMinutes: preferredTimeMinutes.present
        ? preferredTimeMinutes.value
        : this.preferredTimeMinutes,
    expectedDurationMinutes: expectedDurationMinutes.present
        ? expectedDurationMinutes.value
        : this.expectedDurationMinutes,
    dailyQuantity: dailyQuantity.present
        ? dailyQuantity.value
        : this.dailyQuantity,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    reminderDaysMask: reminderDaysMask.present
        ? reminderDaysMask.value
        : this.reminderDaysMask,
    reminderOffsetMinutes: reminderOffsetMinutes ?? this.reminderOffsetMinutes,
    effectiveFrom: effectiveFrom ?? this.effectiveFrom,
    effectiveTo: effectiveTo.present ? effectiveTo.value : this.effectiveTo,
    createdAt: createdAt ?? this.createdAt,
  );
  ResolutionScheduleRow copyWithCompanion(ResolutionSchedulesCompanion data) {
    return ResolutionScheduleRow(
      id: data.id.present ? data.id.value : this.id,
      resolutionId: data.resolutionId.present
          ? data.resolutionId.value
          : this.resolutionId,
      recurrenceType: data.recurrenceType.present
          ? data.recurrenceType.value
          : this.recurrenceType,
      selectedDaysMask: data.selectedDaysMask.present
          ? data.selectedDaysMask.value
          : this.selectedDaysMask,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      intervalAnchorDate: data.intervalAnchorDate.present
          ? data.intervalAnchorDate.value
          : this.intervalAnchorDate,
      weeklyTargetCount: data.weeklyTargetCount.present
          ? data.weeklyTargetCount.value
          : this.weeklyTargetCount,
      preferredTimeMinutes: data.preferredTimeMinutes.present
          ? data.preferredTimeMinutes.value
          : this.preferredTimeMinutes,
      expectedDurationMinutes: data.expectedDurationMinutes.present
          ? data.expectedDurationMinutes.value
          : this.expectedDurationMinutes,
      dailyQuantity: data.dailyQuantity.present
          ? data.dailyQuantity.value
          : this.dailyQuantity,
      remindersEnabled: data.remindersEnabled.present
          ? data.remindersEnabled.value
          : this.remindersEnabled,
      reminderDaysMask: data.reminderDaysMask.present
          ? data.reminderDaysMask.value
          : this.reminderDaysMask,
      reminderOffsetMinutes: data.reminderOffsetMinutes.present
          ? data.reminderOffsetMinutes.value
          : this.reminderOffsetMinutes,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      effectiveTo: data.effectiveTo.present
          ? data.effectiveTo.value
          : this.effectiveTo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ResolutionScheduleRow(')
          ..write('id: $id, ')
          ..write('resolutionId: $resolutionId, ')
          ..write('recurrenceType: $recurrenceType, ')
          ..write('selectedDaysMask: $selectedDaysMask, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('intervalAnchorDate: $intervalAnchorDate, ')
          ..write('weeklyTargetCount: $weeklyTargetCount, ')
          ..write('preferredTimeMinutes: $preferredTimeMinutes, ')
          ..write('expectedDurationMinutes: $expectedDurationMinutes, ')
          ..write('dailyQuantity: $dailyQuantity, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('reminderDaysMask: $reminderDaysMask, ')
          ..write('reminderOffsetMinutes: $reminderOffsetMinutes, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('effectiveTo: $effectiveTo, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    resolutionId,
    recurrenceType,
    selectedDaysMask,
    intervalDays,
    intervalAnchorDate,
    weeklyTargetCount,
    preferredTimeMinutes,
    expectedDurationMinutes,
    dailyQuantity,
    remindersEnabled,
    reminderDaysMask,
    reminderOffsetMinutes,
    effectiveFrom,
    effectiveTo,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ResolutionScheduleRow &&
          other.id == this.id &&
          other.resolutionId == this.resolutionId &&
          other.recurrenceType == this.recurrenceType &&
          other.selectedDaysMask == this.selectedDaysMask &&
          other.intervalDays == this.intervalDays &&
          other.intervalAnchorDate == this.intervalAnchorDate &&
          other.weeklyTargetCount == this.weeklyTargetCount &&
          other.preferredTimeMinutes == this.preferredTimeMinutes &&
          other.expectedDurationMinutes == this.expectedDurationMinutes &&
          other.dailyQuantity == this.dailyQuantity &&
          other.remindersEnabled == this.remindersEnabled &&
          other.reminderDaysMask == this.reminderDaysMask &&
          other.reminderOffsetMinutes == this.reminderOffsetMinutes &&
          other.effectiveFrom == this.effectiveFrom &&
          other.effectiveTo == this.effectiveTo &&
          other.createdAt == this.createdAt);
}

class ResolutionSchedulesCompanion
    extends UpdateCompanion<ResolutionScheduleRow> {
  final Value<String> id;
  final Value<String> resolutionId;
  final Value<String> recurrenceType;
  final Value<int> selectedDaysMask;
  final Value<int?> intervalDays;
  final Value<String?> intervalAnchorDate;
  final Value<int?> weeklyTargetCount;
  final Value<int?> preferredTimeMinutes;
  final Value<int?> expectedDurationMinutes;
  final Value<double?> dailyQuantity;
  final Value<int> remindersEnabled;
  final Value<int?> reminderDaysMask;
  final Value<int> reminderOffsetMinutes;
  final Value<String> effectiveFrom;
  final Value<String?> effectiveTo;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ResolutionSchedulesCompanion({
    this.id = const Value.absent(),
    this.resolutionId = const Value.absent(),
    this.recurrenceType = const Value.absent(),
    this.selectedDaysMask = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.intervalAnchorDate = const Value.absent(),
    this.weeklyTargetCount = const Value.absent(),
    this.preferredTimeMinutes = const Value.absent(),
    this.expectedDurationMinutes = const Value.absent(),
    this.dailyQuantity = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.reminderDaysMask = const Value.absent(),
    this.reminderOffsetMinutes = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
    this.effectiveTo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ResolutionSchedulesCompanion.insert({
    required String id,
    required String resolutionId,
    required String recurrenceType,
    required int selectedDaysMask,
    this.intervalDays = const Value.absent(),
    this.intervalAnchorDate = const Value.absent(),
    this.weeklyTargetCount = const Value.absent(),
    this.preferredTimeMinutes = const Value.absent(),
    this.expectedDurationMinutes = const Value.absent(),
    this.dailyQuantity = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.reminderDaysMask = const Value.absent(),
    this.reminderOffsetMinutes = const Value.absent(),
    required String effectiveFrom,
    this.effectiveTo = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       resolutionId = Value(resolutionId),
       recurrenceType = Value(recurrenceType),
       selectedDaysMask = Value(selectedDaysMask),
       effectiveFrom = Value(effectiveFrom),
       createdAt = Value(createdAt);
  static Insertable<ResolutionScheduleRow> custom({
    Expression<String>? id,
    Expression<String>? resolutionId,
    Expression<String>? recurrenceType,
    Expression<int>? selectedDaysMask,
    Expression<int>? intervalDays,
    Expression<String>? intervalAnchorDate,
    Expression<int>? weeklyTargetCount,
    Expression<int>? preferredTimeMinutes,
    Expression<int>? expectedDurationMinutes,
    Expression<double>? dailyQuantity,
    Expression<int>? remindersEnabled,
    Expression<int>? reminderDaysMask,
    Expression<int>? reminderOffsetMinutes,
    Expression<String>? effectiveFrom,
    Expression<String>? effectiveTo,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (resolutionId != null) 'resolution_id': resolutionId,
      if (recurrenceType != null) 'recurrence_type': recurrenceType,
      if (selectedDaysMask != null) 'selected_days_mask': selectedDaysMask,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (intervalAnchorDate != null)
        'interval_anchor_date': intervalAnchorDate,
      if (weeklyTargetCount != null) 'weekly_target_count': weeklyTargetCount,
      if (preferredTimeMinutes != null)
        'preferred_time_minutes': preferredTimeMinutes,
      if (expectedDurationMinutes != null)
        'expected_duration_minutes': expectedDurationMinutes,
      if (dailyQuantity != null) 'daily_quantity': dailyQuantity,
      if (remindersEnabled != null) 'reminders_enabled': remindersEnabled,
      if (reminderDaysMask != null) 'reminder_days_mask': reminderDaysMask,
      if (reminderOffsetMinutes != null)
        'reminder_offset_minutes': reminderOffsetMinutes,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (effectiveTo != null) 'effective_to': effectiveTo,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ResolutionSchedulesCompanion copyWith({
    Value<String>? id,
    Value<String>? resolutionId,
    Value<String>? recurrenceType,
    Value<int>? selectedDaysMask,
    Value<int?>? intervalDays,
    Value<String?>? intervalAnchorDate,
    Value<int?>? weeklyTargetCount,
    Value<int?>? preferredTimeMinutes,
    Value<int?>? expectedDurationMinutes,
    Value<double?>? dailyQuantity,
    Value<int>? remindersEnabled,
    Value<int?>? reminderDaysMask,
    Value<int>? reminderOffsetMinutes,
    Value<String>? effectiveFrom,
    Value<String?>? effectiveTo,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return ResolutionSchedulesCompanion(
      id: id ?? this.id,
      resolutionId: resolutionId ?? this.resolutionId,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      selectedDaysMask: selectedDaysMask ?? this.selectedDaysMask,
      intervalDays: intervalDays ?? this.intervalDays,
      intervalAnchorDate: intervalAnchorDate ?? this.intervalAnchorDate,
      weeklyTargetCount: weeklyTargetCount ?? this.weeklyTargetCount,
      preferredTimeMinutes: preferredTimeMinutes ?? this.preferredTimeMinutes,
      expectedDurationMinutes:
          expectedDurationMinutes ?? this.expectedDurationMinutes,
      dailyQuantity: dailyQuantity ?? this.dailyQuantity,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderDaysMask: reminderDaysMask ?? this.reminderDaysMask,
      reminderOffsetMinutes:
          reminderOffsetMinutes ?? this.reminderOffsetMinutes,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      effectiveTo: effectiveTo ?? this.effectiveTo,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (resolutionId.present) {
      map['resolution_id'] = Variable<String>(resolutionId.value);
    }
    if (recurrenceType.present) {
      map['recurrence_type'] = Variable<String>(recurrenceType.value);
    }
    if (selectedDaysMask.present) {
      map['selected_days_mask'] = Variable<int>(selectedDaysMask.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (intervalAnchorDate.present) {
      map['interval_anchor_date'] = Variable<String>(intervalAnchorDate.value);
    }
    if (weeklyTargetCount.present) {
      map['weekly_target_count'] = Variable<int>(weeklyTargetCount.value);
    }
    if (preferredTimeMinutes.present) {
      map['preferred_time_minutes'] = Variable<int>(preferredTimeMinutes.value);
    }
    if (expectedDurationMinutes.present) {
      map['expected_duration_minutes'] = Variable<int>(
        expectedDurationMinutes.value,
      );
    }
    if (dailyQuantity.present) {
      map['daily_quantity'] = Variable<double>(dailyQuantity.value);
    }
    if (remindersEnabled.present) {
      map['reminders_enabled'] = Variable<int>(remindersEnabled.value);
    }
    if (reminderDaysMask.present) {
      map['reminder_days_mask'] = Variable<int>(reminderDaysMask.value);
    }
    if (reminderOffsetMinutes.present) {
      map['reminder_offset_minutes'] = Variable<int>(
        reminderOffsetMinutes.value,
      );
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<String>(effectiveFrom.value);
    }
    if (effectiveTo.present) {
      map['effective_to'] = Variable<String>(effectiveTo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResolutionSchedulesCompanion(')
          ..write('id: $id, ')
          ..write('resolutionId: $resolutionId, ')
          ..write('recurrenceType: $recurrenceType, ')
          ..write('selectedDaysMask: $selectedDaysMask, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('intervalAnchorDate: $intervalAnchorDate, ')
          ..write('weeklyTargetCount: $weeklyTargetCount, ')
          ..write('preferredTimeMinutes: $preferredTimeMinutes, ')
          ..write('expectedDurationMinutes: $expectedDurationMinutes, ')
          ..write('dailyQuantity: $dailyQuantity, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('reminderDaysMask: $reminderDaysMask, ')
          ..write('reminderOffsetMinutes: $reminderOffsetMinutes, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('effectiveTo: $effectiveTo, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ResolutionMilestonesTable extends ResolutionMilestones
    with TableInfo<$ResolutionMilestonesTable, ResolutionMilestoneRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResolutionMilestonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolutionIdMeta = const VerificationMeta(
    'resolutionId',
  );
  @override
  late final GeneratedColumn<String> resolutionId = GeneratedColumn<String>(
    'resolution_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES resolutions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<int> isCompleted = GeneratedColumn<int>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    resolutionId,
    title,
    description,
    sequence,
    isCompleted,
    completedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'resolution_milestones';
  @override
  VerificationContext validateIntegrity(
    Insertable<ResolutionMilestoneRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('resolution_id')) {
      context.handle(
        _resolutionIdMeta,
        resolutionId.isAcceptableOrUnknown(
          data['resolution_id']!,
          _resolutionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resolutionIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ResolutionMilestoneRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ResolutionMilestoneRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      resolutionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolution_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_completed'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ResolutionMilestonesTable createAlias(String alias) {
    return $ResolutionMilestonesTable(attachedDatabase, alias);
  }
}

class ResolutionMilestoneRow extends DataClass
    implements Insertable<ResolutionMilestoneRow> {
  final String id;
  final String resolutionId;
  final String title;
  final String? description;
  final int sequence;
  final int isCompleted;
  final int? completedAt;
  final int createdAt;
  const ResolutionMilestoneRow({
    required this.id,
    required this.resolutionId,
    required this.title,
    this.description,
    required this.sequence,
    required this.isCompleted,
    this.completedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['resolution_id'] = Variable<String>(resolutionId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['sequence'] = Variable<int>(sequence);
    map['is_completed'] = Variable<int>(isCompleted);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(completedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ResolutionMilestonesCompanion toCompanion(bool nullToAbsent) {
    return ResolutionMilestonesCompanion(
      id: Value(id),
      resolutionId: Value(resolutionId),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      sequence: Value(sequence),
      isCompleted: Value(isCompleted),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      createdAt: Value(createdAt),
    );
  }

  factory ResolutionMilestoneRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ResolutionMilestoneRow(
      id: serializer.fromJson<String>(json['id']),
      resolutionId: serializer.fromJson<String>(json['resolutionId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      sequence: serializer.fromJson<int>(json['sequence']),
      isCompleted: serializer.fromJson<int>(json['isCompleted']),
      completedAt: serializer.fromJson<int?>(json['completedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'resolutionId': serializer.toJson<String>(resolutionId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'sequence': serializer.toJson<int>(sequence),
      'isCompleted': serializer.toJson<int>(isCompleted),
      'completedAt': serializer.toJson<int?>(completedAt),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  ResolutionMilestoneRow copyWith({
    String? id,
    String? resolutionId,
    String? title,
    Value<String?> description = const Value.absent(),
    int? sequence,
    int? isCompleted,
    Value<int?> completedAt = const Value.absent(),
    int? createdAt,
  }) => ResolutionMilestoneRow(
    id: id ?? this.id,
    resolutionId: resolutionId ?? this.resolutionId,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    sequence: sequence ?? this.sequence,
    isCompleted: isCompleted ?? this.isCompleted,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  ResolutionMilestoneRow copyWithCompanion(ResolutionMilestonesCompanion data) {
    return ResolutionMilestoneRow(
      id: data.id.present ? data.id.value : this.id,
      resolutionId: data.resolutionId.present
          ? data.resolutionId.value
          : this.resolutionId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ResolutionMilestoneRow(')
          ..write('id: $id, ')
          ..write('resolutionId: $resolutionId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('sequence: $sequence, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('completedAt: $completedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    resolutionId,
    title,
    description,
    sequence,
    isCompleted,
    completedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ResolutionMilestoneRow &&
          other.id == this.id &&
          other.resolutionId == this.resolutionId &&
          other.title == this.title &&
          other.description == this.description &&
          other.sequence == this.sequence &&
          other.isCompleted == this.isCompleted &&
          other.completedAt == this.completedAt &&
          other.createdAt == this.createdAt);
}

class ResolutionMilestonesCompanion
    extends UpdateCompanion<ResolutionMilestoneRow> {
  final Value<String> id;
  final Value<String> resolutionId;
  final Value<String> title;
  final Value<String?> description;
  final Value<int> sequence;
  final Value<int> isCompleted;
  final Value<int?> completedAt;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ResolutionMilestonesCompanion({
    this.id = const Value.absent(),
    this.resolutionId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.sequence = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ResolutionMilestonesCompanion.insert({
    required String id,
    required String resolutionId,
    required String title,
    this.description = const Value.absent(),
    required int sequence,
    this.isCompleted = const Value.absent(),
    this.completedAt = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       resolutionId = Value(resolutionId),
       title = Value(title),
       sequence = Value(sequence),
       createdAt = Value(createdAt);
  static Insertable<ResolutionMilestoneRow> custom({
    Expression<String>? id,
    Expression<String>? resolutionId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<int>? sequence,
    Expression<int>? isCompleted,
    Expression<int>? completedAt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (resolutionId != null) 'resolution_id': resolutionId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (sequence != null) 'sequence': sequence,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (completedAt != null) 'completed_at': completedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ResolutionMilestonesCompanion copyWith({
    Value<String>? id,
    Value<String>? resolutionId,
    Value<String>? title,
    Value<String?>? description,
    Value<int>? sequence,
    Value<int>? isCompleted,
    Value<int?>? completedAt,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return ResolutionMilestonesCompanion(
      id: id ?? this.id,
      resolutionId: resolutionId ?? this.resolutionId,
      title: title ?? this.title,
      description: description ?? this.description,
      sequence: sequence ?? this.sequence,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (resolutionId.present) {
      map['resolution_id'] = Variable<String>(resolutionId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<int>(isCompleted.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResolutionMilestonesCompanion(')
          ..write('id: $id, ')
          ..write('resolutionId: $resolutionId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('sequence: $sequence, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('completedAt: $completedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ResolutionPauseHistoryTable extends ResolutionPauseHistory
    with TableInfo<$ResolutionPauseHistoryTable, ResolutionPauseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResolutionPauseHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolutionIdMeta = const VerificationMeta(
    'resolutionId',
  );
  @override
  late final GeneratedColumn<String> resolutionId = GeneratedColumn<String>(
    'resolution_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES resolutions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<int> pausedAt = GeneratedColumn<int>(
    'paused_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pausedLocalDateMeta = const VerificationMeta(
    'pausedLocalDate',
  );
  @override
  late final GeneratedColumn<String> pausedLocalDate = GeneratedColumn<String>(
    'paused_local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resumedAtMeta = const VerificationMeta(
    'resumedAt',
  );
  @override
  late final GeneratedColumn<int> resumedAt = GeneratedColumn<int>(
    'resumed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resumedLocalDateMeta = const VerificationMeta(
    'resumedLocalDate',
  );
  @override
  late final GeneratedColumn<String> resumedLocalDate = GeneratedColumn<String>(
    'resumed_local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausePolicyMeta = const VerificationMeta(
    'pausePolicy',
  );
  @override
  late final GeneratedColumn<String> pausePolicy = GeneratedColumn<String>(
    'pause_policy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resumeNudgeAtMeta = const VerificationMeta(
    'resumeNudgeAt',
  );
  @override
  late final GeneratedColumn<int> resumeNudgeAt = GeneratedColumn<int>(
    'resume_nudge_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extendedDaysAppliedMeta =
      const VerificationMeta('extendedDaysApplied');
  @override
  late final GeneratedColumn<int> extendedDaysApplied = GeneratedColumn<int>(
    'extended_days_applied',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    resolutionId,
    pausedAt,
    pausedLocalDate,
    resumedAt,
    resumedLocalDate,
    reason,
    pausePolicy,
    resumeNudgeAt,
    extendedDaysApplied,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'resolution_pause_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<ResolutionPauseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('resolution_id')) {
      context.handle(
        _resolutionIdMeta,
        resolutionId.isAcceptableOrUnknown(
          data['resolution_id']!,
          _resolutionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resolutionIdMeta);
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_pausedAtMeta);
    }
    if (data.containsKey('paused_local_date')) {
      context.handle(
        _pausedLocalDateMeta,
        pausedLocalDate.isAcceptableOrUnknown(
          data['paused_local_date']!,
          _pausedLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pausedLocalDateMeta);
    }
    if (data.containsKey('resumed_at')) {
      context.handle(
        _resumedAtMeta,
        resumedAt.isAcceptableOrUnknown(data['resumed_at']!, _resumedAtMeta),
      );
    }
    if (data.containsKey('resumed_local_date')) {
      context.handle(
        _resumedLocalDateMeta,
        resumedLocalDate.isAcceptableOrUnknown(
          data['resumed_local_date']!,
          _resumedLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('pause_policy')) {
      context.handle(
        _pausePolicyMeta,
        pausePolicy.isAcceptableOrUnknown(
          data['pause_policy']!,
          _pausePolicyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pausePolicyMeta);
    }
    if (data.containsKey('resume_nudge_at')) {
      context.handle(
        _resumeNudgeAtMeta,
        resumeNudgeAt.isAcceptableOrUnknown(
          data['resume_nudge_at']!,
          _resumeNudgeAtMeta,
        ),
      );
    }
    if (data.containsKey('extended_days_applied')) {
      context.handle(
        _extendedDaysAppliedMeta,
        extendedDaysApplied.isAcceptableOrUnknown(
          data['extended_days_applied']!,
          _extendedDaysAppliedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ResolutionPauseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ResolutionPauseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      resolutionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolution_id'],
      )!,
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused_at'],
      )!,
      pausedLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paused_local_date'],
      )!,
      resumedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resumed_at'],
      ),
      resumedLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resumed_local_date'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      pausePolicy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pause_policy'],
      )!,
      resumeNudgeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resume_nudge_at'],
      ),
      extendedDaysApplied: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}extended_days_applied'],
      )!,
    );
  }

  @override
  $ResolutionPauseHistoryTable createAlias(String alias) {
    return $ResolutionPauseHistoryTable(attachedDatabase, alias);
  }
}

class ResolutionPauseRow extends DataClass
    implements Insertable<ResolutionPauseRow> {
  final String id;
  final String resolutionId;
  final int pausedAt;
  final String pausedLocalDate;
  final int? resumedAt;
  final String? resumedLocalDate;
  final String? reason;
  final String pausePolicy;
  final int? resumeNudgeAt;
  final int extendedDaysApplied;
  const ResolutionPauseRow({
    required this.id,
    required this.resolutionId,
    required this.pausedAt,
    required this.pausedLocalDate,
    this.resumedAt,
    this.resumedLocalDate,
    this.reason,
    required this.pausePolicy,
    this.resumeNudgeAt,
    required this.extendedDaysApplied,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['resolution_id'] = Variable<String>(resolutionId);
    map['paused_at'] = Variable<int>(pausedAt);
    map['paused_local_date'] = Variable<String>(pausedLocalDate);
    if (!nullToAbsent || resumedAt != null) {
      map['resumed_at'] = Variable<int>(resumedAt);
    }
    if (!nullToAbsent || resumedLocalDate != null) {
      map['resumed_local_date'] = Variable<String>(resumedLocalDate);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['pause_policy'] = Variable<String>(pausePolicy);
    if (!nullToAbsent || resumeNudgeAt != null) {
      map['resume_nudge_at'] = Variable<int>(resumeNudgeAt);
    }
    map['extended_days_applied'] = Variable<int>(extendedDaysApplied);
    return map;
  }

  ResolutionPauseHistoryCompanion toCompanion(bool nullToAbsent) {
    return ResolutionPauseHistoryCompanion(
      id: Value(id),
      resolutionId: Value(resolutionId),
      pausedAt: Value(pausedAt),
      pausedLocalDate: Value(pausedLocalDate),
      resumedAt: resumedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resumedAt),
      resumedLocalDate: resumedLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(resumedLocalDate),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      pausePolicy: Value(pausePolicy),
      resumeNudgeAt: resumeNudgeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resumeNudgeAt),
      extendedDaysApplied: Value(extendedDaysApplied),
    );
  }

  factory ResolutionPauseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ResolutionPauseRow(
      id: serializer.fromJson<String>(json['id']),
      resolutionId: serializer.fromJson<String>(json['resolutionId']),
      pausedAt: serializer.fromJson<int>(json['pausedAt']),
      pausedLocalDate: serializer.fromJson<String>(json['pausedLocalDate']),
      resumedAt: serializer.fromJson<int?>(json['resumedAt']),
      resumedLocalDate: serializer.fromJson<String?>(json['resumedLocalDate']),
      reason: serializer.fromJson<String?>(json['reason']),
      pausePolicy: serializer.fromJson<String>(json['pausePolicy']),
      resumeNudgeAt: serializer.fromJson<int?>(json['resumeNudgeAt']),
      extendedDaysApplied: serializer.fromJson<int>(
        json['extendedDaysApplied'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'resolutionId': serializer.toJson<String>(resolutionId),
      'pausedAt': serializer.toJson<int>(pausedAt),
      'pausedLocalDate': serializer.toJson<String>(pausedLocalDate),
      'resumedAt': serializer.toJson<int?>(resumedAt),
      'resumedLocalDate': serializer.toJson<String?>(resumedLocalDate),
      'reason': serializer.toJson<String?>(reason),
      'pausePolicy': serializer.toJson<String>(pausePolicy),
      'resumeNudgeAt': serializer.toJson<int?>(resumeNudgeAt),
      'extendedDaysApplied': serializer.toJson<int>(extendedDaysApplied),
    };
  }

  ResolutionPauseRow copyWith({
    String? id,
    String? resolutionId,
    int? pausedAt,
    String? pausedLocalDate,
    Value<int?> resumedAt = const Value.absent(),
    Value<String?> resumedLocalDate = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    String? pausePolicy,
    Value<int?> resumeNudgeAt = const Value.absent(),
    int? extendedDaysApplied,
  }) => ResolutionPauseRow(
    id: id ?? this.id,
    resolutionId: resolutionId ?? this.resolutionId,
    pausedAt: pausedAt ?? this.pausedAt,
    pausedLocalDate: pausedLocalDate ?? this.pausedLocalDate,
    resumedAt: resumedAt.present ? resumedAt.value : this.resumedAt,
    resumedLocalDate: resumedLocalDate.present
        ? resumedLocalDate.value
        : this.resumedLocalDate,
    reason: reason.present ? reason.value : this.reason,
    pausePolicy: pausePolicy ?? this.pausePolicy,
    resumeNudgeAt: resumeNudgeAt.present
        ? resumeNudgeAt.value
        : this.resumeNudgeAt,
    extendedDaysApplied: extendedDaysApplied ?? this.extendedDaysApplied,
  );
  ResolutionPauseRow copyWithCompanion(ResolutionPauseHistoryCompanion data) {
    return ResolutionPauseRow(
      id: data.id.present ? data.id.value : this.id,
      resolutionId: data.resolutionId.present
          ? data.resolutionId.value
          : this.resolutionId,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
      pausedLocalDate: data.pausedLocalDate.present
          ? data.pausedLocalDate.value
          : this.pausedLocalDate,
      resumedAt: data.resumedAt.present ? data.resumedAt.value : this.resumedAt,
      resumedLocalDate: data.resumedLocalDate.present
          ? data.resumedLocalDate.value
          : this.resumedLocalDate,
      reason: data.reason.present ? data.reason.value : this.reason,
      pausePolicy: data.pausePolicy.present
          ? data.pausePolicy.value
          : this.pausePolicy,
      resumeNudgeAt: data.resumeNudgeAt.present
          ? data.resumeNudgeAt.value
          : this.resumeNudgeAt,
      extendedDaysApplied: data.extendedDaysApplied.present
          ? data.extendedDaysApplied.value
          : this.extendedDaysApplied,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ResolutionPauseRow(')
          ..write('id: $id, ')
          ..write('resolutionId: $resolutionId, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pausedLocalDate: $pausedLocalDate, ')
          ..write('resumedAt: $resumedAt, ')
          ..write('resumedLocalDate: $resumedLocalDate, ')
          ..write('reason: $reason, ')
          ..write('pausePolicy: $pausePolicy, ')
          ..write('resumeNudgeAt: $resumeNudgeAt, ')
          ..write('extendedDaysApplied: $extendedDaysApplied')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    resolutionId,
    pausedAt,
    pausedLocalDate,
    resumedAt,
    resumedLocalDate,
    reason,
    pausePolicy,
    resumeNudgeAt,
    extendedDaysApplied,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ResolutionPauseRow &&
          other.id == this.id &&
          other.resolutionId == this.resolutionId &&
          other.pausedAt == this.pausedAt &&
          other.pausedLocalDate == this.pausedLocalDate &&
          other.resumedAt == this.resumedAt &&
          other.resumedLocalDate == this.resumedLocalDate &&
          other.reason == this.reason &&
          other.pausePolicy == this.pausePolicy &&
          other.resumeNudgeAt == this.resumeNudgeAt &&
          other.extendedDaysApplied == this.extendedDaysApplied);
}

class ResolutionPauseHistoryCompanion
    extends UpdateCompanion<ResolutionPauseRow> {
  final Value<String> id;
  final Value<String> resolutionId;
  final Value<int> pausedAt;
  final Value<String> pausedLocalDate;
  final Value<int?> resumedAt;
  final Value<String?> resumedLocalDate;
  final Value<String?> reason;
  final Value<String> pausePolicy;
  final Value<int?> resumeNudgeAt;
  final Value<int> extendedDaysApplied;
  final Value<int> rowid;
  const ResolutionPauseHistoryCompanion({
    this.id = const Value.absent(),
    this.resolutionId = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.pausedLocalDate = const Value.absent(),
    this.resumedAt = const Value.absent(),
    this.resumedLocalDate = const Value.absent(),
    this.reason = const Value.absent(),
    this.pausePolicy = const Value.absent(),
    this.resumeNudgeAt = const Value.absent(),
    this.extendedDaysApplied = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ResolutionPauseHistoryCompanion.insert({
    required String id,
    required String resolutionId,
    required int pausedAt,
    required String pausedLocalDate,
    this.resumedAt = const Value.absent(),
    this.resumedLocalDate = const Value.absent(),
    this.reason = const Value.absent(),
    required String pausePolicy,
    this.resumeNudgeAt = const Value.absent(),
    this.extendedDaysApplied = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       resolutionId = Value(resolutionId),
       pausedAt = Value(pausedAt),
       pausedLocalDate = Value(pausedLocalDate),
       pausePolicy = Value(pausePolicy);
  static Insertable<ResolutionPauseRow> custom({
    Expression<String>? id,
    Expression<String>? resolutionId,
    Expression<int>? pausedAt,
    Expression<String>? pausedLocalDate,
    Expression<int>? resumedAt,
    Expression<String>? resumedLocalDate,
    Expression<String>? reason,
    Expression<String>? pausePolicy,
    Expression<int>? resumeNudgeAt,
    Expression<int>? extendedDaysApplied,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (resolutionId != null) 'resolution_id': resolutionId,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (pausedLocalDate != null) 'paused_local_date': pausedLocalDate,
      if (resumedAt != null) 'resumed_at': resumedAt,
      if (resumedLocalDate != null) 'resumed_local_date': resumedLocalDate,
      if (reason != null) 'reason': reason,
      if (pausePolicy != null) 'pause_policy': pausePolicy,
      if (resumeNudgeAt != null) 'resume_nudge_at': resumeNudgeAt,
      if (extendedDaysApplied != null)
        'extended_days_applied': extendedDaysApplied,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ResolutionPauseHistoryCompanion copyWith({
    Value<String>? id,
    Value<String>? resolutionId,
    Value<int>? pausedAt,
    Value<String>? pausedLocalDate,
    Value<int?>? resumedAt,
    Value<String?>? resumedLocalDate,
    Value<String?>? reason,
    Value<String>? pausePolicy,
    Value<int?>? resumeNudgeAt,
    Value<int>? extendedDaysApplied,
    Value<int>? rowid,
  }) {
    return ResolutionPauseHistoryCompanion(
      id: id ?? this.id,
      resolutionId: resolutionId ?? this.resolutionId,
      pausedAt: pausedAt ?? this.pausedAt,
      pausedLocalDate: pausedLocalDate ?? this.pausedLocalDate,
      resumedAt: resumedAt ?? this.resumedAt,
      resumedLocalDate: resumedLocalDate ?? this.resumedLocalDate,
      reason: reason ?? this.reason,
      pausePolicy: pausePolicy ?? this.pausePolicy,
      resumeNudgeAt: resumeNudgeAt ?? this.resumeNudgeAt,
      extendedDaysApplied: extendedDaysApplied ?? this.extendedDaysApplied,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (resolutionId.present) {
      map['resolution_id'] = Variable<String>(resolutionId.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<int>(pausedAt.value);
    }
    if (pausedLocalDate.present) {
      map['paused_local_date'] = Variable<String>(pausedLocalDate.value);
    }
    if (resumedAt.present) {
      map['resumed_at'] = Variable<int>(resumedAt.value);
    }
    if (resumedLocalDate.present) {
      map['resumed_local_date'] = Variable<String>(resumedLocalDate.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (pausePolicy.present) {
      map['pause_policy'] = Variable<String>(pausePolicy.value);
    }
    if (resumeNudgeAt.present) {
      map['resume_nudge_at'] = Variable<int>(resumeNudgeAt.value);
    }
    if (extendedDaysApplied.present) {
      map['extended_days_applied'] = Variable<int>(extendedDaysApplied.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResolutionPauseHistoryCompanion(')
          ..write('id: $id, ')
          ..write('resolutionId: $resolutionId, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pausedLocalDate: $pausedLocalDate, ')
          ..write('resumedAt: $resumedAt, ')
          ..write('resumedLocalDate: $resumedLocalDate, ')
          ..write('reason: $reason, ')
          ..write('pausePolicy: $pausePolicy, ')
          ..write('resumeNudgeAt: $resumeNudgeAt, ')
          ..write('extendedDaysApplied: $extendedDaysApplied, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ResolutionAuditEventsTable extends ResolutionAuditEvents
    with TableInfo<$ResolutionAuditEventsTable, ResolutionAuditEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResolutionAuditEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolutionIdMeta = const VerificationMeta(
    'resolutionId',
  );
  @override
  late final GeneratedColumn<String> resolutionId = GeneratedColumn<String>(
    'resolution_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES resolutions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromStatusMeta = const VerificationMeta(
    'fromStatus',
  );
  @override
  late final GeneratedColumn<String> fromStatus = GeneratedColumn<String>(
    'from_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toStatusMeta = const VerificationMeta(
    'toStatus',
  );
  @override
  late final GeneratedColumn<String> toStatus = GeneratedColumn<String>(
    'to_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metadataJsonMeta = const VerificationMeta(
    'metadataJson',
  );
  @override
  late final GeneratedColumn<String> metadataJson = GeneratedColumn<String>(
    'metadata_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    resolutionId,
    eventType,
    fromStatus,
    toStatus,
    metadataJson,
    occurredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'resolution_audit_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<ResolutionAuditEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('resolution_id')) {
      context.handle(
        _resolutionIdMeta,
        resolutionId.isAcceptableOrUnknown(
          data['resolution_id']!,
          _resolutionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resolutionIdMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('from_status')) {
      context.handle(
        _fromStatusMeta,
        fromStatus.isAcceptableOrUnknown(data['from_status']!, _fromStatusMeta),
      );
    }
    if (data.containsKey('to_status')) {
      context.handle(
        _toStatusMeta,
        toStatus.isAcceptableOrUnknown(data['to_status']!, _toStatusMeta),
      );
    } else if (isInserting) {
      context.missing(_toStatusMeta);
    }
    if (data.containsKey('metadata_json')) {
      context.handle(
        _metadataJsonMeta,
        metadataJson.isAcceptableOrUnknown(
          data['metadata_json']!,
          _metadataJsonMeta,
        ),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ResolutionAuditEventRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ResolutionAuditEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      resolutionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolution_id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      fromStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_status'],
      ),
      toStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_status'],
      )!,
      metadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata_json'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
    );
  }

  @override
  $ResolutionAuditEventsTable createAlias(String alias) {
    return $ResolutionAuditEventsTable(attachedDatabase, alias);
  }
}

class ResolutionAuditEventRow extends DataClass
    implements Insertable<ResolutionAuditEventRow> {
  final String id;
  final String resolutionId;
  final String eventType;
  final String? fromStatus;
  final String toStatus;
  final String? metadataJson;
  final int occurredAt;
  const ResolutionAuditEventRow({
    required this.id,
    required this.resolutionId,
    required this.eventType,
    this.fromStatus,
    required this.toStatus,
    this.metadataJson,
    required this.occurredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['resolution_id'] = Variable<String>(resolutionId);
    map['event_type'] = Variable<String>(eventType);
    if (!nullToAbsent || fromStatus != null) {
      map['from_status'] = Variable<String>(fromStatus);
    }
    map['to_status'] = Variable<String>(toStatus);
    if (!nullToAbsent || metadataJson != null) {
      map['metadata_json'] = Variable<String>(metadataJson);
    }
    map['occurred_at'] = Variable<int>(occurredAt);
    return map;
  }

  ResolutionAuditEventsCompanion toCompanion(bool nullToAbsent) {
    return ResolutionAuditEventsCompanion(
      id: Value(id),
      resolutionId: Value(resolutionId),
      eventType: Value(eventType),
      fromStatus: fromStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(fromStatus),
      toStatus: Value(toStatus),
      metadataJson: metadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(metadataJson),
      occurredAt: Value(occurredAt),
    );
  }

  factory ResolutionAuditEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ResolutionAuditEventRow(
      id: serializer.fromJson<String>(json['id']),
      resolutionId: serializer.fromJson<String>(json['resolutionId']),
      eventType: serializer.fromJson<String>(json['eventType']),
      fromStatus: serializer.fromJson<String?>(json['fromStatus']),
      toStatus: serializer.fromJson<String>(json['toStatus']),
      metadataJson: serializer.fromJson<String?>(json['metadataJson']),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'resolutionId': serializer.toJson<String>(resolutionId),
      'eventType': serializer.toJson<String>(eventType),
      'fromStatus': serializer.toJson<String?>(fromStatus),
      'toStatus': serializer.toJson<String>(toStatus),
      'metadataJson': serializer.toJson<String?>(metadataJson),
      'occurredAt': serializer.toJson<int>(occurredAt),
    };
  }

  ResolutionAuditEventRow copyWith({
    String? id,
    String? resolutionId,
    String? eventType,
    Value<String?> fromStatus = const Value.absent(),
    String? toStatus,
    Value<String?> metadataJson = const Value.absent(),
    int? occurredAt,
  }) => ResolutionAuditEventRow(
    id: id ?? this.id,
    resolutionId: resolutionId ?? this.resolutionId,
    eventType: eventType ?? this.eventType,
    fromStatus: fromStatus.present ? fromStatus.value : this.fromStatus,
    toStatus: toStatus ?? this.toStatus,
    metadataJson: metadataJson.present ? metadataJson.value : this.metadataJson,
    occurredAt: occurredAt ?? this.occurredAt,
  );
  ResolutionAuditEventRow copyWithCompanion(
    ResolutionAuditEventsCompanion data,
  ) {
    return ResolutionAuditEventRow(
      id: data.id.present ? data.id.value : this.id,
      resolutionId: data.resolutionId.present
          ? data.resolutionId.value
          : this.resolutionId,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      fromStatus: data.fromStatus.present
          ? data.fromStatus.value
          : this.fromStatus,
      toStatus: data.toStatus.present ? data.toStatus.value : this.toStatus,
      metadataJson: data.metadataJson.present
          ? data.metadataJson.value
          : this.metadataJson,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ResolutionAuditEventRow(')
          ..write('id: $id, ')
          ..write('resolutionId: $resolutionId, ')
          ..write('eventType: $eventType, ')
          ..write('fromStatus: $fromStatus, ')
          ..write('toStatus: $toStatus, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('occurredAt: $occurredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    resolutionId,
    eventType,
    fromStatus,
    toStatus,
    metadataJson,
    occurredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ResolutionAuditEventRow &&
          other.id == this.id &&
          other.resolutionId == this.resolutionId &&
          other.eventType == this.eventType &&
          other.fromStatus == this.fromStatus &&
          other.toStatus == this.toStatus &&
          other.metadataJson == this.metadataJson &&
          other.occurredAt == this.occurredAt);
}

class ResolutionAuditEventsCompanion
    extends UpdateCompanion<ResolutionAuditEventRow> {
  final Value<String> id;
  final Value<String> resolutionId;
  final Value<String> eventType;
  final Value<String?> fromStatus;
  final Value<String> toStatus;
  final Value<String?> metadataJson;
  final Value<int> occurredAt;
  final Value<int> rowid;
  const ResolutionAuditEventsCompanion({
    this.id = const Value.absent(),
    this.resolutionId = const Value.absent(),
    this.eventType = const Value.absent(),
    this.fromStatus = const Value.absent(),
    this.toStatus = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ResolutionAuditEventsCompanion.insert({
    required String id,
    required String resolutionId,
    required String eventType,
    this.fromStatus = const Value.absent(),
    required String toStatus,
    this.metadataJson = const Value.absent(),
    required int occurredAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       resolutionId = Value(resolutionId),
       eventType = Value(eventType),
       toStatus = Value(toStatus),
       occurredAt = Value(occurredAt);
  static Insertable<ResolutionAuditEventRow> custom({
    Expression<String>? id,
    Expression<String>? resolutionId,
    Expression<String>? eventType,
    Expression<String>? fromStatus,
    Expression<String>? toStatus,
    Expression<String>? metadataJson,
    Expression<int>? occurredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (resolutionId != null) 'resolution_id': resolutionId,
      if (eventType != null) 'event_type': eventType,
      if (fromStatus != null) 'from_status': fromStatus,
      if (toStatus != null) 'to_status': toStatus,
      if (metadataJson != null) 'metadata_json': metadataJson,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ResolutionAuditEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? resolutionId,
    Value<String>? eventType,
    Value<String?>? fromStatus,
    Value<String>? toStatus,
    Value<String?>? metadataJson,
    Value<int>? occurredAt,
    Value<int>? rowid,
  }) {
    return ResolutionAuditEventsCompanion(
      id: id ?? this.id,
      resolutionId: resolutionId ?? this.resolutionId,
      eventType: eventType ?? this.eventType,
      fromStatus: fromStatus ?? this.fromStatus,
      toStatus: toStatus ?? this.toStatus,
      metadataJson: metadataJson ?? this.metadataJson,
      occurredAt: occurredAt ?? this.occurredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (resolutionId.present) {
      map['resolution_id'] = Variable<String>(resolutionId.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (fromStatus.present) {
      map['from_status'] = Variable<String>(fromStatus.value);
    }
    if (toStatus.present) {
      map['to_status'] = Variable<String>(toStatus.value);
    }
    if (metadataJson.present) {
      map['metadata_json'] = Variable<String>(metadataJson.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResolutionAuditEventsCompanion(')
          ..write('id: $id, ')
          ..write('resolutionId: $resolutionId, ')
          ..write('eventType: $eventType, ')
          ..write('fromStatus: $fromStatus, ')
          ..write('toStatus: $toStatus, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TargetProgressLogsTable extends TargetProgressLogs
    with TableInfo<$TargetProgressLogsTable, TargetProgressLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TargetProgressLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolutionIdMeta = const VerificationMeta(
    'resolutionId',
  );
  @override
  late final GeneratedColumn<String> resolutionId = GeneratedColumn<String>(
    'resolution_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES resolutions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _deltaValueMeta = const VerificationMeta(
    'deltaValue',
  );
  @override
  late final GeneratedColumn<double> deltaValue = GeneratedColumn<double>(
    'delta_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceActivityLogIdMeta =
      const VerificationMeta('sourceActivityLogId');
  @override
  late final GeneratedColumn<String> sourceActivityLogId =
      GeneratedColumn<String>(
        'source_activity_log_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _loggedLocalDateMeta = const VerificationMeta(
    'loggedLocalDate',
  );
  @override
  late final GeneratedColumn<String> loggedLocalDate = GeneratedColumn<String>(
    'logged_local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    resolutionId,
    deltaValue,
    sourceType,
    sourceActivityLogId,
    loggedLocalDate,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'target_progress_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<TargetProgressLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('resolution_id')) {
      context.handle(
        _resolutionIdMeta,
        resolutionId.isAcceptableOrUnknown(
          data['resolution_id']!,
          _resolutionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resolutionIdMeta);
    }
    if (data.containsKey('delta_value')) {
      context.handle(
        _deltaValueMeta,
        deltaValue.isAcceptableOrUnknown(data['delta_value']!, _deltaValueMeta),
      );
    } else if (isInserting) {
      context.missing(_deltaValueMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_activity_log_id')) {
      context.handle(
        _sourceActivityLogIdMeta,
        sourceActivityLogId.isAcceptableOrUnknown(
          data['source_activity_log_id']!,
          _sourceActivityLogIdMeta,
        ),
      );
    }
    if (data.containsKey('logged_local_date')) {
      context.handle(
        _loggedLocalDateMeta,
        loggedLocalDate.isAcceptableOrUnknown(
          data['logged_local_date']!,
          _loggedLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_loggedLocalDateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TargetProgressLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TargetProgressLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      resolutionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolution_id'],
      )!,
      deltaValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}delta_value'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sourceActivityLogId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_activity_log_id'],
      ),
      loggedLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logged_local_date'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TargetProgressLogsTable createAlias(String alias) {
    return $TargetProgressLogsTable(attachedDatabase, alias);
  }
}

class TargetProgressLogRow extends DataClass
    implements Insertable<TargetProgressLogRow> {
  final String id;
  final String resolutionId;
  final double deltaValue;
  final String sourceType;
  final String? sourceActivityLogId;
  final String loggedLocalDate;
  final String? note;
  final int createdAt;
  const TargetProgressLogRow({
    required this.id,
    required this.resolutionId,
    required this.deltaValue,
    required this.sourceType,
    this.sourceActivityLogId,
    required this.loggedLocalDate,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['resolution_id'] = Variable<String>(resolutionId);
    map['delta_value'] = Variable<double>(deltaValue);
    map['source_type'] = Variable<String>(sourceType);
    if (!nullToAbsent || sourceActivityLogId != null) {
      map['source_activity_log_id'] = Variable<String>(sourceActivityLogId);
    }
    map['logged_local_date'] = Variable<String>(loggedLocalDate);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  TargetProgressLogsCompanion toCompanion(bool nullToAbsent) {
    return TargetProgressLogsCompanion(
      id: Value(id),
      resolutionId: Value(resolutionId),
      deltaValue: Value(deltaValue),
      sourceType: Value(sourceType),
      sourceActivityLogId: sourceActivityLogId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceActivityLogId),
      loggedLocalDate: Value(loggedLocalDate),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory TargetProgressLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TargetProgressLogRow(
      id: serializer.fromJson<String>(json['id']),
      resolutionId: serializer.fromJson<String>(json['resolutionId']),
      deltaValue: serializer.fromJson<double>(json['deltaValue']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sourceActivityLogId: serializer.fromJson<String?>(
        json['sourceActivityLogId'],
      ),
      loggedLocalDate: serializer.fromJson<String>(json['loggedLocalDate']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'resolutionId': serializer.toJson<String>(resolutionId),
      'deltaValue': serializer.toJson<double>(deltaValue),
      'sourceType': serializer.toJson<String>(sourceType),
      'sourceActivityLogId': serializer.toJson<String?>(sourceActivityLogId),
      'loggedLocalDate': serializer.toJson<String>(loggedLocalDate),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  TargetProgressLogRow copyWith({
    String? id,
    String? resolutionId,
    double? deltaValue,
    String? sourceType,
    Value<String?> sourceActivityLogId = const Value.absent(),
    String? loggedLocalDate,
    Value<String?> note = const Value.absent(),
    int? createdAt,
  }) => TargetProgressLogRow(
    id: id ?? this.id,
    resolutionId: resolutionId ?? this.resolutionId,
    deltaValue: deltaValue ?? this.deltaValue,
    sourceType: sourceType ?? this.sourceType,
    sourceActivityLogId: sourceActivityLogId.present
        ? sourceActivityLogId.value
        : this.sourceActivityLogId,
    loggedLocalDate: loggedLocalDate ?? this.loggedLocalDate,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  TargetProgressLogRow copyWithCompanion(TargetProgressLogsCompanion data) {
    return TargetProgressLogRow(
      id: data.id.present ? data.id.value : this.id,
      resolutionId: data.resolutionId.present
          ? data.resolutionId.value
          : this.resolutionId,
      deltaValue: data.deltaValue.present
          ? data.deltaValue.value
          : this.deltaValue,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceActivityLogId: data.sourceActivityLogId.present
          ? data.sourceActivityLogId.value
          : this.sourceActivityLogId,
      loggedLocalDate: data.loggedLocalDate.present
          ? data.loggedLocalDate.value
          : this.loggedLocalDate,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TargetProgressLogRow(')
          ..write('id: $id, ')
          ..write('resolutionId: $resolutionId, ')
          ..write('deltaValue: $deltaValue, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceActivityLogId: $sourceActivityLogId, ')
          ..write('loggedLocalDate: $loggedLocalDate, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    resolutionId,
    deltaValue,
    sourceType,
    sourceActivityLogId,
    loggedLocalDate,
    note,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TargetProgressLogRow &&
          other.id == this.id &&
          other.resolutionId == this.resolutionId &&
          other.deltaValue == this.deltaValue &&
          other.sourceType == this.sourceType &&
          other.sourceActivityLogId == this.sourceActivityLogId &&
          other.loggedLocalDate == this.loggedLocalDate &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class TargetProgressLogsCompanion
    extends UpdateCompanion<TargetProgressLogRow> {
  final Value<String> id;
  final Value<String> resolutionId;
  final Value<double> deltaValue;
  final Value<String> sourceType;
  final Value<String?> sourceActivityLogId;
  final Value<String> loggedLocalDate;
  final Value<String?> note;
  final Value<int> createdAt;
  final Value<int> rowid;
  const TargetProgressLogsCompanion({
    this.id = const Value.absent(),
    this.resolutionId = const Value.absent(),
    this.deltaValue = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceActivityLogId = const Value.absent(),
    this.loggedLocalDate = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TargetProgressLogsCompanion.insert({
    required String id,
    required String resolutionId,
    required double deltaValue,
    required String sourceType,
    this.sourceActivityLogId = const Value.absent(),
    required String loggedLocalDate,
    this.note = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       resolutionId = Value(resolutionId),
       deltaValue = Value(deltaValue),
       sourceType = Value(sourceType),
       loggedLocalDate = Value(loggedLocalDate),
       createdAt = Value(createdAt);
  static Insertable<TargetProgressLogRow> custom({
    Expression<String>? id,
    Expression<String>? resolutionId,
    Expression<double>? deltaValue,
    Expression<String>? sourceType,
    Expression<String>? sourceActivityLogId,
    Expression<String>? loggedLocalDate,
    Expression<String>? note,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (resolutionId != null) 'resolution_id': resolutionId,
      if (deltaValue != null) 'delta_value': deltaValue,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceActivityLogId != null)
        'source_activity_log_id': sourceActivityLogId,
      if (loggedLocalDate != null) 'logged_local_date': loggedLocalDate,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TargetProgressLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? resolutionId,
    Value<double>? deltaValue,
    Value<String>? sourceType,
    Value<String?>? sourceActivityLogId,
    Value<String>? loggedLocalDate,
    Value<String?>? note,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return TargetProgressLogsCompanion(
      id: id ?? this.id,
      resolutionId: resolutionId ?? this.resolutionId,
      deltaValue: deltaValue ?? this.deltaValue,
      sourceType: sourceType ?? this.sourceType,
      sourceActivityLogId: sourceActivityLogId ?? this.sourceActivityLogId,
      loggedLocalDate: loggedLocalDate ?? this.loggedLocalDate,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (resolutionId.present) {
      map['resolution_id'] = Variable<String>(resolutionId.value);
    }
    if (deltaValue.present) {
      map['delta_value'] = Variable<double>(deltaValue.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceActivityLogId.present) {
      map['source_activity_log_id'] = Variable<String>(
        sourceActivityLogId.value,
      );
    }
    if (loggedLocalDate.present) {
      map['logged_local_date'] = Variable<String>(loggedLocalDate.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TargetProgressLogsCompanion(')
          ..write('id: $id, ')
          ..write('resolutionId: $resolutionId, ')
          ..write('deltaValue: $deltaValue, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceActivityLogId: $sourceActivityLogId, ')
          ..write('loggedLocalDate: $loggedLocalDate, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyTasksTable extends DailyTasks
    with TableInfo<$DailyTasksTable, DailyTaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduleVersionIdMeta = const VerificationMeta(
    'scheduleVersionId',
  );
  @override
  late final GeneratedColumn<String> scheduleVersionId =
      GeneratedColumn<String>(
        'schedule_version_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotIndexMeta = const VerificationMeta(
    'slotIndex',
  );
  @override
  late final GeneratedColumn<int> slotIndex = GeneratedColumn<int>(
    'slot_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _titleSnapshotMeta = const VerificationMeta(
    'titleSnapshot',
  );
  @override
  late final GeneratedColumn<String> titleSnapshot = GeneratedColumn<String>(
    'title_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categorySnapshotMeta = const VerificationMeta(
    'categorySnapshot',
  );
  @override
  late final GeneratedColumn<String> categorySnapshot = GeneratedColumn<String>(
    'category_snapshot',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preferredTimeMinutesMeta =
      const VerificationMeta('preferredTimeMinutes');
  @override
  late final GeneratedColumn<int> preferredTimeMinutes = GeneratedColumn<int>(
    'preferred_time_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expectedDurationMinutesMeta =
      const VerificationMeta('expectedDurationMinutes');
  @override
  late final GeneratedColumn<int> expectedDurationMinutes =
      GeneratedColumn<int>(
        'expected_duration_minutes',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _plannedQuantityMeta = const VerificationMeta(
    'plannedQuantity',
  );
  @override
  late final GeneratedColumn<double> plannedQuantity = GeneratedColumn<double>(
    'planned_quantity',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityUnitMeta = const VerificationMeta(
    'quantityUnit',
  );
  @override
  late final GeneratedColumn<String> quantityUnit = GeneratedColumn<String>(
    'quantity_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceType,
    sourceId,
    scheduleVersionId,
    localDate,
    slotIndex,
    titleSnapshot,
    categorySnapshot,
    preferredTimeMinutes,
    expectedDurationMinutes,
    plannedQuantity,
    quantityUnit,
    status,
    timezone,
    createdAt,
    updatedAt,
    completedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyTaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('schedule_version_id')) {
      context.handle(
        _scheduleVersionIdMeta,
        scheduleVersionId.isAcceptableOrUnknown(
          data['schedule_version_id']!,
          _scheduleVersionIdMeta,
        ),
      );
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('slot_index')) {
      context.handle(
        _slotIndexMeta,
        slotIndex.isAcceptableOrUnknown(data['slot_index']!, _slotIndexMeta),
      );
    }
    if (data.containsKey('title_snapshot')) {
      context.handle(
        _titleSnapshotMeta,
        titleSnapshot.isAcceptableOrUnknown(
          data['title_snapshot']!,
          _titleSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_titleSnapshotMeta);
    }
    if (data.containsKey('category_snapshot')) {
      context.handle(
        _categorySnapshotMeta,
        categorySnapshot.isAcceptableOrUnknown(
          data['category_snapshot']!,
          _categorySnapshotMeta,
        ),
      );
    }
    if (data.containsKey('preferred_time_minutes')) {
      context.handle(
        _preferredTimeMinutesMeta,
        preferredTimeMinutes.isAcceptableOrUnknown(
          data['preferred_time_minutes']!,
          _preferredTimeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('expected_duration_minutes')) {
      context.handle(
        _expectedDurationMinutesMeta,
        expectedDurationMinutes.isAcceptableOrUnknown(
          data['expected_duration_minutes']!,
          _expectedDurationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('planned_quantity')) {
      context.handle(
        _plannedQuantityMeta,
        plannedQuantity.isAcceptableOrUnknown(
          data['planned_quantity']!,
          _plannedQuantityMeta,
        ),
      );
    }
    if (data.containsKey('quantity_unit')) {
      context.handle(
        _quantityUnitMeta,
        quantityUnit.isAcceptableOrUnknown(
          data['quantity_unit']!,
          _quantityUnitMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyTaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyTaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      scheduleVersionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_version_id'],
      ),
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      slotIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot_index'],
      )!,
      titleSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_snapshot'],
      )!,
      categorySnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_snapshot'],
      ),
      preferredTimeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preferred_time_minutes'],
      ),
      expectedDurationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_duration_minutes'],
      ),
      plannedQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}planned_quantity'],
      ),
      quantityUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity_unit'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $DailyTasksTable createAlias(String alias) {
    return $DailyTasksTable(attachedDatabase, alias);
  }
}

class DailyTaskRow extends DataClass implements Insertable<DailyTaskRow> {
  final String id;
  final String sourceType;
  final String sourceId;
  final String? scheduleVersionId;
  final String localDate;
  final int slotIndex;
  final String titleSnapshot;
  final String? categorySnapshot;
  final int? preferredTimeMinutes;
  final int? expectedDurationMinutes;
  final double? plannedQuantity;
  final String? quantityUnit;
  final String status;
  final String timezone;
  final int createdAt;
  final int updatedAt;
  final int? completedAt;
  final int? deletedAt;
  const DailyTaskRow({
    required this.id,
    required this.sourceType,
    required this.sourceId,
    this.scheduleVersionId,
    required this.localDate,
    required this.slotIndex,
    required this.titleSnapshot,
    this.categorySnapshot,
    this.preferredTimeMinutes,
    this.expectedDurationMinutes,
    this.plannedQuantity,
    this.quantityUnit,
    required this.status,
    required this.timezone,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source_type'] = Variable<String>(sourceType);
    map['source_id'] = Variable<String>(sourceId);
    if (!nullToAbsent || scheduleVersionId != null) {
      map['schedule_version_id'] = Variable<String>(scheduleVersionId);
    }
    map['local_date'] = Variable<String>(localDate);
    map['slot_index'] = Variable<int>(slotIndex);
    map['title_snapshot'] = Variable<String>(titleSnapshot);
    if (!nullToAbsent || categorySnapshot != null) {
      map['category_snapshot'] = Variable<String>(categorySnapshot);
    }
    if (!nullToAbsent || preferredTimeMinutes != null) {
      map['preferred_time_minutes'] = Variable<int>(preferredTimeMinutes);
    }
    if (!nullToAbsent || expectedDurationMinutes != null) {
      map['expected_duration_minutes'] = Variable<int>(expectedDurationMinutes);
    }
    if (!nullToAbsent || plannedQuantity != null) {
      map['planned_quantity'] = Variable<double>(plannedQuantity);
    }
    if (!nullToAbsent || quantityUnit != null) {
      map['quantity_unit'] = Variable<String>(quantityUnit);
    }
    map['status'] = Variable<String>(status);
    map['timezone'] = Variable<String>(timezone);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(completedAt);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  DailyTasksCompanion toCompanion(bool nullToAbsent) {
    return DailyTasksCompanion(
      id: Value(id),
      sourceType: Value(sourceType),
      sourceId: Value(sourceId),
      scheduleVersionId: scheduleVersionId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduleVersionId),
      localDate: Value(localDate),
      slotIndex: Value(slotIndex),
      titleSnapshot: Value(titleSnapshot),
      categorySnapshot: categorySnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(categorySnapshot),
      preferredTimeMinutes: preferredTimeMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredTimeMinutes),
      expectedDurationMinutes: expectedDurationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedDurationMinutes),
      plannedQuantity: plannedQuantity == null && nullToAbsent
          ? const Value.absent()
          : Value(plannedQuantity),
      quantityUnit: quantityUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityUnit),
      status: Value(status),
      timezone: Value(timezone),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory DailyTaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyTaskRow(
      id: serializer.fromJson<String>(json['id']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      scheduleVersionId: serializer.fromJson<String?>(
        json['scheduleVersionId'],
      ),
      localDate: serializer.fromJson<String>(json['localDate']),
      slotIndex: serializer.fromJson<int>(json['slotIndex']),
      titleSnapshot: serializer.fromJson<String>(json['titleSnapshot']),
      categorySnapshot: serializer.fromJson<String?>(json['categorySnapshot']),
      preferredTimeMinutes: serializer.fromJson<int?>(
        json['preferredTimeMinutes'],
      ),
      expectedDurationMinutes: serializer.fromJson<int?>(
        json['expectedDurationMinutes'],
      ),
      plannedQuantity: serializer.fromJson<double?>(json['plannedQuantity']),
      quantityUnit: serializer.fromJson<String?>(json['quantityUnit']),
      status: serializer.fromJson<String>(json['status']),
      timezone: serializer.fromJson<String>(json['timezone']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      completedAt: serializer.fromJson<int?>(json['completedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sourceType': serializer.toJson<String>(sourceType),
      'sourceId': serializer.toJson<String>(sourceId),
      'scheduleVersionId': serializer.toJson<String?>(scheduleVersionId),
      'localDate': serializer.toJson<String>(localDate),
      'slotIndex': serializer.toJson<int>(slotIndex),
      'titleSnapshot': serializer.toJson<String>(titleSnapshot),
      'categorySnapshot': serializer.toJson<String?>(categorySnapshot),
      'preferredTimeMinutes': serializer.toJson<int?>(preferredTimeMinutes),
      'expectedDurationMinutes': serializer.toJson<int?>(
        expectedDurationMinutes,
      ),
      'plannedQuantity': serializer.toJson<double?>(plannedQuantity),
      'quantityUnit': serializer.toJson<String?>(quantityUnit),
      'status': serializer.toJson<String>(status),
      'timezone': serializer.toJson<String>(timezone),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'completedAt': serializer.toJson<int?>(completedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  DailyTaskRow copyWith({
    String? id,
    String? sourceType,
    String? sourceId,
    Value<String?> scheduleVersionId = const Value.absent(),
    String? localDate,
    int? slotIndex,
    String? titleSnapshot,
    Value<String?> categorySnapshot = const Value.absent(),
    Value<int?> preferredTimeMinutes = const Value.absent(),
    Value<int?> expectedDurationMinutes = const Value.absent(),
    Value<double?> plannedQuantity = const Value.absent(),
    Value<String?> quantityUnit = const Value.absent(),
    String? status,
    String? timezone,
    int? createdAt,
    int? updatedAt,
    Value<int?> completedAt = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
  }) => DailyTaskRow(
    id: id ?? this.id,
    sourceType: sourceType ?? this.sourceType,
    sourceId: sourceId ?? this.sourceId,
    scheduleVersionId: scheduleVersionId.present
        ? scheduleVersionId.value
        : this.scheduleVersionId,
    localDate: localDate ?? this.localDate,
    slotIndex: slotIndex ?? this.slotIndex,
    titleSnapshot: titleSnapshot ?? this.titleSnapshot,
    categorySnapshot: categorySnapshot.present
        ? categorySnapshot.value
        : this.categorySnapshot,
    preferredTimeMinutes: preferredTimeMinutes.present
        ? preferredTimeMinutes.value
        : this.preferredTimeMinutes,
    expectedDurationMinutes: expectedDurationMinutes.present
        ? expectedDurationMinutes.value
        : this.expectedDurationMinutes,
    plannedQuantity: plannedQuantity.present
        ? plannedQuantity.value
        : this.plannedQuantity,
    quantityUnit: quantityUnit.present ? quantityUnit.value : this.quantityUnit,
    status: status ?? this.status,
    timezone: timezone ?? this.timezone,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  DailyTaskRow copyWithCompanion(DailyTasksCompanion data) {
    return DailyTaskRow(
      id: data.id.present ? data.id.value : this.id,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      scheduleVersionId: data.scheduleVersionId.present
          ? data.scheduleVersionId.value
          : this.scheduleVersionId,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      slotIndex: data.slotIndex.present ? data.slotIndex.value : this.slotIndex,
      titleSnapshot: data.titleSnapshot.present
          ? data.titleSnapshot.value
          : this.titleSnapshot,
      categorySnapshot: data.categorySnapshot.present
          ? data.categorySnapshot.value
          : this.categorySnapshot,
      preferredTimeMinutes: data.preferredTimeMinutes.present
          ? data.preferredTimeMinutes.value
          : this.preferredTimeMinutes,
      expectedDurationMinutes: data.expectedDurationMinutes.present
          ? data.expectedDurationMinutes.value
          : this.expectedDurationMinutes,
      plannedQuantity: data.plannedQuantity.present
          ? data.plannedQuantity.value
          : this.plannedQuantity,
      quantityUnit: data.quantityUnit.present
          ? data.quantityUnit.value
          : this.quantityUnit,
      status: data.status.present ? data.status.value : this.status,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyTaskRow(')
          ..write('id: $id, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('scheduleVersionId: $scheduleVersionId, ')
          ..write('localDate: $localDate, ')
          ..write('slotIndex: $slotIndex, ')
          ..write('titleSnapshot: $titleSnapshot, ')
          ..write('categorySnapshot: $categorySnapshot, ')
          ..write('preferredTimeMinutes: $preferredTimeMinutes, ')
          ..write('expectedDurationMinutes: $expectedDurationMinutes, ')
          ..write('plannedQuantity: $plannedQuantity, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('status: $status, ')
          ..write('timezone: $timezone, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceType,
    sourceId,
    scheduleVersionId,
    localDate,
    slotIndex,
    titleSnapshot,
    categorySnapshot,
    preferredTimeMinutes,
    expectedDurationMinutes,
    plannedQuantity,
    quantityUnit,
    status,
    timezone,
    createdAt,
    updatedAt,
    completedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyTaskRow &&
          other.id == this.id &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.scheduleVersionId == this.scheduleVersionId &&
          other.localDate == this.localDate &&
          other.slotIndex == this.slotIndex &&
          other.titleSnapshot == this.titleSnapshot &&
          other.categorySnapshot == this.categorySnapshot &&
          other.preferredTimeMinutes == this.preferredTimeMinutes &&
          other.expectedDurationMinutes == this.expectedDurationMinutes &&
          other.plannedQuantity == this.plannedQuantity &&
          other.quantityUnit == this.quantityUnit &&
          other.status == this.status &&
          other.timezone == this.timezone &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.completedAt == this.completedAt &&
          other.deletedAt == this.deletedAt);
}

class DailyTasksCompanion extends UpdateCompanion<DailyTaskRow> {
  final Value<String> id;
  final Value<String> sourceType;
  final Value<String> sourceId;
  final Value<String?> scheduleVersionId;
  final Value<String> localDate;
  final Value<int> slotIndex;
  final Value<String> titleSnapshot;
  final Value<String?> categorySnapshot;
  final Value<int?> preferredTimeMinutes;
  final Value<int?> expectedDurationMinutes;
  final Value<double?> plannedQuantity;
  final Value<String?> quantityUnit;
  final Value<String> status;
  final Value<String> timezone;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> completedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const DailyTasksCompanion({
    this.id = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.scheduleVersionId = const Value.absent(),
    this.localDate = const Value.absent(),
    this.slotIndex = const Value.absent(),
    this.titleSnapshot = const Value.absent(),
    this.categorySnapshot = const Value.absent(),
    this.preferredTimeMinutes = const Value.absent(),
    this.expectedDurationMinutes = const Value.absent(),
    this.plannedQuantity = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.status = const Value.absent(),
    this.timezone = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyTasksCompanion.insert({
    required String id,
    required String sourceType,
    required String sourceId,
    this.scheduleVersionId = const Value.absent(),
    required String localDate,
    this.slotIndex = const Value.absent(),
    required String titleSnapshot,
    this.categorySnapshot = const Value.absent(),
    this.preferredTimeMinutes = const Value.absent(),
    this.expectedDurationMinutes = const Value.absent(),
    this.plannedQuantity = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    required String status,
    required String timezone,
    required int createdAt,
    required int updatedAt,
    this.completedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sourceType = Value(sourceType),
       sourceId = Value(sourceId),
       localDate = Value(localDate),
       titleSnapshot = Value(titleSnapshot),
       status = Value(status),
       timezone = Value(timezone),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DailyTaskRow> custom({
    Expression<String>? id,
    Expression<String>? sourceType,
    Expression<String>? sourceId,
    Expression<String>? scheduleVersionId,
    Expression<String>? localDate,
    Expression<int>? slotIndex,
    Expression<String>? titleSnapshot,
    Expression<String>? categorySnapshot,
    Expression<int>? preferredTimeMinutes,
    Expression<int>? expectedDurationMinutes,
    Expression<double>? plannedQuantity,
    Expression<String>? quantityUnit,
    Expression<String>? status,
    Expression<String>? timezone,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? completedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (scheduleVersionId != null) 'schedule_version_id': scheduleVersionId,
      if (localDate != null) 'local_date': localDate,
      if (slotIndex != null) 'slot_index': slotIndex,
      if (titleSnapshot != null) 'title_snapshot': titleSnapshot,
      if (categorySnapshot != null) 'category_snapshot': categorySnapshot,
      if (preferredTimeMinutes != null)
        'preferred_time_minutes': preferredTimeMinutes,
      if (expectedDurationMinutes != null)
        'expected_duration_minutes': expectedDurationMinutes,
      if (plannedQuantity != null) 'planned_quantity': plannedQuantity,
      if (quantityUnit != null) 'quantity_unit': quantityUnit,
      if (status != null) 'status': status,
      if (timezone != null) 'timezone': timezone,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyTasksCompanion copyWith({
    Value<String>? id,
    Value<String>? sourceType,
    Value<String>? sourceId,
    Value<String?>? scheduleVersionId,
    Value<String>? localDate,
    Value<int>? slotIndex,
    Value<String>? titleSnapshot,
    Value<String?>? categorySnapshot,
    Value<int?>? preferredTimeMinutes,
    Value<int?>? expectedDurationMinutes,
    Value<double?>? plannedQuantity,
    Value<String?>? quantityUnit,
    Value<String>? status,
    Value<String>? timezone,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? completedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return DailyTasksCompanion(
      id: id ?? this.id,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      scheduleVersionId: scheduleVersionId ?? this.scheduleVersionId,
      localDate: localDate ?? this.localDate,
      slotIndex: slotIndex ?? this.slotIndex,
      titleSnapshot: titleSnapshot ?? this.titleSnapshot,
      categorySnapshot: categorySnapshot ?? this.categorySnapshot,
      preferredTimeMinutes: preferredTimeMinutes ?? this.preferredTimeMinutes,
      expectedDurationMinutes:
          expectedDurationMinutes ?? this.expectedDurationMinutes,
      plannedQuantity: plannedQuantity ?? this.plannedQuantity,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      status: status ?? this.status,
      timezone: timezone ?? this.timezone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (scheduleVersionId.present) {
      map['schedule_version_id'] = Variable<String>(scheduleVersionId.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (slotIndex.present) {
      map['slot_index'] = Variable<int>(slotIndex.value);
    }
    if (titleSnapshot.present) {
      map['title_snapshot'] = Variable<String>(titleSnapshot.value);
    }
    if (categorySnapshot.present) {
      map['category_snapshot'] = Variable<String>(categorySnapshot.value);
    }
    if (preferredTimeMinutes.present) {
      map['preferred_time_minutes'] = Variable<int>(preferredTimeMinutes.value);
    }
    if (expectedDurationMinutes.present) {
      map['expected_duration_minutes'] = Variable<int>(
        expectedDurationMinutes.value,
      );
    }
    if (plannedQuantity.present) {
      map['planned_quantity'] = Variable<double>(plannedQuantity.value);
    }
    if (quantityUnit.present) {
      map['quantity_unit'] = Variable<String>(quantityUnit.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyTasksCompanion(')
          ..write('id: $id, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('scheduleVersionId: $scheduleVersionId, ')
          ..write('localDate: $localDate, ')
          ..write('slotIndex: $slotIndex, ')
          ..write('titleSnapshot: $titleSnapshot, ')
          ..write('categorySnapshot: $categorySnapshot, ')
          ..write('preferredTimeMinutes: $preferredTimeMinutes, ')
          ..write('expectedDurationMinutes: $expectedDurationMinutes, ')
          ..write('plannedQuantity: $plannedQuantity, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('status: $status, ')
          ..write('timezone: $timezone, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActivityLogsTable extends ActivityLogs
    with TableInfo<$ActivityLogsTable, ActivityLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyTaskIdMeta = const VerificationMeta(
    'dailyTaskId',
  );
  @override
  late final GeneratedColumn<String> dailyTaskId = GeneratedColumn<String>(
    'daily_task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES daily_tasks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loggedLocalDateMeta = const VerificationMeta(
    'loggedLocalDate',
  );
  @override
  late final GeneratedColumn<String> loggedLocalDate = GeneratedColumn<String>(
    'logged_local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualQuantityMeta = const VerificationMeta(
    'actualQuantity',
  );
  @override
  late final GeneratedColumn<double> actualQuantity = GeneratedColumn<double>(
    'actual_quantity',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityUnitMeta = const VerificationMeta(
    'quantityUnit',
  );
  @override
  late final GeneratedColumn<String> quantityUnit = GeneratedColumn<String>(
    'quantity_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualDurationMinutesMeta =
      const VerificationMeta('actualDurationMinutes');
  @override
  late final GeneratedColumn<int> actualDurationMinutes = GeneratedColumn<int>(
    'actual_duration_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supersedesLogIdMeta = const VerificationMeta(
    'supersedesLogId',
  );
  @override
  late final GeneratedColumn<String> supersedesLogId = GeneratedColumn<String>(
    'supersedes_log_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCurrentMeta = const VerificationMeta(
    'isCurrent',
  );
  @override
  late final GeneratedColumn<int> isCurrent = GeneratedColumn<int>(
    'is_current',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dailyTaskId,
    sourceType,
    sourceId,
    loggedLocalDate,
    eventType,
    actualQuantity,
    quantityUnit,
    actualDurationMinutes,
    note,
    supersedesLogId,
    isCurrent,
    timezone,
    occurredAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('daily_task_id')) {
      context.handle(
        _dailyTaskIdMeta,
        dailyTaskId.isAcceptableOrUnknown(
          data['daily_task_id']!,
          _dailyTaskIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyTaskIdMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('logged_local_date')) {
      context.handle(
        _loggedLocalDateMeta,
        loggedLocalDate.isAcceptableOrUnknown(
          data['logged_local_date']!,
          _loggedLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_loggedLocalDateMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('actual_quantity')) {
      context.handle(
        _actualQuantityMeta,
        actualQuantity.isAcceptableOrUnknown(
          data['actual_quantity']!,
          _actualQuantityMeta,
        ),
      );
    }
    if (data.containsKey('quantity_unit')) {
      context.handle(
        _quantityUnitMeta,
        quantityUnit.isAcceptableOrUnknown(
          data['quantity_unit']!,
          _quantityUnitMeta,
        ),
      );
    }
    if (data.containsKey('actual_duration_minutes')) {
      context.handle(
        _actualDurationMinutesMeta,
        actualDurationMinutes.isAcceptableOrUnknown(
          data['actual_duration_minutes']!,
          _actualDurationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('supersedes_log_id')) {
      context.handle(
        _supersedesLogIdMeta,
        supersedesLogId.isAcceptableOrUnknown(
          data['supersedes_log_id']!,
          _supersedesLogIdMeta,
        ),
      );
    }
    if (data.containsKey('is_current')) {
      context.handle(
        _isCurrentMeta,
        isCurrent.isAcceptableOrUnknown(data['is_current']!, _isCurrentMeta),
      );
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dailyTaskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}daily_task_id'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      loggedLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logged_local_date'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      actualQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}actual_quantity'],
      ),
      quantityUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity_unit'],
      ),
      actualDurationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_duration_minutes'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      supersedesLogId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supersedes_log_id'],
      ),
      isCurrent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_current'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ActivityLogsTable createAlias(String alias) {
    return $ActivityLogsTable(attachedDatabase, alias);
  }
}

class ActivityLogRow extends DataClass implements Insertable<ActivityLogRow> {
  final String id;
  final String dailyTaskId;
  final String sourceType;
  final String sourceId;
  final String loggedLocalDate;
  final String eventType;
  final double? actualQuantity;
  final String? quantityUnit;
  final int? actualDurationMinutes;
  final String? note;
  final String? supersedesLogId;
  final int isCurrent;
  final String timezone;
  final int occurredAt;
  final int createdAt;
  const ActivityLogRow({
    required this.id,
    required this.dailyTaskId,
    required this.sourceType,
    required this.sourceId,
    required this.loggedLocalDate,
    required this.eventType,
    this.actualQuantity,
    this.quantityUnit,
    this.actualDurationMinutes,
    this.note,
    this.supersedesLogId,
    required this.isCurrent,
    required this.timezone,
    required this.occurredAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['daily_task_id'] = Variable<String>(dailyTaskId);
    map['source_type'] = Variable<String>(sourceType);
    map['source_id'] = Variable<String>(sourceId);
    map['logged_local_date'] = Variable<String>(loggedLocalDate);
    map['event_type'] = Variable<String>(eventType);
    if (!nullToAbsent || actualQuantity != null) {
      map['actual_quantity'] = Variable<double>(actualQuantity);
    }
    if (!nullToAbsent || quantityUnit != null) {
      map['quantity_unit'] = Variable<String>(quantityUnit);
    }
    if (!nullToAbsent || actualDurationMinutes != null) {
      map['actual_duration_minutes'] = Variable<int>(actualDurationMinutes);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || supersedesLogId != null) {
      map['supersedes_log_id'] = Variable<String>(supersedesLogId);
    }
    map['is_current'] = Variable<int>(isCurrent);
    map['timezone'] = Variable<String>(timezone);
    map['occurred_at'] = Variable<int>(occurredAt);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ActivityLogsCompanion toCompanion(bool nullToAbsent) {
    return ActivityLogsCompanion(
      id: Value(id),
      dailyTaskId: Value(dailyTaskId),
      sourceType: Value(sourceType),
      sourceId: Value(sourceId),
      loggedLocalDate: Value(loggedLocalDate),
      eventType: Value(eventType),
      actualQuantity: actualQuantity == null && nullToAbsent
          ? const Value.absent()
          : Value(actualQuantity),
      quantityUnit: quantityUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityUnit),
      actualDurationMinutes: actualDurationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(actualDurationMinutes),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      supersedesLogId: supersedesLogId == null && nullToAbsent
          ? const Value.absent()
          : Value(supersedesLogId),
      isCurrent: Value(isCurrent),
      timezone: Value(timezone),
      occurredAt: Value(occurredAt),
      createdAt: Value(createdAt),
    );
  }

  factory ActivityLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityLogRow(
      id: serializer.fromJson<String>(json['id']),
      dailyTaskId: serializer.fromJson<String>(json['dailyTaskId']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      loggedLocalDate: serializer.fromJson<String>(json['loggedLocalDate']),
      eventType: serializer.fromJson<String>(json['eventType']),
      actualQuantity: serializer.fromJson<double?>(json['actualQuantity']),
      quantityUnit: serializer.fromJson<String?>(json['quantityUnit']),
      actualDurationMinutes: serializer.fromJson<int?>(
        json['actualDurationMinutes'],
      ),
      note: serializer.fromJson<String?>(json['note']),
      supersedesLogId: serializer.fromJson<String?>(json['supersedesLogId']),
      isCurrent: serializer.fromJson<int>(json['isCurrent']),
      timezone: serializer.fromJson<String>(json['timezone']),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dailyTaskId': serializer.toJson<String>(dailyTaskId),
      'sourceType': serializer.toJson<String>(sourceType),
      'sourceId': serializer.toJson<String>(sourceId),
      'loggedLocalDate': serializer.toJson<String>(loggedLocalDate),
      'eventType': serializer.toJson<String>(eventType),
      'actualQuantity': serializer.toJson<double?>(actualQuantity),
      'quantityUnit': serializer.toJson<String?>(quantityUnit),
      'actualDurationMinutes': serializer.toJson<int?>(actualDurationMinutes),
      'note': serializer.toJson<String?>(note),
      'supersedesLogId': serializer.toJson<String?>(supersedesLogId),
      'isCurrent': serializer.toJson<int>(isCurrent),
      'timezone': serializer.toJson<String>(timezone),
      'occurredAt': serializer.toJson<int>(occurredAt),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  ActivityLogRow copyWith({
    String? id,
    String? dailyTaskId,
    String? sourceType,
    String? sourceId,
    String? loggedLocalDate,
    String? eventType,
    Value<double?> actualQuantity = const Value.absent(),
    Value<String?> quantityUnit = const Value.absent(),
    Value<int?> actualDurationMinutes = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> supersedesLogId = const Value.absent(),
    int? isCurrent,
    String? timezone,
    int? occurredAt,
    int? createdAt,
  }) => ActivityLogRow(
    id: id ?? this.id,
    dailyTaskId: dailyTaskId ?? this.dailyTaskId,
    sourceType: sourceType ?? this.sourceType,
    sourceId: sourceId ?? this.sourceId,
    loggedLocalDate: loggedLocalDate ?? this.loggedLocalDate,
    eventType: eventType ?? this.eventType,
    actualQuantity: actualQuantity.present
        ? actualQuantity.value
        : this.actualQuantity,
    quantityUnit: quantityUnit.present ? quantityUnit.value : this.quantityUnit,
    actualDurationMinutes: actualDurationMinutes.present
        ? actualDurationMinutes.value
        : this.actualDurationMinutes,
    note: note.present ? note.value : this.note,
    supersedesLogId: supersedesLogId.present
        ? supersedesLogId.value
        : this.supersedesLogId,
    isCurrent: isCurrent ?? this.isCurrent,
    timezone: timezone ?? this.timezone,
    occurredAt: occurredAt ?? this.occurredAt,
    createdAt: createdAt ?? this.createdAt,
  );
  ActivityLogRow copyWithCompanion(ActivityLogsCompanion data) {
    return ActivityLogRow(
      id: data.id.present ? data.id.value : this.id,
      dailyTaskId: data.dailyTaskId.present
          ? data.dailyTaskId.value
          : this.dailyTaskId,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      loggedLocalDate: data.loggedLocalDate.present
          ? data.loggedLocalDate.value
          : this.loggedLocalDate,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      actualQuantity: data.actualQuantity.present
          ? data.actualQuantity.value
          : this.actualQuantity,
      quantityUnit: data.quantityUnit.present
          ? data.quantityUnit.value
          : this.quantityUnit,
      actualDurationMinutes: data.actualDurationMinutes.present
          ? data.actualDurationMinutes.value
          : this.actualDurationMinutes,
      note: data.note.present ? data.note.value : this.note,
      supersedesLogId: data.supersedesLogId.present
          ? data.supersedesLogId.value
          : this.supersedesLogId,
      isCurrent: data.isCurrent.present ? data.isCurrent.value : this.isCurrent,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityLogRow(')
          ..write('id: $id, ')
          ..write('dailyTaskId: $dailyTaskId, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('loggedLocalDate: $loggedLocalDate, ')
          ..write('eventType: $eventType, ')
          ..write('actualQuantity: $actualQuantity, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('actualDurationMinutes: $actualDurationMinutes, ')
          ..write('note: $note, ')
          ..write('supersedesLogId: $supersedesLogId, ')
          ..write('isCurrent: $isCurrent, ')
          ..write('timezone: $timezone, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dailyTaskId,
    sourceType,
    sourceId,
    loggedLocalDate,
    eventType,
    actualQuantity,
    quantityUnit,
    actualDurationMinutes,
    note,
    supersedesLogId,
    isCurrent,
    timezone,
    occurredAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityLogRow &&
          other.id == this.id &&
          other.dailyTaskId == this.dailyTaskId &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.loggedLocalDate == this.loggedLocalDate &&
          other.eventType == this.eventType &&
          other.actualQuantity == this.actualQuantity &&
          other.quantityUnit == this.quantityUnit &&
          other.actualDurationMinutes == this.actualDurationMinutes &&
          other.note == this.note &&
          other.supersedesLogId == this.supersedesLogId &&
          other.isCurrent == this.isCurrent &&
          other.timezone == this.timezone &&
          other.occurredAt == this.occurredAt &&
          other.createdAt == this.createdAt);
}

class ActivityLogsCompanion extends UpdateCompanion<ActivityLogRow> {
  final Value<String> id;
  final Value<String> dailyTaskId;
  final Value<String> sourceType;
  final Value<String> sourceId;
  final Value<String> loggedLocalDate;
  final Value<String> eventType;
  final Value<double?> actualQuantity;
  final Value<String?> quantityUnit;
  final Value<int?> actualDurationMinutes;
  final Value<String?> note;
  final Value<String?> supersedesLogId;
  final Value<int> isCurrent;
  final Value<String> timezone;
  final Value<int> occurredAt;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ActivityLogsCompanion({
    this.id = const Value.absent(),
    this.dailyTaskId = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.loggedLocalDate = const Value.absent(),
    this.eventType = const Value.absent(),
    this.actualQuantity = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.actualDurationMinutes = const Value.absent(),
    this.note = const Value.absent(),
    this.supersedesLogId = const Value.absent(),
    this.isCurrent = const Value.absent(),
    this.timezone = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivityLogsCompanion.insert({
    required String id,
    required String dailyTaskId,
    required String sourceType,
    required String sourceId,
    required String loggedLocalDate,
    required String eventType,
    this.actualQuantity = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.actualDurationMinutes = const Value.absent(),
    this.note = const Value.absent(),
    this.supersedesLogId = const Value.absent(),
    this.isCurrent = const Value.absent(),
    required String timezone,
    required int occurredAt,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dailyTaskId = Value(dailyTaskId),
       sourceType = Value(sourceType),
       sourceId = Value(sourceId),
       loggedLocalDate = Value(loggedLocalDate),
       eventType = Value(eventType),
       timezone = Value(timezone),
       occurredAt = Value(occurredAt),
       createdAt = Value(createdAt);
  static Insertable<ActivityLogRow> custom({
    Expression<String>? id,
    Expression<String>? dailyTaskId,
    Expression<String>? sourceType,
    Expression<String>? sourceId,
    Expression<String>? loggedLocalDate,
    Expression<String>? eventType,
    Expression<double>? actualQuantity,
    Expression<String>? quantityUnit,
    Expression<int>? actualDurationMinutes,
    Expression<String>? note,
    Expression<String>? supersedesLogId,
    Expression<int>? isCurrent,
    Expression<String>? timezone,
    Expression<int>? occurredAt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dailyTaskId != null) 'daily_task_id': dailyTaskId,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (loggedLocalDate != null) 'logged_local_date': loggedLocalDate,
      if (eventType != null) 'event_type': eventType,
      if (actualQuantity != null) 'actual_quantity': actualQuantity,
      if (quantityUnit != null) 'quantity_unit': quantityUnit,
      if (actualDurationMinutes != null)
        'actual_duration_minutes': actualDurationMinutes,
      if (note != null) 'note': note,
      if (supersedesLogId != null) 'supersedes_log_id': supersedesLogId,
      if (isCurrent != null) 'is_current': isCurrent,
      if (timezone != null) 'timezone': timezone,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivityLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? dailyTaskId,
    Value<String>? sourceType,
    Value<String>? sourceId,
    Value<String>? loggedLocalDate,
    Value<String>? eventType,
    Value<double?>? actualQuantity,
    Value<String?>? quantityUnit,
    Value<int?>? actualDurationMinutes,
    Value<String?>? note,
    Value<String?>? supersedesLogId,
    Value<int>? isCurrent,
    Value<String>? timezone,
    Value<int>? occurredAt,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return ActivityLogsCompanion(
      id: id ?? this.id,
      dailyTaskId: dailyTaskId ?? this.dailyTaskId,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      loggedLocalDate: loggedLocalDate ?? this.loggedLocalDate,
      eventType: eventType ?? this.eventType,
      actualQuantity: actualQuantity ?? this.actualQuantity,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      actualDurationMinutes:
          actualDurationMinutes ?? this.actualDurationMinutes,
      note: note ?? this.note,
      supersedesLogId: supersedesLogId ?? this.supersedesLogId,
      isCurrent: isCurrent ?? this.isCurrent,
      timezone: timezone ?? this.timezone,
      occurredAt: occurredAt ?? this.occurredAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dailyTaskId.present) {
      map['daily_task_id'] = Variable<String>(dailyTaskId.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (loggedLocalDate.present) {
      map['logged_local_date'] = Variable<String>(loggedLocalDate.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (actualQuantity.present) {
      map['actual_quantity'] = Variable<double>(actualQuantity.value);
    }
    if (quantityUnit.present) {
      map['quantity_unit'] = Variable<String>(quantityUnit.value);
    }
    if (actualDurationMinutes.present) {
      map['actual_duration_minutes'] = Variable<int>(
        actualDurationMinutes.value,
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (supersedesLogId.present) {
      map['supersedes_log_id'] = Variable<String>(supersedesLogId.value);
    }
    if (isCurrent.present) {
      map['is_current'] = Variable<int>(isCurrent.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityLogsCompanion(')
          ..write('id: $id, ')
          ..write('dailyTaskId: $dailyTaskId, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('loggedLocalDate: $loggedLocalDate, ')
          ..write('eventType: $eventType, ')
          ..write('actualQuantity: $actualQuantity, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('actualDurationMinutes: $actualDurationMinutes, ')
          ..write('note: $note, ')
          ..write('supersedesLogId: $supersedesLogId, ')
          ..write('isCurrent: $isCurrent, ')
          ..write('timezone: $timezone, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HabitsTable extends Habits with TableInfo<$HabitsTable, HabitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _preArchiveStatusMeta = const VerificationMeta(
    'preArchiveStatus',
  );
  @override
  late final GeneratedColumn<String> preArchiveStatus = GeneratedColumn<String>(
    'pre_archive_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetQuantityMeta = const VerificationMeta(
    'targetQuantity',
  );
  @override
  late final GeneratedColumn<double> targetQuantity = GeneratedColumn<double>(
    'target_quantity',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityUnitMeta = const VerificationMeta(
    'quantityUnit',
  );
  @override
  late final GeneratedColumn<String> quantityUnit = GeneratedColumn<String>(
    'quantity_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recurrenceTypeMeta = const VerificationMeta(
    'recurrenceType',
  );
  @override
  late final GeneratedColumn<String> recurrenceType = GeneratedColumn<String>(
    'recurrence_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedDaysMaskMeta = const VerificationMeta(
    'selectedDaysMask',
  );
  @override
  late final GeneratedColumn<int> selectedDaysMask = GeneratedColumn<int>(
    'selected_days_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalAnchorDateMeta =
      const VerificationMeta('intervalAnchorDate');
  @override
  late final GeneratedColumn<String> intervalAnchorDate =
      GeneratedColumn<String>(
        'interval_anchor_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _preferredTimeMinutesMeta =
      const VerificationMeta('preferredTimeMinutes');
  @override
  late final GeneratedColumn<int> preferredTimeMinutes = GeneratedColumn<int>(
    'preferred_time_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expectedDurationMinutesMeta =
      const VerificationMeta('expectedDurationMinutes');
  @override
  late final GeneratedColumn<int> expectedDurationMinutes =
      GeneratedColumn<int>(
        'expected_duration_minutes',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _remindersEnabledMeta = const VerificationMeta(
    'remindersEnabled',
  );
  @override
  late final GeneratedColumn<int> remindersEnabled = GeneratedColumn<int>(
    'reminders_enabled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _reminderDaysMaskMeta = const VerificationMeta(
    'reminderDaysMask',
  );
  @override
  late final GeneratedColumn<int> reminderDaysMask = GeneratedColumn<int>(
    'reminder_days_mask',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderOffsetMinutesMeta =
      const VerificationMeta('reminderOffsetMinutes');
  @override
  late final GeneratedColumn<int> reminderOffsetMinutes = GeneratedColumn<int>(
    'reminder_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedLocalDateMeta = const VerificationMeta(
    'archivedLocalDate',
  );
  @override
  late final GeneratedColumn<String> archivedLocalDate =
      GeneratedColumn<String>(
        'archived_local_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    title,
    description,
    category,
    status,
    preArchiveStatus,
    targetQuantity,
    quantityUnit,
    startDate,
    recurrenceType,
    selectedDaysMask,
    intervalDays,
    intervalAnchorDate,
    preferredTimeMinutes,
    expectedDurationMinutes,
    remindersEnabled,
    reminderDaysMask,
    reminderOffsetMinutes,
    timezone,
    createdAt,
    updatedAt,
    archivedAt,
    archivedLocalDate,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habits';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('pre_archive_status')) {
      context.handle(
        _preArchiveStatusMeta,
        preArchiveStatus.isAcceptableOrUnknown(
          data['pre_archive_status']!,
          _preArchiveStatusMeta,
        ),
      );
    }
    if (data.containsKey('target_quantity')) {
      context.handle(
        _targetQuantityMeta,
        targetQuantity.isAcceptableOrUnknown(
          data['target_quantity']!,
          _targetQuantityMeta,
        ),
      );
    }
    if (data.containsKey('quantity_unit')) {
      context.handle(
        _quantityUnitMeta,
        quantityUnit.isAcceptableOrUnknown(
          data['quantity_unit']!,
          _quantityUnitMeta,
        ),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('recurrence_type')) {
      context.handle(
        _recurrenceTypeMeta,
        recurrenceType.isAcceptableOrUnknown(
          data['recurrence_type']!,
          _recurrenceTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recurrenceTypeMeta);
    }
    if (data.containsKey('selected_days_mask')) {
      context.handle(
        _selectedDaysMaskMeta,
        selectedDaysMask.isAcceptableOrUnknown(
          data['selected_days_mask']!,
          _selectedDaysMaskMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_selectedDaysMaskMeta);
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('interval_anchor_date')) {
      context.handle(
        _intervalAnchorDateMeta,
        intervalAnchorDate.isAcceptableOrUnknown(
          data['interval_anchor_date']!,
          _intervalAnchorDateMeta,
        ),
      );
    }
    if (data.containsKey('preferred_time_minutes')) {
      context.handle(
        _preferredTimeMinutesMeta,
        preferredTimeMinutes.isAcceptableOrUnknown(
          data['preferred_time_minutes']!,
          _preferredTimeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('expected_duration_minutes')) {
      context.handle(
        _expectedDurationMinutesMeta,
        expectedDurationMinutes.isAcceptableOrUnknown(
          data['expected_duration_minutes']!,
          _expectedDurationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('reminders_enabled')) {
      context.handle(
        _remindersEnabledMeta,
        remindersEnabled.isAcceptableOrUnknown(
          data['reminders_enabled']!,
          _remindersEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reminder_days_mask')) {
      context.handle(
        _reminderDaysMaskMeta,
        reminderDaysMask.isAcceptableOrUnknown(
          data['reminder_days_mask']!,
          _reminderDaysMaskMeta,
        ),
      );
    }
    if (data.containsKey('reminder_offset_minutes')) {
      context.handle(
        _reminderOffsetMinutesMeta,
        reminderOffsetMinutes.isAcceptableOrUnknown(
          data['reminder_offset_minutes']!,
          _reminderOffsetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('archived_local_date')) {
      context.handle(
        _archivedLocalDateMeta,
        archivedLocalDate.isAcceptableOrUnknown(
          data['archived_local_date']!,
          _archivedLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HabitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      preArchiveStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pre_archive_status'],
      ),
      targetQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_quantity'],
      ),
      quantityUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity_unit'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      recurrenceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence_type'],
      )!,
      selectedDaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}selected_days_mask'],
      )!,
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      ),
      intervalAnchorDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interval_anchor_date'],
      ),
      preferredTimeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preferred_time_minutes'],
      ),
      expectedDurationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_duration_minutes'],
      ),
      remindersEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminders_enabled'],
      )!,
      reminderDaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_days_mask'],
      ),
      reminderOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_offset_minutes'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at'],
      ),
      archivedLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_local_date'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $HabitsTable createAlias(String alias) {
    return $HabitsTable(attachedDatabase, alias);
  }
}

class HabitRow extends DataClass implements Insertable<HabitRow> {
  final String id;
  final String? ownerId;
  final String title;
  final String? description;
  final String category;
  final String status;
  final String? preArchiveStatus;
  final double? targetQuantity;
  final String? quantityUnit;
  final String startDate;
  final String recurrenceType;
  final int selectedDaysMask;
  final int? intervalDays;
  final String? intervalAnchorDate;
  final int? preferredTimeMinutes;
  final int? expectedDurationMinutes;
  final int remindersEnabled;
  final int? reminderDaysMask;
  final int reminderOffsetMinutes;
  final String timezone;
  final int createdAt;
  final int updatedAt;
  final int? archivedAt;
  final String? archivedLocalDate;
  final int? deletedAt;
  const HabitRow({
    required this.id,
    this.ownerId,
    required this.title,
    this.description,
    required this.category,
    required this.status,
    this.preArchiveStatus,
    this.targetQuantity,
    this.quantityUnit,
    required this.startDate,
    required this.recurrenceType,
    required this.selectedDaysMask,
    this.intervalDays,
    this.intervalAnchorDate,
    this.preferredTimeMinutes,
    this.expectedDurationMinutes,
    required this.remindersEnabled,
    this.reminderDaysMask,
    required this.reminderOffsetMinutes,
    required this.timezone,
    required this.createdAt,
    required this.updatedAt,
    this.archivedAt,
    this.archivedLocalDate,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['category'] = Variable<String>(category);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || preArchiveStatus != null) {
      map['pre_archive_status'] = Variable<String>(preArchiveStatus);
    }
    if (!nullToAbsent || targetQuantity != null) {
      map['target_quantity'] = Variable<double>(targetQuantity);
    }
    if (!nullToAbsent || quantityUnit != null) {
      map['quantity_unit'] = Variable<String>(quantityUnit);
    }
    map['start_date'] = Variable<String>(startDate);
    map['recurrence_type'] = Variable<String>(recurrenceType);
    map['selected_days_mask'] = Variable<int>(selectedDaysMask);
    if (!nullToAbsent || intervalDays != null) {
      map['interval_days'] = Variable<int>(intervalDays);
    }
    if (!nullToAbsent || intervalAnchorDate != null) {
      map['interval_anchor_date'] = Variable<String>(intervalAnchorDate);
    }
    if (!nullToAbsent || preferredTimeMinutes != null) {
      map['preferred_time_minutes'] = Variable<int>(preferredTimeMinutes);
    }
    if (!nullToAbsent || expectedDurationMinutes != null) {
      map['expected_duration_minutes'] = Variable<int>(expectedDurationMinutes);
    }
    map['reminders_enabled'] = Variable<int>(remindersEnabled);
    if (!nullToAbsent || reminderDaysMask != null) {
      map['reminder_days_mask'] = Variable<int>(reminderDaysMask);
    }
    map['reminder_offset_minutes'] = Variable<int>(reminderOffsetMinutes);
    map['timezone'] = Variable<String>(timezone);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
    }
    if (!nullToAbsent || archivedLocalDate != null) {
      map['archived_local_date'] = Variable<String>(archivedLocalDate);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  HabitsCompanion toCompanion(bool nullToAbsent) {
    return HabitsCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      category: Value(category),
      status: Value(status),
      preArchiveStatus: preArchiveStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(preArchiveStatus),
      targetQuantity: targetQuantity == null && nullToAbsent
          ? const Value.absent()
          : Value(targetQuantity),
      quantityUnit: quantityUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityUnit),
      startDate: Value(startDate),
      recurrenceType: Value(recurrenceType),
      selectedDaysMask: Value(selectedDaysMask),
      intervalDays: intervalDays == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalDays),
      intervalAnchorDate: intervalAnchorDate == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalAnchorDate),
      preferredTimeMinutes: preferredTimeMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredTimeMinutes),
      expectedDurationMinutes: expectedDurationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedDurationMinutes),
      remindersEnabled: Value(remindersEnabled),
      reminderDaysMask: reminderDaysMask == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderDaysMask),
      reminderOffsetMinutes: Value(reminderOffsetMinutes),
      timezone: Value(timezone),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      archivedLocalDate: archivedLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedLocalDate),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory HabitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      category: serializer.fromJson<String>(json['category']),
      status: serializer.fromJson<String>(json['status']),
      preArchiveStatus: serializer.fromJson<String?>(json['preArchiveStatus']),
      targetQuantity: serializer.fromJson<double?>(json['targetQuantity']),
      quantityUnit: serializer.fromJson<String?>(json['quantityUnit']),
      startDate: serializer.fromJson<String>(json['startDate']),
      recurrenceType: serializer.fromJson<String>(json['recurrenceType']),
      selectedDaysMask: serializer.fromJson<int>(json['selectedDaysMask']),
      intervalDays: serializer.fromJson<int?>(json['intervalDays']),
      intervalAnchorDate: serializer.fromJson<String?>(
        json['intervalAnchorDate'],
      ),
      preferredTimeMinutes: serializer.fromJson<int?>(
        json['preferredTimeMinutes'],
      ),
      expectedDurationMinutes: serializer.fromJson<int?>(
        json['expectedDurationMinutes'],
      ),
      remindersEnabled: serializer.fromJson<int>(json['remindersEnabled']),
      reminderDaysMask: serializer.fromJson<int?>(json['reminderDaysMask']),
      reminderOffsetMinutes: serializer.fromJson<int>(
        json['reminderOffsetMinutes'],
      ),
      timezone: serializer.fromJson<String>(json['timezone']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      archivedAt: serializer.fromJson<int?>(json['archivedAt']),
      archivedLocalDate: serializer.fromJson<String?>(
        json['archivedLocalDate'],
      ),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String?>(ownerId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'category': serializer.toJson<String>(category),
      'status': serializer.toJson<String>(status),
      'preArchiveStatus': serializer.toJson<String?>(preArchiveStatus),
      'targetQuantity': serializer.toJson<double?>(targetQuantity),
      'quantityUnit': serializer.toJson<String?>(quantityUnit),
      'startDate': serializer.toJson<String>(startDate),
      'recurrenceType': serializer.toJson<String>(recurrenceType),
      'selectedDaysMask': serializer.toJson<int>(selectedDaysMask),
      'intervalDays': serializer.toJson<int?>(intervalDays),
      'intervalAnchorDate': serializer.toJson<String?>(intervalAnchorDate),
      'preferredTimeMinutes': serializer.toJson<int?>(preferredTimeMinutes),
      'expectedDurationMinutes': serializer.toJson<int?>(
        expectedDurationMinutes,
      ),
      'remindersEnabled': serializer.toJson<int>(remindersEnabled),
      'reminderDaysMask': serializer.toJson<int?>(reminderDaysMask),
      'reminderOffsetMinutes': serializer.toJson<int>(reminderOffsetMinutes),
      'timezone': serializer.toJson<String>(timezone),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'archivedAt': serializer.toJson<int?>(archivedAt),
      'archivedLocalDate': serializer.toJson<String?>(archivedLocalDate),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  HabitRow copyWith({
    String? id,
    Value<String?> ownerId = const Value.absent(),
    String? title,
    Value<String?> description = const Value.absent(),
    String? category,
    String? status,
    Value<String?> preArchiveStatus = const Value.absent(),
    Value<double?> targetQuantity = const Value.absent(),
    Value<String?> quantityUnit = const Value.absent(),
    String? startDate,
    String? recurrenceType,
    int? selectedDaysMask,
    Value<int?> intervalDays = const Value.absent(),
    Value<String?> intervalAnchorDate = const Value.absent(),
    Value<int?> preferredTimeMinutes = const Value.absent(),
    Value<int?> expectedDurationMinutes = const Value.absent(),
    int? remindersEnabled,
    Value<int?> reminderDaysMask = const Value.absent(),
    int? reminderOffsetMinutes,
    String? timezone,
    int? createdAt,
    int? updatedAt,
    Value<int?> archivedAt = const Value.absent(),
    Value<String?> archivedLocalDate = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
  }) => HabitRow(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    category: category ?? this.category,
    status: status ?? this.status,
    preArchiveStatus: preArchiveStatus.present
        ? preArchiveStatus.value
        : this.preArchiveStatus,
    targetQuantity: targetQuantity.present
        ? targetQuantity.value
        : this.targetQuantity,
    quantityUnit: quantityUnit.present ? quantityUnit.value : this.quantityUnit,
    startDate: startDate ?? this.startDate,
    recurrenceType: recurrenceType ?? this.recurrenceType,
    selectedDaysMask: selectedDaysMask ?? this.selectedDaysMask,
    intervalDays: intervalDays.present ? intervalDays.value : this.intervalDays,
    intervalAnchorDate: intervalAnchorDate.present
        ? intervalAnchorDate.value
        : this.intervalAnchorDate,
    preferredTimeMinutes: preferredTimeMinutes.present
        ? preferredTimeMinutes.value
        : this.preferredTimeMinutes,
    expectedDurationMinutes: expectedDurationMinutes.present
        ? expectedDurationMinutes.value
        : this.expectedDurationMinutes,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    reminderDaysMask: reminderDaysMask.present
        ? reminderDaysMask.value
        : this.reminderDaysMask,
    reminderOffsetMinutes: reminderOffsetMinutes ?? this.reminderOffsetMinutes,
    timezone: timezone ?? this.timezone,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    archivedLocalDate: archivedLocalDate.present
        ? archivedLocalDate.value
        : this.archivedLocalDate,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  HabitRow copyWithCompanion(HabitsCompanion data) {
    return HabitRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      status: data.status.present ? data.status.value : this.status,
      preArchiveStatus: data.preArchiveStatus.present
          ? data.preArchiveStatus.value
          : this.preArchiveStatus,
      targetQuantity: data.targetQuantity.present
          ? data.targetQuantity.value
          : this.targetQuantity,
      quantityUnit: data.quantityUnit.present
          ? data.quantityUnit.value
          : this.quantityUnit,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      recurrenceType: data.recurrenceType.present
          ? data.recurrenceType.value
          : this.recurrenceType,
      selectedDaysMask: data.selectedDaysMask.present
          ? data.selectedDaysMask.value
          : this.selectedDaysMask,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      intervalAnchorDate: data.intervalAnchorDate.present
          ? data.intervalAnchorDate.value
          : this.intervalAnchorDate,
      preferredTimeMinutes: data.preferredTimeMinutes.present
          ? data.preferredTimeMinutes.value
          : this.preferredTimeMinutes,
      expectedDurationMinutes: data.expectedDurationMinutes.present
          ? data.expectedDurationMinutes.value
          : this.expectedDurationMinutes,
      remindersEnabled: data.remindersEnabled.present
          ? data.remindersEnabled.value
          : this.remindersEnabled,
      reminderDaysMask: data.reminderDaysMask.present
          ? data.reminderDaysMask.value
          : this.reminderDaysMask,
      reminderOffsetMinutes: data.reminderOffsetMinutes.present
          ? data.reminderOffsetMinutes.value
          : this.reminderOffsetMinutes,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      archivedLocalDate: data.archivedLocalDate.present
          ? data.archivedLocalDate.value
          : this.archivedLocalDate,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('status: $status, ')
          ..write('preArchiveStatus: $preArchiveStatus, ')
          ..write('targetQuantity: $targetQuantity, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('startDate: $startDate, ')
          ..write('recurrenceType: $recurrenceType, ')
          ..write('selectedDaysMask: $selectedDaysMask, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('intervalAnchorDate: $intervalAnchorDate, ')
          ..write('preferredTimeMinutes: $preferredTimeMinutes, ')
          ..write('expectedDurationMinutes: $expectedDurationMinutes, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('reminderDaysMask: $reminderDaysMask, ')
          ..write('reminderOffsetMinutes: $reminderOffsetMinutes, ')
          ..write('timezone: $timezone, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('archivedLocalDate: $archivedLocalDate, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ownerId,
    title,
    description,
    category,
    status,
    preArchiveStatus,
    targetQuantity,
    quantityUnit,
    startDate,
    recurrenceType,
    selectedDaysMask,
    intervalDays,
    intervalAnchorDate,
    preferredTimeMinutes,
    expectedDurationMinutes,
    remindersEnabled,
    reminderDaysMask,
    reminderOffsetMinutes,
    timezone,
    createdAt,
    updatedAt,
    archivedAt,
    archivedLocalDate,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.title == this.title &&
          other.description == this.description &&
          other.category == this.category &&
          other.status == this.status &&
          other.preArchiveStatus == this.preArchiveStatus &&
          other.targetQuantity == this.targetQuantity &&
          other.quantityUnit == this.quantityUnit &&
          other.startDate == this.startDate &&
          other.recurrenceType == this.recurrenceType &&
          other.selectedDaysMask == this.selectedDaysMask &&
          other.intervalDays == this.intervalDays &&
          other.intervalAnchorDate == this.intervalAnchorDate &&
          other.preferredTimeMinutes == this.preferredTimeMinutes &&
          other.expectedDurationMinutes == this.expectedDurationMinutes &&
          other.remindersEnabled == this.remindersEnabled &&
          other.reminderDaysMask == this.reminderDaysMask &&
          other.reminderOffsetMinutes == this.reminderOffsetMinutes &&
          other.timezone == this.timezone &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.archivedAt == this.archivedAt &&
          other.archivedLocalDate == this.archivedLocalDate &&
          other.deletedAt == this.deletedAt);
}

class HabitsCompanion extends UpdateCompanion<HabitRow> {
  final Value<String> id;
  final Value<String?> ownerId;
  final Value<String> title;
  final Value<String?> description;
  final Value<String> category;
  final Value<String> status;
  final Value<String?> preArchiveStatus;
  final Value<double?> targetQuantity;
  final Value<String?> quantityUnit;
  final Value<String> startDate;
  final Value<String> recurrenceType;
  final Value<int> selectedDaysMask;
  final Value<int?> intervalDays;
  final Value<String?> intervalAnchorDate;
  final Value<int?> preferredTimeMinutes;
  final Value<int?> expectedDurationMinutes;
  final Value<int> remindersEnabled;
  final Value<int?> reminderDaysMask;
  final Value<int> reminderOffsetMinutes;
  final Value<String> timezone;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> archivedAt;
  final Value<String?> archivedLocalDate;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const HabitsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.status = const Value.absent(),
    this.preArchiveStatus = const Value.absent(),
    this.targetQuantity = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.startDate = const Value.absent(),
    this.recurrenceType = const Value.absent(),
    this.selectedDaysMask = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.intervalAnchorDate = const Value.absent(),
    this.preferredTimeMinutes = const Value.absent(),
    this.expectedDurationMinutes = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.reminderDaysMask = const Value.absent(),
    this.reminderOffsetMinutes = const Value.absent(),
    this.timezone = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.archivedLocalDate = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitsCompanion.insert({
    required String id,
    this.ownerId = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    required String category,
    required String status,
    this.preArchiveStatus = const Value.absent(),
    this.targetQuantity = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    required String startDate,
    required String recurrenceType,
    required int selectedDaysMask,
    this.intervalDays = const Value.absent(),
    this.intervalAnchorDate = const Value.absent(),
    this.preferredTimeMinutes = const Value.absent(),
    this.expectedDurationMinutes = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.reminderDaysMask = const Value.absent(),
    this.reminderOffsetMinutes = const Value.absent(),
    required String timezone,
    required int createdAt,
    required int updatedAt,
    this.archivedAt = const Value.absent(),
    this.archivedLocalDate = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       category = Value(category),
       status = Value(status),
       startDate = Value(startDate),
       recurrenceType = Value(recurrenceType),
       selectedDaysMask = Value(selectedDaysMask),
       timezone = Value(timezone),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<HabitRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? category,
    Expression<String>? status,
    Expression<String>? preArchiveStatus,
    Expression<double>? targetQuantity,
    Expression<String>? quantityUnit,
    Expression<String>? startDate,
    Expression<String>? recurrenceType,
    Expression<int>? selectedDaysMask,
    Expression<int>? intervalDays,
    Expression<String>? intervalAnchorDate,
    Expression<int>? preferredTimeMinutes,
    Expression<int>? expectedDurationMinutes,
    Expression<int>? remindersEnabled,
    Expression<int>? reminderDaysMask,
    Expression<int>? reminderOffsetMinutes,
    Expression<String>? timezone,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? archivedAt,
    Expression<String>? archivedLocalDate,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (status != null) 'status': status,
      if (preArchiveStatus != null) 'pre_archive_status': preArchiveStatus,
      if (targetQuantity != null) 'target_quantity': targetQuantity,
      if (quantityUnit != null) 'quantity_unit': quantityUnit,
      if (startDate != null) 'start_date': startDate,
      if (recurrenceType != null) 'recurrence_type': recurrenceType,
      if (selectedDaysMask != null) 'selected_days_mask': selectedDaysMask,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (intervalAnchorDate != null)
        'interval_anchor_date': intervalAnchorDate,
      if (preferredTimeMinutes != null)
        'preferred_time_minutes': preferredTimeMinutes,
      if (expectedDurationMinutes != null)
        'expected_duration_minutes': expectedDurationMinutes,
      if (remindersEnabled != null) 'reminders_enabled': remindersEnabled,
      if (reminderDaysMask != null) 'reminder_days_mask': reminderDaysMask,
      if (reminderOffsetMinutes != null)
        'reminder_offset_minutes': reminderOffsetMinutes,
      if (timezone != null) 'timezone': timezone,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (archivedLocalDate != null) 'archived_local_date': archivedLocalDate,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitsCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerId,
    Value<String>? title,
    Value<String?>? description,
    Value<String>? category,
    Value<String>? status,
    Value<String?>? preArchiveStatus,
    Value<double?>? targetQuantity,
    Value<String?>? quantityUnit,
    Value<String>? startDate,
    Value<String>? recurrenceType,
    Value<int>? selectedDaysMask,
    Value<int?>? intervalDays,
    Value<String?>? intervalAnchorDate,
    Value<int?>? preferredTimeMinutes,
    Value<int?>? expectedDurationMinutes,
    Value<int>? remindersEnabled,
    Value<int?>? reminderDaysMask,
    Value<int>? reminderOffsetMinutes,
    Value<String>? timezone,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? archivedAt,
    Value<String?>? archivedLocalDate,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return HabitsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      preArchiveStatus: preArchiveStatus ?? this.preArchiveStatus,
      targetQuantity: targetQuantity ?? this.targetQuantity,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      startDate: startDate ?? this.startDate,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      selectedDaysMask: selectedDaysMask ?? this.selectedDaysMask,
      intervalDays: intervalDays ?? this.intervalDays,
      intervalAnchorDate: intervalAnchorDate ?? this.intervalAnchorDate,
      preferredTimeMinutes: preferredTimeMinutes ?? this.preferredTimeMinutes,
      expectedDurationMinutes:
          expectedDurationMinutes ?? this.expectedDurationMinutes,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderDaysMask: reminderDaysMask ?? this.reminderDaysMask,
      reminderOffsetMinutes:
          reminderOffsetMinutes ?? this.reminderOffsetMinutes,
      timezone: timezone ?? this.timezone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      archivedAt: archivedAt ?? this.archivedAt,
      archivedLocalDate: archivedLocalDate ?? this.archivedLocalDate,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (preArchiveStatus.present) {
      map['pre_archive_status'] = Variable<String>(preArchiveStatus.value);
    }
    if (targetQuantity.present) {
      map['target_quantity'] = Variable<double>(targetQuantity.value);
    }
    if (quantityUnit.present) {
      map['quantity_unit'] = Variable<String>(quantityUnit.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (recurrenceType.present) {
      map['recurrence_type'] = Variable<String>(recurrenceType.value);
    }
    if (selectedDaysMask.present) {
      map['selected_days_mask'] = Variable<int>(selectedDaysMask.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (intervalAnchorDate.present) {
      map['interval_anchor_date'] = Variable<String>(intervalAnchorDate.value);
    }
    if (preferredTimeMinutes.present) {
      map['preferred_time_minutes'] = Variable<int>(preferredTimeMinutes.value);
    }
    if (expectedDurationMinutes.present) {
      map['expected_duration_minutes'] = Variable<int>(
        expectedDurationMinutes.value,
      );
    }
    if (remindersEnabled.present) {
      map['reminders_enabled'] = Variable<int>(remindersEnabled.value);
    }
    if (reminderDaysMask.present) {
      map['reminder_days_mask'] = Variable<int>(reminderDaysMask.value);
    }
    if (reminderOffsetMinutes.present) {
      map['reminder_offset_minutes'] = Variable<int>(
        reminderOffsetMinutes.value,
      );
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
    }
    if (archivedLocalDate.present) {
      map['archived_local_date'] = Variable<String>(archivedLocalDate.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('status: $status, ')
          ..write('preArchiveStatus: $preArchiveStatus, ')
          ..write('targetQuantity: $targetQuantity, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('startDate: $startDate, ')
          ..write('recurrenceType: $recurrenceType, ')
          ..write('selectedDaysMask: $selectedDaysMask, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('intervalAnchorDate: $intervalAnchorDate, ')
          ..write('preferredTimeMinutes: $preferredTimeMinutes, ')
          ..write('expectedDurationMinutes: $expectedDurationMinutes, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('reminderDaysMask: $reminderDaysMask, ')
          ..write('reminderOffsetMinutes: $reminderOffsetMinutes, ')
          ..write('timezone: $timezone, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('archivedLocalDate: $archivedLocalDate, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HabitPauseHistoryTable extends HabitPauseHistory
    with TableInfo<$HabitPauseHistoryTable, HabitPauseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitPauseHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<String> habitId = GeneratedColumn<String>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES habits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<int> pausedAt = GeneratedColumn<int>(
    'paused_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pausedLocalDateMeta = const VerificationMeta(
    'pausedLocalDate',
  );
  @override
  late final GeneratedColumn<String> pausedLocalDate = GeneratedColumn<String>(
    'paused_local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resumedAtMeta = const VerificationMeta(
    'resumedAt',
  );
  @override
  late final GeneratedColumn<int> resumedAt = GeneratedColumn<int>(
    'resumed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resumedLocalDateMeta = const VerificationMeta(
    'resumedLocalDate',
  );
  @override
  late final GeneratedColumn<String> resumedLocalDate = GeneratedColumn<String>(
    'resumed_local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    habitId,
    pausedAt,
    pausedLocalDate,
    resumedAt,
    resumedLocalDate,
    reason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_pause_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitPauseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_pausedAtMeta);
    }
    if (data.containsKey('paused_local_date')) {
      context.handle(
        _pausedLocalDateMeta,
        pausedLocalDate.isAcceptableOrUnknown(
          data['paused_local_date']!,
          _pausedLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pausedLocalDateMeta);
    }
    if (data.containsKey('resumed_at')) {
      context.handle(
        _resumedAtMeta,
        resumedAt.isAcceptableOrUnknown(data['resumed_at']!, _resumedAtMeta),
      );
    }
    if (data.containsKey('resumed_local_date')) {
      context.handle(
        _resumedLocalDateMeta,
        resumedLocalDate.isAcceptableOrUnknown(
          data['resumed_local_date']!,
          _resumedLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HabitPauseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitPauseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}habit_id'],
      )!,
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused_at'],
      )!,
      pausedLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paused_local_date'],
      )!,
      resumedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resumed_at'],
      ),
      resumedLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resumed_local_date'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
    );
  }

  @override
  $HabitPauseHistoryTable createAlias(String alias) {
    return $HabitPauseHistoryTable(attachedDatabase, alias);
  }
}

class HabitPauseRow extends DataClass implements Insertable<HabitPauseRow> {
  final String id;
  final String habitId;
  final int pausedAt;
  final String pausedLocalDate;
  final int? resumedAt;
  final String? resumedLocalDate;
  final String? reason;
  const HabitPauseRow({
    required this.id,
    required this.habitId,
    required this.pausedAt,
    required this.pausedLocalDate,
    this.resumedAt,
    this.resumedLocalDate,
    this.reason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['habit_id'] = Variable<String>(habitId);
    map['paused_at'] = Variable<int>(pausedAt);
    map['paused_local_date'] = Variable<String>(pausedLocalDate);
    if (!nullToAbsent || resumedAt != null) {
      map['resumed_at'] = Variable<int>(resumedAt);
    }
    if (!nullToAbsent || resumedLocalDate != null) {
      map['resumed_local_date'] = Variable<String>(resumedLocalDate);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    return map;
  }

  HabitPauseHistoryCompanion toCompanion(bool nullToAbsent) {
    return HabitPauseHistoryCompanion(
      id: Value(id),
      habitId: Value(habitId),
      pausedAt: Value(pausedAt),
      pausedLocalDate: Value(pausedLocalDate),
      resumedAt: resumedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resumedAt),
      resumedLocalDate: resumedLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(resumedLocalDate),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
    );
  }

  factory HabitPauseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitPauseRow(
      id: serializer.fromJson<String>(json['id']),
      habitId: serializer.fromJson<String>(json['habitId']),
      pausedAt: serializer.fromJson<int>(json['pausedAt']),
      pausedLocalDate: serializer.fromJson<String>(json['pausedLocalDate']),
      resumedAt: serializer.fromJson<int?>(json['resumedAt']),
      resumedLocalDate: serializer.fromJson<String?>(json['resumedLocalDate']),
      reason: serializer.fromJson<String?>(json['reason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'habitId': serializer.toJson<String>(habitId),
      'pausedAt': serializer.toJson<int>(pausedAt),
      'pausedLocalDate': serializer.toJson<String>(pausedLocalDate),
      'resumedAt': serializer.toJson<int?>(resumedAt),
      'resumedLocalDate': serializer.toJson<String?>(resumedLocalDate),
      'reason': serializer.toJson<String?>(reason),
    };
  }

  HabitPauseRow copyWith({
    String? id,
    String? habitId,
    int? pausedAt,
    String? pausedLocalDate,
    Value<int?> resumedAt = const Value.absent(),
    Value<String?> resumedLocalDate = const Value.absent(),
    Value<String?> reason = const Value.absent(),
  }) => HabitPauseRow(
    id: id ?? this.id,
    habitId: habitId ?? this.habitId,
    pausedAt: pausedAt ?? this.pausedAt,
    pausedLocalDate: pausedLocalDate ?? this.pausedLocalDate,
    resumedAt: resumedAt.present ? resumedAt.value : this.resumedAt,
    resumedLocalDate: resumedLocalDate.present
        ? resumedLocalDate.value
        : this.resumedLocalDate,
    reason: reason.present ? reason.value : this.reason,
  );
  HabitPauseRow copyWithCompanion(HabitPauseHistoryCompanion data) {
    return HabitPauseRow(
      id: data.id.present ? data.id.value : this.id,
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
      pausedLocalDate: data.pausedLocalDate.present
          ? data.pausedLocalDate.value
          : this.pausedLocalDate,
      resumedAt: data.resumedAt.present ? data.resumedAt.value : this.resumedAt,
      resumedLocalDate: data.resumedLocalDate.present
          ? data.resumedLocalDate.value
          : this.resumedLocalDate,
      reason: data.reason.present ? data.reason.value : this.reason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitPauseRow(')
          ..write('id: $id, ')
          ..write('habitId: $habitId, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pausedLocalDate: $pausedLocalDate, ')
          ..write('resumedAt: $resumedAt, ')
          ..write('resumedLocalDate: $resumedLocalDate, ')
          ..write('reason: $reason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    habitId,
    pausedAt,
    pausedLocalDate,
    resumedAt,
    resumedLocalDate,
    reason,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitPauseRow &&
          other.id == this.id &&
          other.habitId == this.habitId &&
          other.pausedAt == this.pausedAt &&
          other.pausedLocalDate == this.pausedLocalDate &&
          other.resumedAt == this.resumedAt &&
          other.resumedLocalDate == this.resumedLocalDate &&
          other.reason == this.reason);
}

class HabitPauseHistoryCompanion extends UpdateCompanion<HabitPauseRow> {
  final Value<String> id;
  final Value<String> habitId;
  final Value<int> pausedAt;
  final Value<String> pausedLocalDate;
  final Value<int?> resumedAt;
  final Value<String?> resumedLocalDate;
  final Value<String?> reason;
  final Value<int> rowid;
  const HabitPauseHistoryCompanion({
    this.id = const Value.absent(),
    this.habitId = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.pausedLocalDate = const Value.absent(),
    this.resumedAt = const Value.absent(),
    this.resumedLocalDate = const Value.absent(),
    this.reason = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitPauseHistoryCompanion.insert({
    required String id,
    required String habitId,
    required int pausedAt,
    required String pausedLocalDate,
    this.resumedAt = const Value.absent(),
    this.resumedLocalDate = const Value.absent(),
    this.reason = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       habitId = Value(habitId),
       pausedAt = Value(pausedAt),
       pausedLocalDate = Value(pausedLocalDate);
  static Insertable<HabitPauseRow> custom({
    Expression<String>? id,
    Expression<String>? habitId,
    Expression<int>? pausedAt,
    Expression<String>? pausedLocalDate,
    Expression<int>? resumedAt,
    Expression<String>? resumedLocalDate,
    Expression<String>? reason,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (habitId != null) 'habit_id': habitId,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (pausedLocalDate != null) 'paused_local_date': pausedLocalDate,
      if (resumedAt != null) 'resumed_at': resumedAt,
      if (resumedLocalDate != null) 'resumed_local_date': resumedLocalDate,
      if (reason != null) 'reason': reason,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitPauseHistoryCompanion copyWith({
    Value<String>? id,
    Value<String>? habitId,
    Value<int>? pausedAt,
    Value<String>? pausedLocalDate,
    Value<int?>? resumedAt,
    Value<String?>? resumedLocalDate,
    Value<String?>? reason,
    Value<int>? rowid,
  }) {
    return HabitPauseHistoryCompanion(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      pausedAt: pausedAt ?? this.pausedAt,
      pausedLocalDate: pausedLocalDate ?? this.pausedLocalDate,
      resumedAt: resumedAt ?? this.resumedAt,
      resumedLocalDate: resumedLocalDate ?? this.resumedLocalDate,
      reason: reason ?? this.reason,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (habitId.present) {
      map['habit_id'] = Variable<String>(habitId.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<int>(pausedAt.value);
    }
    if (pausedLocalDate.present) {
      map['paused_local_date'] = Variable<String>(pausedLocalDate.value);
    }
    if (resumedAt.present) {
      map['resumed_at'] = Variable<int>(resumedAt.value);
    }
    if (resumedLocalDate.present) {
      map['resumed_local_date'] = Variable<String>(resumedLocalDate.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitPauseHistoryCompanion(')
          ..write('id: $id, ')
          ..write('habitId: $habitId, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pausedLocalDate: $pausedLocalDate, ')
          ..write('resumedAt: $resumedAt, ')
          ..write('resumedLocalDate: $resumedLocalDate, ')
          ..write('reason: $reason, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ResolutionsTable resolutions = $ResolutionsTable(this);
  late final $ResolutionSchedulesTable resolutionSchedules =
      $ResolutionSchedulesTable(this);
  late final $ResolutionMilestonesTable resolutionMilestones =
      $ResolutionMilestonesTable(this);
  late final $ResolutionPauseHistoryTable resolutionPauseHistory =
      $ResolutionPauseHistoryTable(this);
  late final $ResolutionAuditEventsTable resolutionAuditEvents =
      $ResolutionAuditEventsTable(this);
  late final $TargetProgressLogsTable targetProgressLogs =
      $TargetProgressLogsTable(this);
  late final $DailyTasksTable dailyTasks = $DailyTasksTable(this);
  late final $ActivityLogsTable activityLogs = $ActivityLogsTable(this);
  late final $HabitsTable habits = $HabitsTable(this);
  late final $HabitPauseHistoryTable habitPauseHistory =
      $HabitPauseHistoryTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    resolutions,
    resolutionSchedules,
    resolutionMilestones,
    resolutionPauseHistory,
    resolutionAuditEvents,
    targetProgressLogs,
    dailyTasks,
    activityLogs,
    habits,
    habitPauseHistory,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'resolutions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('resolution_schedules', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'resolutions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('resolution_milestones', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'resolutions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('resolution_pause_history', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'resolutions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('resolution_audit_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'resolutions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('target_progress_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'daily_tasks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('activity_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'habits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('habit_pause_history', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ResolutionsTableCreateCompanionBuilder =
    ResolutionsCompanion Function({
      required String id,
      Value<String?> ownerId,
      required String title,
      Value<String?> description,
      Value<String?> motivation,
      Value<String?> category,
      Value<String> priority,
      required String status,
      Value<String?> preArchiveStatus,
      Value<String?> iconKey,
      Value<String?> accentKey,
      Value<String?> startDate,
      Value<String?> endDate,
      Value<String?> firstActivatedLocalDate,
      required String timezone,
      Value<double?> targetValue,
      Value<String?> targetUnit,
      Value<double> achievedValue,
      Value<int?> deadlineReminderDaysBefore,
      Value<String?> closureReason,
      required int createdAt,
      required int updatedAt,
      Value<int?> completedAt,
      Value<int?> closedAt,
      Value<int?> archivedAt,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$ResolutionsTableUpdateCompanionBuilder =
    ResolutionsCompanion Function({
      Value<String> id,
      Value<String?> ownerId,
      Value<String> title,
      Value<String?> description,
      Value<String?> motivation,
      Value<String?> category,
      Value<String> priority,
      Value<String> status,
      Value<String?> preArchiveStatus,
      Value<String?> iconKey,
      Value<String?> accentKey,
      Value<String?> startDate,
      Value<String?> endDate,
      Value<String?> firstActivatedLocalDate,
      Value<String> timezone,
      Value<double?> targetValue,
      Value<String?> targetUnit,
      Value<double> achievedValue,
      Value<int?> deadlineReminderDaysBefore,
      Value<String?> closureReason,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> completedAt,
      Value<int?> closedAt,
      Value<int?> archivedAt,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

final class $$ResolutionsTableReferences
    extends BaseReferences<_$AppDatabase, $ResolutionsTable, ResolutionRow> {
  $$ResolutionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $ResolutionSchedulesTable,
    List<ResolutionScheduleRow>
  >
  _resolutionSchedulesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.resolutionSchedules,
        aliasName: 'resolutions__id__resolution_schedules__resolution_id',
      );

  $$ResolutionSchedulesTableProcessedTableManager get resolutionSchedulesRefs {
    final manager = $$ResolutionSchedulesTableTableManager(
      $_db,
      $_db.resolutionSchedules,
    ).filter((f) => f.resolutionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _resolutionSchedulesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ResolutionMilestonesTable,
    List<ResolutionMilestoneRow>
  >
  _resolutionMilestonesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.resolutionMilestones,
        aliasName: 'resolutions__id__resolution_milestones__resolution_id',
      );

  $$ResolutionMilestonesTableProcessedTableManager
  get resolutionMilestonesRefs {
    final manager = $$ResolutionMilestonesTableTableManager(
      $_db,
      $_db.resolutionMilestones,
    ).filter((f) => f.resolutionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _resolutionMilestonesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ResolutionPauseHistoryTable,
    List<ResolutionPauseRow>
  >
  _resolutionPauseHistoryRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.resolutionPauseHistory,
        aliasName: 'resolutions__id__resolution_pause_history__resolution_id',
      );

  $$ResolutionPauseHistoryTableProcessedTableManager
  get resolutionPauseHistoryRefs {
    final manager = $$ResolutionPauseHistoryTableTableManager(
      $_db,
      $_db.resolutionPauseHistory,
    ).filter((f) => f.resolutionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _resolutionPauseHistoryRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ResolutionAuditEventsTable,
    List<ResolutionAuditEventRow>
  >
  _resolutionAuditEventsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.resolutionAuditEvents,
        aliasName: 'resolutions__id__resolution_audit_events__resolution_id',
      );

  $$ResolutionAuditEventsTableProcessedTableManager
  get resolutionAuditEventsRefs {
    final manager = $$ResolutionAuditEventsTableTableManager(
      $_db,
      $_db.resolutionAuditEvents,
    ).filter((f) => f.resolutionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _resolutionAuditEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $TargetProgressLogsTable,
    List<TargetProgressLogRow>
  >
  _targetProgressLogsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.targetProgressLogs,
        aliasName: 'resolutions__id__target_progress_logs__resolution_id',
      );

  $$TargetProgressLogsTableProcessedTableManager get targetProgressLogsRefs {
    final manager = $$TargetProgressLogsTableTableManager(
      $_db,
      $_db.targetProgressLogs,
    ).filter((f) => f.resolutionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _targetProgressLogsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ResolutionsTableFilterComposer
    extends Composer<_$AppDatabase, $ResolutionsTable> {
  $$ResolutionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivation => $composableBuilder(
    column: $table.motivation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preArchiveStatus => $composableBuilder(
    column: $table.preArchiveStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accentKey => $composableBuilder(
    column: $table.accentKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstActivatedLocalDate => $composableBuilder(
    column: $table.firstActivatedLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetUnit => $composableBuilder(
    column: $table.targetUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get achievedValue => $composableBuilder(
    column: $table.achievedValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deadlineReminderDaysBefore => $composableBuilder(
    column: $table.deadlineReminderDaysBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get closureReason => $composableBuilder(
    column: $table.closureReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> resolutionSchedulesRefs(
    Expression<bool> Function($$ResolutionSchedulesTableFilterComposer f) f,
  ) {
    final $$ResolutionSchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.resolutionSchedules,
      getReferencedColumn: (t) => t.resolutionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionSchedulesTableFilterComposer(
            $db: $db,
            $table: $db.resolutionSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> resolutionMilestonesRefs(
    Expression<bool> Function($$ResolutionMilestonesTableFilterComposer f) f,
  ) {
    final $$ResolutionMilestonesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.resolutionMilestones,
      getReferencedColumn: (t) => t.resolutionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionMilestonesTableFilterComposer(
            $db: $db,
            $table: $db.resolutionMilestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> resolutionPauseHistoryRefs(
    Expression<bool> Function($$ResolutionPauseHistoryTableFilterComposer f) f,
  ) {
    final $$ResolutionPauseHistoryTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.resolutionPauseHistory,
          getReferencedColumn: (t) => t.resolutionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ResolutionPauseHistoryTableFilterComposer(
                $db: $db,
                $table: $db.resolutionPauseHistory,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> resolutionAuditEventsRefs(
    Expression<bool> Function($$ResolutionAuditEventsTableFilterComposer f) f,
  ) {
    final $$ResolutionAuditEventsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.resolutionAuditEvents,
          getReferencedColumn: (t) => t.resolutionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ResolutionAuditEventsTableFilterComposer(
                $db: $db,
                $table: $db.resolutionAuditEvents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> targetProgressLogsRefs(
    Expression<bool> Function($$TargetProgressLogsTableFilterComposer f) f,
  ) {
    final $$TargetProgressLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.targetProgressLogs,
      getReferencedColumn: (t) => t.resolutionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TargetProgressLogsTableFilterComposer(
            $db: $db,
            $table: $db.targetProgressLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ResolutionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ResolutionsTable> {
  $$ResolutionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivation => $composableBuilder(
    column: $table.motivation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preArchiveStatus => $composableBuilder(
    column: $table.preArchiveStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accentKey => $composableBuilder(
    column: $table.accentKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstActivatedLocalDate => $composableBuilder(
    column: $table.firstActivatedLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetUnit => $composableBuilder(
    column: $table.targetUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get achievedValue => $composableBuilder(
    column: $table.achievedValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deadlineReminderDaysBefore => $composableBuilder(
    column: $table.deadlineReminderDaysBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get closureReason => $composableBuilder(
    column: $table.closureReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ResolutionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ResolutionsTable> {
  $$ResolutionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get motivation => $composableBuilder(
    column: $table.motivation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get preArchiveStatus => $composableBuilder(
    column: $table.preArchiveStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get accentKey =>
      $composableBuilder(column: $table.accentKey, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get firstActivatedLocalDate => $composableBuilder(
    column: $table.firstActivatedLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetUnit => $composableBuilder(
    column: $table.targetUnit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get achievedValue => $composableBuilder(
    column: $table.achievedValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deadlineReminderDaysBefore => $composableBuilder(
    column: $table.deadlineReminderDaysBefore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get closureReason => $composableBuilder(
    column: $table.closureReason,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumn<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> resolutionSchedulesRefs<T extends Object>(
    Expression<T> Function($$ResolutionSchedulesTableAnnotationComposer a) f,
  ) {
    final $$ResolutionSchedulesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.resolutionSchedules,
          getReferencedColumn: (t) => t.resolutionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ResolutionSchedulesTableAnnotationComposer(
                $db: $db,
                $table: $db.resolutionSchedules,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> resolutionMilestonesRefs<T extends Object>(
    Expression<T> Function($$ResolutionMilestonesTableAnnotationComposer a) f,
  ) {
    final $$ResolutionMilestonesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.resolutionMilestones,
          getReferencedColumn: (t) => t.resolutionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ResolutionMilestonesTableAnnotationComposer(
                $db: $db,
                $table: $db.resolutionMilestones,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> resolutionPauseHistoryRefs<T extends Object>(
    Expression<T> Function($$ResolutionPauseHistoryTableAnnotationComposer a) f,
  ) {
    final $$ResolutionPauseHistoryTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.resolutionPauseHistory,
          getReferencedColumn: (t) => t.resolutionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ResolutionPauseHistoryTableAnnotationComposer(
                $db: $db,
                $table: $db.resolutionPauseHistory,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> resolutionAuditEventsRefs<T extends Object>(
    Expression<T> Function($$ResolutionAuditEventsTableAnnotationComposer a) f,
  ) {
    final $$ResolutionAuditEventsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.resolutionAuditEvents,
          getReferencedColumn: (t) => t.resolutionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ResolutionAuditEventsTableAnnotationComposer(
                $db: $db,
                $table: $db.resolutionAuditEvents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> targetProgressLogsRefs<T extends Object>(
    Expression<T> Function($$TargetProgressLogsTableAnnotationComposer a) f,
  ) {
    final $$TargetProgressLogsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.targetProgressLogs,
          getReferencedColumn: (t) => t.resolutionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TargetProgressLogsTableAnnotationComposer(
                $db: $db,
                $table: $db.targetProgressLogs,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ResolutionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ResolutionsTable,
          ResolutionRow,
          $$ResolutionsTableFilterComposer,
          $$ResolutionsTableOrderingComposer,
          $$ResolutionsTableAnnotationComposer,
          $$ResolutionsTableCreateCompanionBuilder,
          $$ResolutionsTableUpdateCompanionBuilder,
          (ResolutionRow, $$ResolutionsTableReferences),
          ResolutionRow,
          PrefetchHooks Function({
            bool resolutionSchedulesRefs,
            bool resolutionMilestonesRefs,
            bool resolutionPauseHistoryRefs,
            bool resolutionAuditEventsRefs,
            bool targetProgressLogsRefs,
          })
        > {
  $$ResolutionsTableTableManager(_$AppDatabase db, $ResolutionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResolutionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ResolutionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ResolutionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> motivation = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> preArchiveStatus = const Value.absent(),
                Value<String?> iconKey = const Value.absent(),
                Value<String?> accentKey = const Value.absent(),
                Value<String?> startDate = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<String?> firstActivatedLocalDate = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<double?> targetValue = const Value.absent(),
                Value<String?> targetUnit = const Value.absent(),
                Value<double> achievedValue = const Value.absent(),
                Value<int?> deadlineReminderDaysBefore = const Value.absent(),
                Value<String?> closureReason = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int?> closedAt = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResolutionsCompanion(
                id: id,
                ownerId: ownerId,
                title: title,
                description: description,
                motivation: motivation,
                category: category,
                priority: priority,
                status: status,
                preArchiveStatus: preArchiveStatus,
                iconKey: iconKey,
                accentKey: accentKey,
                startDate: startDate,
                endDate: endDate,
                firstActivatedLocalDate: firstActivatedLocalDate,
                timezone: timezone,
                targetValue: targetValue,
                targetUnit: targetUnit,
                achievedValue: achievedValue,
                deadlineReminderDaysBefore: deadlineReminderDaysBefore,
                closureReason: closureReason,
                createdAt: createdAt,
                updatedAt: updatedAt,
                completedAt: completedAt,
                closedAt: closedAt,
                archivedAt: archivedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> ownerId = const Value.absent(),
                required String title,
                Value<String?> description = const Value.absent(),
                Value<String?> motivation = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String> priority = const Value.absent(),
                required String status,
                Value<String?> preArchiveStatus = const Value.absent(),
                Value<String?> iconKey = const Value.absent(),
                Value<String?> accentKey = const Value.absent(),
                Value<String?> startDate = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<String?> firstActivatedLocalDate = const Value.absent(),
                required String timezone,
                Value<double?> targetValue = const Value.absent(),
                Value<String?> targetUnit = const Value.absent(),
                Value<double> achievedValue = const Value.absent(),
                Value<int?> deadlineReminderDaysBefore = const Value.absent(),
                Value<String?> closureReason = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> completedAt = const Value.absent(),
                Value<int?> closedAt = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResolutionsCompanion.insert(
                id: id,
                ownerId: ownerId,
                title: title,
                description: description,
                motivation: motivation,
                category: category,
                priority: priority,
                status: status,
                preArchiveStatus: preArchiveStatus,
                iconKey: iconKey,
                accentKey: accentKey,
                startDate: startDate,
                endDate: endDate,
                firstActivatedLocalDate: firstActivatedLocalDate,
                timezone: timezone,
                targetValue: targetValue,
                targetUnit: targetUnit,
                achievedValue: achievedValue,
                deadlineReminderDaysBefore: deadlineReminderDaysBefore,
                closureReason: closureReason,
                createdAt: createdAt,
                updatedAt: updatedAt,
                completedAt: completedAt,
                closedAt: closedAt,
                archivedAt: archivedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ResolutionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                resolutionSchedulesRefs = false,
                resolutionMilestonesRefs = false,
                resolutionPauseHistoryRefs = false,
                resolutionAuditEventsRefs = false,
                targetProgressLogsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (resolutionSchedulesRefs) db.resolutionSchedules,
                    if (resolutionMilestonesRefs) db.resolutionMilestones,
                    if (resolutionPauseHistoryRefs) db.resolutionPauseHistory,
                    if (resolutionAuditEventsRefs) db.resolutionAuditEvents,
                    if (targetProgressLogsRefs) db.targetProgressLogs,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (resolutionSchedulesRefs)
                        await $_getPrefetchedData<
                          ResolutionRow,
                          $ResolutionsTable,
                          ResolutionScheduleRow
                        >(
                          currentTable: table,
                          referencedTable: $$ResolutionsTableReferences
                              ._resolutionSchedulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ResolutionsTableReferences(
                                db,
                                table,
                                p0,
                              ).resolutionSchedulesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.resolutionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (resolutionMilestonesRefs)
                        await $_getPrefetchedData<
                          ResolutionRow,
                          $ResolutionsTable,
                          ResolutionMilestoneRow
                        >(
                          currentTable: table,
                          referencedTable: $$ResolutionsTableReferences
                              ._resolutionMilestonesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ResolutionsTableReferences(
                                db,
                                table,
                                p0,
                              ).resolutionMilestonesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.resolutionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (resolutionPauseHistoryRefs)
                        await $_getPrefetchedData<
                          ResolutionRow,
                          $ResolutionsTable,
                          ResolutionPauseRow
                        >(
                          currentTable: table,
                          referencedTable: $$ResolutionsTableReferences
                              ._resolutionPauseHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ResolutionsTableReferences(
                                db,
                                table,
                                p0,
                              ).resolutionPauseHistoryRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.resolutionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (resolutionAuditEventsRefs)
                        await $_getPrefetchedData<
                          ResolutionRow,
                          $ResolutionsTable,
                          ResolutionAuditEventRow
                        >(
                          currentTable: table,
                          referencedTable: $$ResolutionsTableReferences
                              ._resolutionAuditEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ResolutionsTableReferences(
                                db,
                                table,
                                p0,
                              ).resolutionAuditEventsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.resolutionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (targetProgressLogsRefs)
                        await $_getPrefetchedData<
                          ResolutionRow,
                          $ResolutionsTable,
                          TargetProgressLogRow
                        >(
                          currentTable: table,
                          referencedTable: $$ResolutionsTableReferences
                              ._targetProgressLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ResolutionsTableReferences(
                                db,
                                table,
                                p0,
                              ).targetProgressLogsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.resolutionId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ResolutionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ResolutionsTable,
      ResolutionRow,
      $$ResolutionsTableFilterComposer,
      $$ResolutionsTableOrderingComposer,
      $$ResolutionsTableAnnotationComposer,
      $$ResolutionsTableCreateCompanionBuilder,
      $$ResolutionsTableUpdateCompanionBuilder,
      (ResolutionRow, $$ResolutionsTableReferences),
      ResolutionRow,
      PrefetchHooks Function({
        bool resolutionSchedulesRefs,
        bool resolutionMilestonesRefs,
        bool resolutionPauseHistoryRefs,
        bool resolutionAuditEventsRefs,
        bool targetProgressLogsRefs,
      })
    >;
typedef $$ResolutionSchedulesTableCreateCompanionBuilder =
    ResolutionSchedulesCompanion Function({
      required String id,
      required String resolutionId,
      required String recurrenceType,
      required int selectedDaysMask,
      Value<int?> intervalDays,
      Value<String?> intervalAnchorDate,
      Value<int?> weeklyTargetCount,
      Value<int?> preferredTimeMinutes,
      Value<int?> expectedDurationMinutes,
      Value<double?> dailyQuantity,
      Value<int> remindersEnabled,
      Value<int?> reminderDaysMask,
      Value<int> reminderOffsetMinutes,
      required String effectiveFrom,
      Value<String?> effectiveTo,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$ResolutionSchedulesTableUpdateCompanionBuilder =
    ResolutionSchedulesCompanion Function({
      Value<String> id,
      Value<String> resolutionId,
      Value<String> recurrenceType,
      Value<int> selectedDaysMask,
      Value<int?> intervalDays,
      Value<String?> intervalAnchorDate,
      Value<int?> weeklyTargetCount,
      Value<int?> preferredTimeMinutes,
      Value<int?> expectedDurationMinutes,
      Value<double?> dailyQuantity,
      Value<int> remindersEnabled,
      Value<int?> reminderDaysMask,
      Value<int> reminderOffsetMinutes,
      Value<String> effectiveFrom,
      Value<String?> effectiveTo,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$ResolutionSchedulesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ResolutionSchedulesTable,
          ResolutionScheduleRow
        > {
  $$ResolutionSchedulesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ResolutionsTable _resolutionIdTable(_$AppDatabase db) => db
      .resolutions
      .createAlias('resolution_schedules__resolution_id__resolutions__id');

  $$ResolutionsTableProcessedTableManager get resolutionId {
    final $_column = $_itemColumn<String>('resolution_id')!;

    final manager = $$ResolutionsTableTableManager(
      $_db,
      $_db.resolutions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_resolutionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ResolutionSchedulesTableFilterComposer
    extends Composer<_$AppDatabase, $ResolutionSchedulesTable> {
  $$ResolutionSchedulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurrenceType => $composableBuilder(
    column: $table.recurrenceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get selectedDaysMask => $composableBuilder(
    column: $table.selectedDaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intervalAnchorDate => $composableBuilder(
    column: $table.intervalAnchorDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeklyTargetCount => $composableBuilder(
    column: $table.weeklyTargetCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get preferredTimeMinutes => $composableBuilder(
    column: $table.preferredTimeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedDurationMinutes => $composableBuilder(
    column: $table.expectedDurationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dailyQuantity => $composableBuilder(
    column: $table.dailyQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderDaysMask => $composableBuilder(
    column: $table.reminderDaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderOffsetMinutes => $composableBuilder(
    column: $table.reminderOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveTo => $composableBuilder(
    column: $table.effectiveTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ResolutionsTableFilterComposer get resolutionId {
    final $$ResolutionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableFilterComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResolutionSchedulesTableOrderingComposer
    extends Composer<_$AppDatabase, $ResolutionSchedulesTable> {
  $$ResolutionSchedulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrenceType => $composableBuilder(
    column: $table.recurrenceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get selectedDaysMask => $composableBuilder(
    column: $table.selectedDaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intervalAnchorDate => $composableBuilder(
    column: $table.intervalAnchorDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeklyTargetCount => $composableBuilder(
    column: $table.weeklyTargetCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get preferredTimeMinutes => $composableBuilder(
    column: $table.preferredTimeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedDurationMinutes => $composableBuilder(
    column: $table.expectedDurationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dailyQuantity => $composableBuilder(
    column: $table.dailyQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderDaysMask => $composableBuilder(
    column: $table.reminderDaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderOffsetMinutes => $composableBuilder(
    column: $table.reminderOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveTo => $composableBuilder(
    column: $table.effectiveTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ResolutionsTableOrderingComposer get resolutionId {
    final $$ResolutionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableOrderingComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResolutionSchedulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ResolutionSchedulesTable> {
  $$ResolutionSchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get recurrenceType => $composableBuilder(
    column: $table.recurrenceType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get selectedDaysMask => $composableBuilder(
    column: $table.selectedDaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get intervalAnchorDate => $composableBuilder(
    column: $table.intervalAnchorDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weeklyTargetCount => $composableBuilder(
    column: $table.weeklyTargetCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get preferredTimeMinutes => $composableBuilder(
    column: $table.preferredTimeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedDurationMinutes => $composableBuilder(
    column: $table.expectedDurationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get dailyQuantity => $composableBuilder(
    column: $table.dailyQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderDaysMask => $composableBuilder(
    column: $table.reminderDaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderOffsetMinutes => $composableBuilder(
    column: $table.reminderOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get effectiveTo => $composableBuilder(
    column: $table.effectiveTo,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ResolutionsTableAnnotationComposer get resolutionId {
    final $$ResolutionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableAnnotationComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResolutionSchedulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ResolutionSchedulesTable,
          ResolutionScheduleRow,
          $$ResolutionSchedulesTableFilterComposer,
          $$ResolutionSchedulesTableOrderingComposer,
          $$ResolutionSchedulesTableAnnotationComposer,
          $$ResolutionSchedulesTableCreateCompanionBuilder,
          $$ResolutionSchedulesTableUpdateCompanionBuilder,
          (ResolutionScheduleRow, $$ResolutionSchedulesTableReferences),
          ResolutionScheduleRow,
          PrefetchHooks Function({bool resolutionId})
        > {
  $$ResolutionSchedulesTableTableManager(
    _$AppDatabase db,
    $ResolutionSchedulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResolutionSchedulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ResolutionSchedulesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ResolutionSchedulesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> resolutionId = const Value.absent(),
                Value<String> recurrenceType = const Value.absent(),
                Value<int> selectedDaysMask = const Value.absent(),
                Value<int?> intervalDays = const Value.absent(),
                Value<String?> intervalAnchorDate = const Value.absent(),
                Value<int?> weeklyTargetCount = const Value.absent(),
                Value<int?> preferredTimeMinutes = const Value.absent(),
                Value<int?> expectedDurationMinutes = const Value.absent(),
                Value<double?> dailyQuantity = const Value.absent(),
                Value<int> remindersEnabled = const Value.absent(),
                Value<int?> reminderDaysMask = const Value.absent(),
                Value<int> reminderOffsetMinutes = const Value.absent(),
                Value<String> effectiveFrom = const Value.absent(),
                Value<String?> effectiveTo = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResolutionSchedulesCompanion(
                id: id,
                resolutionId: resolutionId,
                recurrenceType: recurrenceType,
                selectedDaysMask: selectedDaysMask,
                intervalDays: intervalDays,
                intervalAnchorDate: intervalAnchorDate,
                weeklyTargetCount: weeklyTargetCount,
                preferredTimeMinutes: preferredTimeMinutes,
                expectedDurationMinutes: expectedDurationMinutes,
                dailyQuantity: dailyQuantity,
                remindersEnabled: remindersEnabled,
                reminderDaysMask: reminderDaysMask,
                reminderOffsetMinutes: reminderOffsetMinutes,
                effectiveFrom: effectiveFrom,
                effectiveTo: effectiveTo,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String resolutionId,
                required String recurrenceType,
                required int selectedDaysMask,
                Value<int?> intervalDays = const Value.absent(),
                Value<String?> intervalAnchorDate = const Value.absent(),
                Value<int?> weeklyTargetCount = const Value.absent(),
                Value<int?> preferredTimeMinutes = const Value.absent(),
                Value<int?> expectedDurationMinutes = const Value.absent(),
                Value<double?> dailyQuantity = const Value.absent(),
                Value<int> remindersEnabled = const Value.absent(),
                Value<int?> reminderDaysMask = const Value.absent(),
                Value<int> reminderOffsetMinutes = const Value.absent(),
                required String effectiveFrom,
                Value<String?> effectiveTo = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ResolutionSchedulesCompanion.insert(
                id: id,
                resolutionId: resolutionId,
                recurrenceType: recurrenceType,
                selectedDaysMask: selectedDaysMask,
                intervalDays: intervalDays,
                intervalAnchorDate: intervalAnchorDate,
                weeklyTargetCount: weeklyTargetCount,
                preferredTimeMinutes: preferredTimeMinutes,
                expectedDurationMinutes: expectedDurationMinutes,
                dailyQuantity: dailyQuantity,
                remindersEnabled: remindersEnabled,
                reminderDaysMask: reminderDaysMask,
                reminderOffsetMinutes: reminderOffsetMinutes,
                effectiveFrom: effectiveFrom,
                effectiveTo: effectiveTo,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ResolutionSchedulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({resolutionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (resolutionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.resolutionId,
                                referencedTable:
                                    $$ResolutionSchedulesTableReferences
                                        ._resolutionIdTable(db),
                                referencedColumn:
                                    $$ResolutionSchedulesTableReferences
                                        ._resolutionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ResolutionSchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ResolutionSchedulesTable,
      ResolutionScheduleRow,
      $$ResolutionSchedulesTableFilterComposer,
      $$ResolutionSchedulesTableOrderingComposer,
      $$ResolutionSchedulesTableAnnotationComposer,
      $$ResolutionSchedulesTableCreateCompanionBuilder,
      $$ResolutionSchedulesTableUpdateCompanionBuilder,
      (ResolutionScheduleRow, $$ResolutionSchedulesTableReferences),
      ResolutionScheduleRow,
      PrefetchHooks Function({bool resolutionId})
    >;
typedef $$ResolutionMilestonesTableCreateCompanionBuilder =
    ResolutionMilestonesCompanion Function({
      required String id,
      required String resolutionId,
      required String title,
      Value<String?> description,
      required int sequence,
      Value<int> isCompleted,
      Value<int?> completedAt,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$ResolutionMilestonesTableUpdateCompanionBuilder =
    ResolutionMilestonesCompanion Function({
      Value<String> id,
      Value<String> resolutionId,
      Value<String> title,
      Value<String?> description,
      Value<int> sequence,
      Value<int> isCompleted,
      Value<int?> completedAt,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$ResolutionMilestonesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ResolutionMilestonesTable,
          ResolutionMilestoneRow
        > {
  $$ResolutionMilestonesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ResolutionsTable _resolutionIdTable(_$AppDatabase db) => db
      .resolutions
      .createAlias('resolution_milestones__resolution_id__resolutions__id');

  $$ResolutionsTableProcessedTableManager get resolutionId {
    final $_column = $_itemColumn<String>('resolution_id')!;

    final manager = $$ResolutionsTableTableManager(
      $_db,
      $_db.resolutions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_resolutionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ResolutionMilestonesTableFilterComposer
    extends Composer<_$AppDatabase, $ResolutionMilestonesTable> {
  $$ResolutionMilestonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ResolutionsTableFilterComposer get resolutionId {
    final $$ResolutionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableFilterComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResolutionMilestonesTableOrderingComposer
    extends Composer<_$AppDatabase, $ResolutionMilestonesTable> {
  $$ResolutionMilestonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ResolutionsTableOrderingComposer get resolutionId {
    final $$ResolutionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableOrderingComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResolutionMilestonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ResolutionMilestonesTable> {
  $$ResolutionMilestonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<int> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ResolutionsTableAnnotationComposer get resolutionId {
    final $$ResolutionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableAnnotationComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResolutionMilestonesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ResolutionMilestonesTable,
          ResolutionMilestoneRow,
          $$ResolutionMilestonesTableFilterComposer,
          $$ResolutionMilestonesTableOrderingComposer,
          $$ResolutionMilestonesTableAnnotationComposer,
          $$ResolutionMilestonesTableCreateCompanionBuilder,
          $$ResolutionMilestonesTableUpdateCompanionBuilder,
          (ResolutionMilestoneRow, $$ResolutionMilestonesTableReferences),
          ResolutionMilestoneRow,
          PrefetchHooks Function({bool resolutionId})
        > {
  $$ResolutionMilestonesTableTableManager(
    _$AppDatabase db,
    $ResolutionMilestonesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResolutionMilestonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ResolutionMilestonesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ResolutionMilestonesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> resolutionId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<int> isCompleted = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResolutionMilestonesCompanion(
                id: id,
                resolutionId: resolutionId,
                title: title,
                description: description,
                sequence: sequence,
                isCompleted: isCompleted,
                completedAt: completedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String resolutionId,
                required String title,
                Value<String?> description = const Value.absent(),
                required int sequence,
                Value<int> isCompleted = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ResolutionMilestonesCompanion.insert(
                id: id,
                resolutionId: resolutionId,
                title: title,
                description: description,
                sequence: sequence,
                isCompleted: isCompleted,
                completedAt: completedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ResolutionMilestonesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({resolutionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (resolutionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.resolutionId,
                                referencedTable:
                                    $$ResolutionMilestonesTableReferences
                                        ._resolutionIdTable(db),
                                referencedColumn:
                                    $$ResolutionMilestonesTableReferences
                                        ._resolutionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ResolutionMilestonesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ResolutionMilestonesTable,
      ResolutionMilestoneRow,
      $$ResolutionMilestonesTableFilterComposer,
      $$ResolutionMilestonesTableOrderingComposer,
      $$ResolutionMilestonesTableAnnotationComposer,
      $$ResolutionMilestonesTableCreateCompanionBuilder,
      $$ResolutionMilestonesTableUpdateCompanionBuilder,
      (ResolutionMilestoneRow, $$ResolutionMilestonesTableReferences),
      ResolutionMilestoneRow,
      PrefetchHooks Function({bool resolutionId})
    >;
typedef $$ResolutionPauseHistoryTableCreateCompanionBuilder =
    ResolutionPauseHistoryCompanion Function({
      required String id,
      required String resolutionId,
      required int pausedAt,
      required String pausedLocalDate,
      Value<int?> resumedAt,
      Value<String?> resumedLocalDate,
      Value<String?> reason,
      required String pausePolicy,
      Value<int?> resumeNudgeAt,
      Value<int> extendedDaysApplied,
      Value<int> rowid,
    });
typedef $$ResolutionPauseHistoryTableUpdateCompanionBuilder =
    ResolutionPauseHistoryCompanion Function({
      Value<String> id,
      Value<String> resolutionId,
      Value<int> pausedAt,
      Value<String> pausedLocalDate,
      Value<int?> resumedAt,
      Value<String?> resumedLocalDate,
      Value<String?> reason,
      Value<String> pausePolicy,
      Value<int?> resumeNudgeAt,
      Value<int> extendedDaysApplied,
      Value<int> rowid,
    });

final class $$ResolutionPauseHistoryTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ResolutionPauseHistoryTable,
          ResolutionPauseRow
        > {
  $$ResolutionPauseHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ResolutionsTable _resolutionIdTable(_$AppDatabase db) => db
      .resolutions
      .createAlias('resolution_pause_history__resolution_id__resolutions__id');

  $$ResolutionsTableProcessedTableManager get resolutionId {
    final $_column = $_itemColumn<String>('resolution_id')!;

    final manager = $$ResolutionsTableTableManager(
      $_db,
      $_db.resolutions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_resolutionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ResolutionPauseHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $ResolutionPauseHistoryTable> {
  $$ResolutionPauseHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pausedLocalDate => $composableBuilder(
    column: $table.pausedLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resumedAt => $composableBuilder(
    column: $table.resumedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resumedLocalDate => $composableBuilder(
    column: $table.resumedLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pausePolicy => $composableBuilder(
    column: $table.pausePolicy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resumeNudgeAt => $composableBuilder(
    column: $table.resumeNudgeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get extendedDaysApplied => $composableBuilder(
    column: $table.extendedDaysApplied,
    builder: (column) => ColumnFilters(column),
  );

  $$ResolutionsTableFilterComposer get resolutionId {
    final $$ResolutionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableFilterComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResolutionPauseHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $ResolutionPauseHistoryTable> {
  $$ResolutionPauseHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pausedLocalDate => $composableBuilder(
    column: $table.pausedLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resumedAt => $composableBuilder(
    column: $table.resumedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resumedLocalDate => $composableBuilder(
    column: $table.resumedLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pausePolicy => $composableBuilder(
    column: $table.pausePolicy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resumeNudgeAt => $composableBuilder(
    column: $table.resumeNudgeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get extendedDaysApplied => $composableBuilder(
    column: $table.extendedDaysApplied,
    builder: (column) => ColumnOrderings(column),
  );

  $$ResolutionsTableOrderingComposer get resolutionId {
    final $$ResolutionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableOrderingComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResolutionPauseHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $ResolutionPauseHistoryTable> {
  $$ResolutionPauseHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  GeneratedColumn<String> get pausedLocalDate => $composableBuilder(
    column: $table.pausedLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get resumedAt =>
      $composableBuilder(column: $table.resumedAt, builder: (column) => column);

  GeneratedColumn<String> get resumedLocalDate => $composableBuilder(
    column: $table.resumedLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get pausePolicy => $composableBuilder(
    column: $table.pausePolicy,
    builder: (column) => column,
  );

  GeneratedColumn<int> get resumeNudgeAt => $composableBuilder(
    column: $table.resumeNudgeAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get extendedDaysApplied => $composableBuilder(
    column: $table.extendedDaysApplied,
    builder: (column) => column,
  );

  $$ResolutionsTableAnnotationComposer get resolutionId {
    final $$ResolutionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableAnnotationComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResolutionPauseHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ResolutionPauseHistoryTable,
          ResolutionPauseRow,
          $$ResolutionPauseHistoryTableFilterComposer,
          $$ResolutionPauseHistoryTableOrderingComposer,
          $$ResolutionPauseHistoryTableAnnotationComposer,
          $$ResolutionPauseHistoryTableCreateCompanionBuilder,
          $$ResolutionPauseHistoryTableUpdateCompanionBuilder,
          (ResolutionPauseRow, $$ResolutionPauseHistoryTableReferences),
          ResolutionPauseRow,
          PrefetchHooks Function({bool resolutionId})
        > {
  $$ResolutionPauseHistoryTableTableManager(
    _$AppDatabase db,
    $ResolutionPauseHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResolutionPauseHistoryTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ResolutionPauseHistoryTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ResolutionPauseHistoryTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> resolutionId = const Value.absent(),
                Value<int> pausedAt = const Value.absent(),
                Value<String> pausedLocalDate = const Value.absent(),
                Value<int?> resumedAt = const Value.absent(),
                Value<String?> resumedLocalDate = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String> pausePolicy = const Value.absent(),
                Value<int?> resumeNudgeAt = const Value.absent(),
                Value<int> extendedDaysApplied = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResolutionPauseHistoryCompanion(
                id: id,
                resolutionId: resolutionId,
                pausedAt: pausedAt,
                pausedLocalDate: pausedLocalDate,
                resumedAt: resumedAt,
                resumedLocalDate: resumedLocalDate,
                reason: reason,
                pausePolicy: pausePolicy,
                resumeNudgeAt: resumeNudgeAt,
                extendedDaysApplied: extendedDaysApplied,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String resolutionId,
                required int pausedAt,
                required String pausedLocalDate,
                Value<int?> resumedAt = const Value.absent(),
                Value<String?> resumedLocalDate = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                required String pausePolicy,
                Value<int?> resumeNudgeAt = const Value.absent(),
                Value<int> extendedDaysApplied = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResolutionPauseHistoryCompanion.insert(
                id: id,
                resolutionId: resolutionId,
                pausedAt: pausedAt,
                pausedLocalDate: pausedLocalDate,
                resumedAt: resumedAt,
                resumedLocalDate: resumedLocalDate,
                reason: reason,
                pausePolicy: pausePolicy,
                resumeNudgeAt: resumeNudgeAt,
                extendedDaysApplied: extendedDaysApplied,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ResolutionPauseHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({resolutionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (resolutionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.resolutionId,
                                referencedTable:
                                    $$ResolutionPauseHistoryTableReferences
                                        ._resolutionIdTable(db),
                                referencedColumn:
                                    $$ResolutionPauseHistoryTableReferences
                                        ._resolutionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ResolutionPauseHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ResolutionPauseHistoryTable,
      ResolutionPauseRow,
      $$ResolutionPauseHistoryTableFilterComposer,
      $$ResolutionPauseHistoryTableOrderingComposer,
      $$ResolutionPauseHistoryTableAnnotationComposer,
      $$ResolutionPauseHistoryTableCreateCompanionBuilder,
      $$ResolutionPauseHistoryTableUpdateCompanionBuilder,
      (ResolutionPauseRow, $$ResolutionPauseHistoryTableReferences),
      ResolutionPauseRow,
      PrefetchHooks Function({bool resolutionId})
    >;
typedef $$ResolutionAuditEventsTableCreateCompanionBuilder =
    ResolutionAuditEventsCompanion Function({
      required String id,
      required String resolutionId,
      required String eventType,
      Value<String?> fromStatus,
      required String toStatus,
      Value<String?> metadataJson,
      required int occurredAt,
      Value<int> rowid,
    });
typedef $$ResolutionAuditEventsTableUpdateCompanionBuilder =
    ResolutionAuditEventsCompanion Function({
      Value<String> id,
      Value<String> resolutionId,
      Value<String> eventType,
      Value<String?> fromStatus,
      Value<String> toStatus,
      Value<String?> metadataJson,
      Value<int> occurredAt,
      Value<int> rowid,
    });

final class $$ResolutionAuditEventsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ResolutionAuditEventsTable,
          ResolutionAuditEventRow
        > {
  $$ResolutionAuditEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ResolutionsTable _resolutionIdTable(_$AppDatabase db) => db
      .resolutions
      .createAlias('resolution_audit_events__resolution_id__resolutions__id');

  $$ResolutionsTableProcessedTableManager get resolutionId {
    final $_column = $_itemColumn<String>('resolution_id')!;

    final manager = $$ResolutionsTableTableManager(
      $_db,
      $_db.resolutions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_resolutionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ResolutionAuditEventsTableFilterComposer
    extends Composer<_$AppDatabase, $ResolutionAuditEventsTable> {
  $$ResolutionAuditEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromStatus => $composableBuilder(
    column: $table.fromStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toStatus => $composableBuilder(
    column: $table.toStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ResolutionsTableFilterComposer get resolutionId {
    final $$ResolutionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableFilterComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResolutionAuditEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $ResolutionAuditEventsTable> {
  $$ResolutionAuditEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromStatus => $composableBuilder(
    column: $table.fromStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toStatus => $composableBuilder(
    column: $table.toStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ResolutionsTableOrderingComposer get resolutionId {
    final $$ResolutionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableOrderingComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResolutionAuditEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ResolutionAuditEventsTable> {
  $$ResolutionAuditEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get fromStatus => $composableBuilder(
    column: $table.fromStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toStatus =>
      $composableBuilder(column: $table.toStatus, builder: (column) => column);

  GeneratedColumn<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  $$ResolutionsTableAnnotationComposer get resolutionId {
    final $$ResolutionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableAnnotationComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResolutionAuditEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ResolutionAuditEventsTable,
          ResolutionAuditEventRow,
          $$ResolutionAuditEventsTableFilterComposer,
          $$ResolutionAuditEventsTableOrderingComposer,
          $$ResolutionAuditEventsTableAnnotationComposer,
          $$ResolutionAuditEventsTableCreateCompanionBuilder,
          $$ResolutionAuditEventsTableUpdateCompanionBuilder,
          (ResolutionAuditEventRow, $$ResolutionAuditEventsTableReferences),
          ResolutionAuditEventRow,
          PrefetchHooks Function({bool resolutionId})
        > {
  $$ResolutionAuditEventsTableTableManager(
    _$AppDatabase db,
    $ResolutionAuditEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResolutionAuditEventsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ResolutionAuditEventsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ResolutionAuditEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> resolutionId = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String?> fromStatus = const Value.absent(),
                Value<String> toStatus = const Value.absent(),
                Value<String?> metadataJson = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResolutionAuditEventsCompanion(
                id: id,
                resolutionId: resolutionId,
                eventType: eventType,
                fromStatus: fromStatus,
                toStatus: toStatus,
                metadataJson: metadataJson,
                occurredAt: occurredAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String resolutionId,
                required String eventType,
                Value<String?> fromStatus = const Value.absent(),
                required String toStatus,
                Value<String?> metadataJson = const Value.absent(),
                required int occurredAt,
                Value<int> rowid = const Value.absent(),
              }) => ResolutionAuditEventsCompanion.insert(
                id: id,
                resolutionId: resolutionId,
                eventType: eventType,
                fromStatus: fromStatus,
                toStatus: toStatus,
                metadataJson: metadataJson,
                occurredAt: occurredAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ResolutionAuditEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({resolutionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (resolutionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.resolutionId,
                                referencedTable:
                                    $$ResolutionAuditEventsTableReferences
                                        ._resolutionIdTable(db),
                                referencedColumn:
                                    $$ResolutionAuditEventsTableReferences
                                        ._resolutionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ResolutionAuditEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ResolutionAuditEventsTable,
      ResolutionAuditEventRow,
      $$ResolutionAuditEventsTableFilterComposer,
      $$ResolutionAuditEventsTableOrderingComposer,
      $$ResolutionAuditEventsTableAnnotationComposer,
      $$ResolutionAuditEventsTableCreateCompanionBuilder,
      $$ResolutionAuditEventsTableUpdateCompanionBuilder,
      (ResolutionAuditEventRow, $$ResolutionAuditEventsTableReferences),
      ResolutionAuditEventRow,
      PrefetchHooks Function({bool resolutionId})
    >;
typedef $$TargetProgressLogsTableCreateCompanionBuilder =
    TargetProgressLogsCompanion Function({
      required String id,
      required String resolutionId,
      required double deltaValue,
      required String sourceType,
      Value<String?> sourceActivityLogId,
      required String loggedLocalDate,
      Value<String?> note,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$TargetProgressLogsTableUpdateCompanionBuilder =
    TargetProgressLogsCompanion Function({
      Value<String> id,
      Value<String> resolutionId,
      Value<double> deltaValue,
      Value<String> sourceType,
      Value<String?> sourceActivityLogId,
      Value<String> loggedLocalDate,
      Value<String?> note,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$TargetProgressLogsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TargetProgressLogsTable,
          TargetProgressLogRow
        > {
  $$TargetProgressLogsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ResolutionsTable _resolutionIdTable(_$AppDatabase db) => db
      .resolutions
      .createAlias('target_progress_logs__resolution_id__resolutions__id');

  $$ResolutionsTableProcessedTableManager get resolutionId {
    final $_column = $_itemColumn<String>('resolution_id')!;

    final manager = $$ResolutionsTableTableManager(
      $_db,
      $_db.resolutions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_resolutionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TargetProgressLogsTableFilterComposer
    extends Composer<_$AppDatabase, $TargetProgressLogsTable> {
  $$TargetProgressLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get deltaValue => $composableBuilder(
    column: $table.deltaValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceActivityLogId => $composableBuilder(
    column: $table.sourceActivityLogId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loggedLocalDate => $composableBuilder(
    column: $table.loggedLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ResolutionsTableFilterComposer get resolutionId {
    final $$ResolutionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableFilterComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TargetProgressLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $TargetProgressLogsTable> {
  $$TargetProgressLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get deltaValue => $composableBuilder(
    column: $table.deltaValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceActivityLogId => $composableBuilder(
    column: $table.sourceActivityLogId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loggedLocalDate => $composableBuilder(
    column: $table.loggedLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ResolutionsTableOrderingComposer get resolutionId {
    final $$ResolutionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableOrderingComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TargetProgressLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TargetProgressLogsTable> {
  $$TargetProgressLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get deltaValue => $composableBuilder(
    column: $table.deltaValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceActivityLogId => $composableBuilder(
    column: $table.sourceActivityLogId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get loggedLocalDate => $composableBuilder(
    column: $table.loggedLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ResolutionsTableAnnotationComposer get resolutionId {
    final $$ResolutionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.resolutionId,
      referencedTable: $db.resolutions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResolutionsTableAnnotationComposer(
            $db: $db,
            $table: $db.resolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TargetProgressLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TargetProgressLogsTable,
          TargetProgressLogRow,
          $$TargetProgressLogsTableFilterComposer,
          $$TargetProgressLogsTableOrderingComposer,
          $$TargetProgressLogsTableAnnotationComposer,
          $$TargetProgressLogsTableCreateCompanionBuilder,
          $$TargetProgressLogsTableUpdateCompanionBuilder,
          (TargetProgressLogRow, $$TargetProgressLogsTableReferences),
          TargetProgressLogRow,
          PrefetchHooks Function({bool resolutionId})
        > {
  $$TargetProgressLogsTableTableManager(
    _$AppDatabase db,
    $TargetProgressLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TargetProgressLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TargetProgressLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TargetProgressLogsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> resolutionId = const Value.absent(),
                Value<double> deltaValue = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String?> sourceActivityLogId = const Value.absent(),
                Value<String> loggedLocalDate = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TargetProgressLogsCompanion(
                id: id,
                resolutionId: resolutionId,
                deltaValue: deltaValue,
                sourceType: sourceType,
                sourceActivityLogId: sourceActivityLogId,
                loggedLocalDate: loggedLocalDate,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String resolutionId,
                required double deltaValue,
                required String sourceType,
                Value<String?> sourceActivityLogId = const Value.absent(),
                required String loggedLocalDate,
                Value<String?> note = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TargetProgressLogsCompanion.insert(
                id: id,
                resolutionId: resolutionId,
                deltaValue: deltaValue,
                sourceType: sourceType,
                sourceActivityLogId: sourceActivityLogId,
                loggedLocalDate: loggedLocalDate,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TargetProgressLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({resolutionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (resolutionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.resolutionId,
                                referencedTable:
                                    $$TargetProgressLogsTableReferences
                                        ._resolutionIdTable(db),
                                referencedColumn:
                                    $$TargetProgressLogsTableReferences
                                        ._resolutionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TargetProgressLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TargetProgressLogsTable,
      TargetProgressLogRow,
      $$TargetProgressLogsTableFilterComposer,
      $$TargetProgressLogsTableOrderingComposer,
      $$TargetProgressLogsTableAnnotationComposer,
      $$TargetProgressLogsTableCreateCompanionBuilder,
      $$TargetProgressLogsTableUpdateCompanionBuilder,
      (TargetProgressLogRow, $$TargetProgressLogsTableReferences),
      TargetProgressLogRow,
      PrefetchHooks Function({bool resolutionId})
    >;
typedef $$DailyTasksTableCreateCompanionBuilder =
    DailyTasksCompanion Function({
      required String id,
      required String sourceType,
      required String sourceId,
      Value<String?> scheduleVersionId,
      required String localDate,
      Value<int> slotIndex,
      required String titleSnapshot,
      Value<String?> categorySnapshot,
      Value<int?> preferredTimeMinutes,
      Value<int?> expectedDurationMinutes,
      Value<double?> plannedQuantity,
      Value<String?> quantityUnit,
      required String status,
      required String timezone,
      required int createdAt,
      required int updatedAt,
      Value<int?> completedAt,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$DailyTasksTableUpdateCompanionBuilder =
    DailyTasksCompanion Function({
      Value<String> id,
      Value<String> sourceType,
      Value<String> sourceId,
      Value<String?> scheduleVersionId,
      Value<String> localDate,
      Value<int> slotIndex,
      Value<String> titleSnapshot,
      Value<String?> categorySnapshot,
      Value<int?> preferredTimeMinutes,
      Value<int?> expectedDurationMinutes,
      Value<double?> plannedQuantity,
      Value<String?> quantityUnit,
      Value<String> status,
      Value<String> timezone,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> completedAt,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

final class $$DailyTasksTableReferences
    extends BaseReferences<_$AppDatabase, $DailyTasksTable, DailyTaskRow> {
  $$DailyTasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ActivityLogsTable, List<ActivityLogRow>>
  _activityLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.activityLogs,
    aliasName: 'daily_tasks__id__activity_logs__daily_task_id',
  );

  $$ActivityLogsTableProcessedTableManager get activityLogsRefs {
    final manager = $$ActivityLogsTableTableManager(
      $_db,
      $_db.activityLogs,
    ).filter((f) => f.dailyTaskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_activityLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DailyTasksTableFilterComposer
    extends Composer<_$AppDatabase, $DailyTasksTable> {
  $$DailyTasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleVersionId => $composableBuilder(
    column: $table.scheduleVersionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get slotIndex => $composableBuilder(
    column: $table.slotIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleSnapshot => $composableBuilder(
    column: $table.titleSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categorySnapshot => $composableBuilder(
    column: $table.categorySnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get preferredTimeMinutes => $composableBuilder(
    column: $table.preferredTimeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedDurationMinutes => $composableBuilder(
    column: $table.expectedDurationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get plannedQuantity => $composableBuilder(
    column: $table.plannedQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> activityLogsRefs(
    Expression<bool> Function($$ActivityLogsTableFilterComposer f) f,
  ) {
    final $$ActivityLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activityLogs,
      getReferencedColumn: (t) => t.dailyTaskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityLogsTableFilterComposer(
            $db: $db,
            $table: $db.activityLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DailyTasksTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyTasksTable> {
  $$DailyTasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleVersionId => $composableBuilder(
    column: $table.scheduleVersionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get slotIndex => $composableBuilder(
    column: $table.slotIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleSnapshot => $composableBuilder(
    column: $table.titleSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categorySnapshot => $composableBuilder(
    column: $table.categorySnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get preferredTimeMinutes => $composableBuilder(
    column: $table.preferredTimeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedDurationMinutes => $composableBuilder(
    column: $table.expectedDurationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get plannedQuantity => $composableBuilder(
    column: $table.plannedQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyTasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyTasksTable> {
  $$DailyTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get scheduleVersionId => $composableBuilder(
    column: $table.scheduleVersionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get slotIndex =>
      $composableBuilder(column: $table.slotIndex, builder: (column) => column);

  GeneratedColumn<String> get titleSnapshot => $composableBuilder(
    column: $table.titleSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categorySnapshot => $composableBuilder(
    column: $table.categorySnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get preferredTimeMinutes => $composableBuilder(
    column: $table.preferredTimeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedDurationMinutes => $composableBuilder(
    column: $table.expectedDurationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get plannedQuantity => $composableBuilder(
    column: $table.plannedQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> activityLogsRefs<T extends Object>(
    Expression<T> Function($$ActivityLogsTableAnnotationComposer a) f,
  ) {
    final $$ActivityLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activityLogs,
      getReferencedColumn: (t) => t.dailyTaskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.activityLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DailyTasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyTasksTable,
          DailyTaskRow,
          $$DailyTasksTableFilterComposer,
          $$DailyTasksTableOrderingComposer,
          $$DailyTasksTableAnnotationComposer,
          $$DailyTasksTableCreateCompanionBuilder,
          $$DailyTasksTableUpdateCompanionBuilder,
          (DailyTaskRow, $$DailyTasksTableReferences),
          DailyTaskRow,
          PrefetchHooks Function({bool activityLogsRefs})
        > {
  $$DailyTasksTableTableManager(_$AppDatabase db, $DailyTasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String?> scheduleVersionId = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<int> slotIndex = const Value.absent(),
                Value<String> titleSnapshot = const Value.absent(),
                Value<String?> categorySnapshot = const Value.absent(),
                Value<int?> preferredTimeMinutes = const Value.absent(),
                Value<int?> expectedDurationMinutes = const Value.absent(),
                Value<double?> plannedQuantity = const Value.absent(),
                Value<String?> quantityUnit = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyTasksCompanion(
                id: id,
                sourceType: sourceType,
                sourceId: sourceId,
                scheduleVersionId: scheduleVersionId,
                localDate: localDate,
                slotIndex: slotIndex,
                titleSnapshot: titleSnapshot,
                categorySnapshot: categorySnapshot,
                preferredTimeMinutes: preferredTimeMinutes,
                expectedDurationMinutes: expectedDurationMinutes,
                plannedQuantity: plannedQuantity,
                quantityUnit: quantityUnit,
                status: status,
                timezone: timezone,
                createdAt: createdAt,
                updatedAt: updatedAt,
                completedAt: completedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sourceType,
                required String sourceId,
                Value<String?> scheduleVersionId = const Value.absent(),
                required String localDate,
                Value<int> slotIndex = const Value.absent(),
                required String titleSnapshot,
                Value<String?> categorySnapshot = const Value.absent(),
                Value<int?> preferredTimeMinutes = const Value.absent(),
                Value<int?> expectedDurationMinutes = const Value.absent(),
                Value<double?> plannedQuantity = const Value.absent(),
                Value<String?> quantityUnit = const Value.absent(),
                required String status,
                required String timezone,
                required int createdAt,
                required int updatedAt,
                Value<int?> completedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyTasksCompanion.insert(
                id: id,
                sourceType: sourceType,
                sourceId: sourceId,
                scheduleVersionId: scheduleVersionId,
                localDate: localDate,
                slotIndex: slotIndex,
                titleSnapshot: titleSnapshot,
                categorySnapshot: categorySnapshot,
                preferredTimeMinutes: preferredTimeMinutes,
                expectedDurationMinutes: expectedDurationMinutes,
                plannedQuantity: plannedQuantity,
                quantityUnit: quantityUnit,
                status: status,
                timezone: timezone,
                createdAt: createdAt,
                updatedAt: updatedAt,
                completedAt: completedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DailyTasksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({activityLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (activityLogsRefs) db.activityLogs],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (activityLogsRefs)
                    await $_getPrefetchedData<
                      DailyTaskRow,
                      $DailyTasksTable,
                      ActivityLogRow
                    >(
                      currentTable: table,
                      referencedTable: $$DailyTasksTableReferences
                          ._activityLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$DailyTasksTableReferences(
                            db,
                            table,
                            p0,
                          ).activityLogsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.dailyTaskId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DailyTasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyTasksTable,
      DailyTaskRow,
      $$DailyTasksTableFilterComposer,
      $$DailyTasksTableOrderingComposer,
      $$DailyTasksTableAnnotationComposer,
      $$DailyTasksTableCreateCompanionBuilder,
      $$DailyTasksTableUpdateCompanionBuilder,
      (DailyTaskRow, $$DailyTasksTableReferences),
      DailyTaskRow,
      PrefetchHooks Function({bool activityLogsRefs})
    >;
typedef $$ActivityLogsTableCreateCompanionBuilder =
    ActivityLogsCompanion Function({
      required String id,
      required String dailyTaskId,
      required String sourceType,
      required String sourceId,
      required String loggedLocalDate,
      required String eventType,
      Value<double?> actualQuantity,
      Value<String?> quantityUnit,
      Value<int?> actualDurationMinutes,
      Value<String?> note,
      Value<String?> supersedesLogId,
      Value<int> isCurrent,
      required String timezone,
      required int occurredAt,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$ActivityLogsTableUpdateCompanionBuilder =
    ActivityLogsCompanion Function({
      Value<String> id,
      Value<String> dailyTaskId,
      Value<String> sourceType,
      Value<String> sourceId,
      Value<String> loggedLocalDate,
      Value<String> eventType,
      Value<double?> actualQuantity,
      Value<String?> quantityUnit,
      Value<int?> actualDurationMinutes,
      Value<String?> note,
      Value<String?> supersedesLogId,
      Value<int> isCurrent,
      Value<String> timezone,
      Value<int> occurredAt,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$ActivityLogsTableReferences
    extends BaseReferences<_$AppDatabase, $ActivityLogsTable, ActivityLogRow> {
  $$ActivityLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DailyTasksTable _dailyTaskIdTable(_$AppDatabase db) => db.dailyTasks
      .createAlias('activity_logs__daily_task_id__daily_tasks__id');

  $$DailyTasksTableProcessedTableManager get dailyTaskId {
    final $_column = $_itemColumn<String>('daily_task_id')!;

    final manager = $$DailyTasksTableTableManager(
      $_db,
      $_db.dailyTasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dailyTaskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ActivityLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ActivityLogsTable> {
  $$ActivityLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loggedLocalDate => $composableBuilder(
    column: $table.loggedLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get actualQuantity => $composableBuilder(
    column: $table.actualQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualDurationMinutes => $composableBuilder(
    column: $table.actualDurationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supersedesLogId => $composableBuilder(
    column: $table.supersedesLogId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isCurrent => $composableBuilder(
    column: $table.isCurrent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DailyTasksTableFilterComposer get dailyTaskId {
    final $$DailyTasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dailyTaskId,
      referencedTable: $db.dailyTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyTasksTableFilterComposer(
            $db: $db,
            $table: $db.dailyTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivityLogsTable> {
  $$ActivityLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loggedLocalDate => $composableBuilder(
    column: $table.loggedLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get actualQuantity => $composableBuilder(
    column: $table.actualQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualDurationMinutes => $composableBuilder(
    column: $table.actualDurationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supersedesLogId => $composableBuilder(
    column: $table.supersedesLogId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isCurrent => $composableBuilder(
    column: $table.isCurrent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DailyTasksTableOrderingComposer get dailyTaskId {
    final $$DailyTasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dailyTaskId,
      referencedTable: $db.dailyTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyTasksTableOrderingComposer(
            $db: $db,
            $table: $db.dailyTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivityLogsTable> {
  $$ActivityLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get loggedLocalDate => $composableBuilder(
    column: $table.loggedLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<double> get actualQuantity => $composableBuilder(
    column: $table.actualQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualDurationMinutes => $composableBuilder(
    column: $table.actualDurationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get supersedesLogId => $composableBuilder(
    column: $table.supersedesLogId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isCurrent =>
      $composableBuilder(column: $table.isCurrent, builder: (column) => column);

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DailyTasksTableAnnotationComposer get dailyTaskId {
    final $$DailyTasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dailyTaskId,
      referencedTable: $db.dailyTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyTasksTableAnnotationComposer(
            $db: $db,
            $table: $db.dailyTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivityLogsTable,
          ActivityLogRow,
          $$ActivityLogsTableFilterComposer,
          $$ActivityLogsTableOrderingComposer,
          $$ActivityLogsTableAnnotationComposer,
          $$ActivityLogsTableCreateCompanionBuilder,
          $$ActivityLogsTableUpdateCompanionBuilder,
          (ActivityLogRow, $$ActivityLogsTableReferences),
          ActivityLogRow,
          PrefetchHooks Function({bool dailyTaskId})
        > {
  $$ActivityLogsTableTableManager(_$AppDatabase db, $ActivityLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> dailyTaskId = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> loggedLocalDate = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<double?> actualQuantity = const Value.absent(),
                Value<String?> quantityUnit = const Value.absent(),
                Value<int?> actualDurationMinutes = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> supersedesLogId = const Value.absent(),
                Value<int> isCurrent = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivityLogsCompanion(
                id: id,
                dailyTaskId: dailyTaskId,
                sourceType: sourceType,
                sourceId: sourceId,
                loggedLocalDate: loggedLocalDate,
                eventType: eventType,
                actualQuantity: actualQuantity,
                quantityUnit: quantityUnit,
                actualDurationMinutes: actualDurationMinutes,
                note: note,
                supersedesLogId: supersedesLogId,
                isCurrent: isCurrent,
                timezone: timezone,
                occurredAt: occurredAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String dailyTaskId,
                required String sourceType,
                required String sourceId,
                required String loggedLocalDate,
                required String eventType,
                Value<double?> actualQuantity = const Value.absent(),
                Value<String?> quantityUnit = const Value.absent(),
                Value<int?> actualDurationMinutes = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> supersedesLogId = const Value.absent(),
                Value<int> isCurrent = const Value.absent(),
                required String timezone,
                required int occurredAt,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ActivityLogsCompanion.insert(
                id: id,
                dailyTaskId: dailyTaskId,
                sourceType: sourceType,
                sourceId: sourceId,
                loggedLocalDate: loggedLocalDate,
                eventType: eventType,
                actualQuantity: actualQuantity,
                quantityUnit: quantityUnit,
                actualDurationMinutes: actualDurationMinutes,
                note: note,
                supersedesLogId: supersedesLogId,
                isCurrent: isCurrent,
                timezone: timezone,
                occurredAt: occurredAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ActivityLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({dailyTaskId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (dailyTaskId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.dailyTaskId,
                                referencedTable: $$ActivityLogsTableReferences
                                    ._dailyTaskIdTable(db),
                                referencedColumn: $$ActivityLogsTableReferences
                                    ._dailyTaskIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ActivityLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivityLogsTable,
      ActivityLogRow,
      $$ActivityLogsTableFilterComposer,
      $$ActivityLogsTableOrderingComposer,
      $$ActivityLogsTableAnnotationComposer,
      $$ActivityLogsTableCreateCompanionBuilder,
      $$ActivityLogsTableUpdateCompanionBuilder,
      (ActivityLogRow, $$ActivityLogsTableReferences),
      ActivityLogRow,
      PrefetchHooks Function({bool dailyTaskId})
    >;
typedef $$HabitsTableCreateCompanionBuilder =
    HabitsCompanion Function({
      required String id,
      Value<String?> ownerId,
      required String title,
      Value<String?> description,
      required String category,
      required String status,
      Value<String?> preArchiveStatus,
      Value<double?> targetQuantity,
      Value<String?> quantityUnit,
      required String startDate,
      required String recurrenceType,
      required int selectedDaysMask,
      Value<int?> intervalDays,
      Value<String?> intervalAnchorDate,
      Value<int?> preferredTimeMinutes,
      Value<int?> expectedDurationMinutes,
      Value<int> remindersEnabled,
      Value<int?> reminderDaysMask,
      Value<int> reminderOffsetMinutes,
      required String timezone,
      required int createdAt,
      required int updatedAt,
      Value<int?> archivedAt,
      Value<String?> archivedLocalDate,
      Value<int?> deletedAt,
      Value<int> rowid,
    });
typedef $$HabitsTableUpdateCompanionBuilder =
    HabitsCompanion Function({
      Value<String> id,
      Value<String?> ownerId,
      Value<String> title,
      Value<String?> description,
      Value<String> category,
      Value<String> status,
      Value<String?> preArchiveStatus,
      Value<double?> targetQuantity,
      Value<String?> quantityUnit,
      Value<String> startDate,
      Value<String> recurrenceType,
      Value<int> selectedDaysMask,
      Value<int?> intervalDays,
      Value<String?> intervalAnchorDate,
      Value<int?> preferredTimeMinutes,
      Value<int?> expectedDurationMinutes,
      Value<int> remindersEnabled,
      Value<int?> reminderDaysMask,
      Value<int> reminderOffsetMinutes,
      Value<String> timezone,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> archivedAt,
      Value<String?> archivedLocalDate,
      Value<int?> deletedAt,
      Value<int> rowid,
    });

final class $$HabitsTableReferences
    extends BaseReferences<_$AppDatabase, $HabitsTable, HabitRow> {
  $$HabitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$HabitPauseHistoryTable, List<HabitPauseRow>>
  _habitPauseHistoryRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.habitPauseHistory,
        aliasName: 'habits__id__habit_pause_history__habit_id',
      );

  $$HabitPauseHistoryTableProcessedTableManager get habitPauseHistoryRefs {
    final manager = $$HabitPauseHistoryTableTableManager(
      $_db,
      $_db.habitPauseHistory,
    ).filter((f) => f.habitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _habitPauseHistoryRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$HabitsTableFilterComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preArchiveStatus => $composableBuilder(
    column: $table.preArchiveStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetQuantity => $composableBuilder(
    column: $table.targetQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurrenceType => $composableBuilder(
    column: $table.recurrenceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get selectedDaysMask => $composableBuilder(
    column: $table.selectedDaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intervalAnchorDate => $composableBuilder(
    column: $table.intervalAnchorDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get preferredTimeMinutes => $composableBuilder(
    column: $table.preferredTimeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedDurationMinutes => $composableBuilder(
    column: $table.expectedDurationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderDaysMask => $composableBuilder(
    column: $table.reminderDaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderOffsetMinutes => $composableBuilder(
    column: $table.reminderOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archivedLocalDate => $composableBuilder(
    column: $table.archivedLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> habitPauseHistoryRefs(
    Expression<bool> Function($$HabitPauseHistoryTableFilterComposer f) f,
  ) {
    final $$HabitPauseHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.habitPauseHistory,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitPauseHistoryTableFilterComposer(
            $db: $db,
            $table: $db.habitPauseHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HabitsTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preArchiveStatus => $composableBuilder(
    column: $table.preArchiveStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetQuantity => $composableBuilder(
    column: $table.targetQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrenceType => $composableBuilder(
    column: $table.recurrenceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get selectedDaysMask => $composableBuilder(
    column: $table.selectedDaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intervalAnchorDate => $composableBuilder(
    column: $table.intervalAnchorDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get preferredTimeMinutes => $composableBuilder(
    column: $table.preferredTimeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedDurationMinutes => $composableBuilder(
    column: $table.expectedDurationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderDaysMask => $composableBuilder(
    column: $table.reminderDaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderOffsetMinutes => $composableBuilder(
    column: $table.reminderOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedLocalDate => $composableBuilder(
    column: $table.archivedLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HabitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get preArchiveStatus => $composableBuilder(
    column: $table.preArchiveStatus,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetQuantity => $composableBuilder(
    column: $table.targetQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get recurrenceType => $composableBuilder(
    column: $table.recurrenceType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get selectedDaysMask => $composableBuilder(
    column: $table.selectedDaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get intervalAnchorDate => $composableBuilder(
    column: $table.intervalAnchorDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get preferredTimeMinutes => $composableBuilder(
    column: $table.preferredTimeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedDurationMinutes => $composableBuilder(
    column: $table.expectedDurationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderDaysMask => $composableBuilder(
    column: $table.reminderDaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderOffsetMinutes => $composableBuilder(
    column: $table.reminderOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get archivedLocalDate => $composableBuilder(
    column: $table.archivedLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> habitPauseHistoryRefs<T extends Object>(
    Expression<T> Function($$HabitPauseHistoryTableAnnotationComposer a) f,
  ) {
    final $$HabitPauseHistoryTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.habitPauseHistory,
          getReferencedColumn: (t) => t.habitId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$HabitPauseHistoryTableAnnotationComposer(
                $db: $db,
                $table: $db.habitPauseHistory,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$HabitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitsTable,
          HabitRow,
          $$HabitsTableFilterComposer,
          $$HabitsTableOrderingComposer,
          $$HabitsTableAnnotationComposer,
          $$HabitsTableCreateCompanionBuilder,
          $$HabitsTableUpdateCompanionBuilder,
          (HabitRow, $$HabitsTableReferences),
          HabitRow,
          PrefetchHooks Function({bool habitPauseHistoryRefs})
        > {
  $$HabitsTableTableManager(_$AppDatabase db, $HabitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> preArchiveStatus = const Value.absent(),
                Value<double?> targetQuantity = const Value.absent(),
                Value<String?> quantityUnit = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String> recurrenceType = const Value.absent(),
                Value<int> selectedDaysMask = const Value.absent(),
                Value<int?> intervalDays = const Value.absent(),
                Value<String?> intervalAnchorDate = const Value.absent(),
                Value<int?> preferredTimeMinutes = const Value.absent(),
                Value<int?> expectedDurationMinutes = const Value.absent(),
                Value<int> remindersEnabled = const Value.absent(),
                Value<int?> reminderDaysMask = const Value.absent(),
                Value<int> reminderOffsetMinutes = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<String?> archivedLocalDate = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitsCompanion(
                id: id,
                ownerId: ownerId,
                title: title,
                description: description,
                category: category,
                status: status,
                preArchiveStatus: preArchiveStatus,
                targetQuantity: targetQuantity,
                quantityUnit: quantityUnit,
                startDate: startDate,
                recurrenceType: recurrenceType,
                selectedDaysMask: selectedDaysMask,
                intervalDays: intervalDays,
                intervalAnchorDate: intervalAnchorDate,
                preferredTimeMinutes: preferredTimeMinutes,
                expectedDurationMinutes: expectedDurationMinutes,
                remindersEnabled: remindersEnabled,
                reminderDaysMask: reminderDaysMask,
                reminderOffsetMinutes: reminderOffsetMinutes,
                timezone: timezone,
                createdAt: createdAt,
                updatedAt: updatedAt,
                archivedAt: archivedAt,
                archivedLocalDate: archivedLocalDate,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> ownerId = const Value.absent(),
                required String title,
                Value<String?> description = const Value.absent(),
                required String category,
                required String status,
                Value<String?> preArchiveStatus = const Value.absent(),
                Value<double?> targetQuantity = const Value.absent(),
                Value<String?> quantityUnit = const Value.absent(),
                required String startDate,
                required String recurrenceType,
                required int selectedDaysMask,
                Value<int?> intervalDays = const Value.absent(),
                Value<String?> intervalAnchorDate = const Value.absent(),
                Value<int?> preferredTimeMinutes = const Value.absent(),
                Value<int?> expectedDurationMinutes = const Value.absent(),
                Value<int> remindersEnabled = const Value.absent(),
                Value<int?> reminderDaysMask = const Value.absent(),
                Value<int> reminderOffsetMinutes = const Value.absent(),
                required String timezone,
                required int createdAt,
                required int updatedAt,
                Value<int?> archivedAt = const Value.absent(),
                Value<String?> archivedLocalDate = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitsCompanion.insert(
                id: id,
                ownerId: ownerId,
                title: title,
                description: description,
                category: category,
                status: status,
                preArchiveStatus: preArchiveStatus,
                targetQuantity: targetQuantity,
                quantityUnit: quantityUnit,
                startDate: startDate,
                recurrenceType: recurrenceType,
                selectedDaysMask: selectedDaysMask,
                intervalDays: intervalDays,
                intervalAnchorDate: intervalAnchorDate,
                preferredTimeMinutes: preferredTimeMinutes,
                expectedDurationMinutes: expectedDurationMinutes,
                remindersEnabled: remindersEnabled,
                reminderDaysMask: reminderDaysMask,
                reminderOffsetMinutes: reminderOffsetMinutes,
                timezone: timezone,
                createdAt: createdAt,
                updatedAt: updatedAt,
                archivedAt: archivedAt,
                archivedLocalDate: archivedLocalDate,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$HabitsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({habitPauseHistoryRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (habitPauseHistoryRefs) db.habitPauseHistory,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (habitPauseHistoryRefs)
                    await $_getPrefetchedData<
                      HabitRow,
                      $HabitsTable,
                      HabitPauseRow
                    >(
                      currentTable: table,
                      referencedTable: $$HabitsTableReferences
                          ._habitPauseHistoryRefsTable(db),
                      managerFromTypedResult: (p0) => $$HabitsTableReferences(
                        db,
                        table,
                        p0,
                      ).habitPauseHistoryRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.habitId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$HabitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitsTable,
      HabitRow,
      $$HabitsTableFilterComposer,
      $$HabitsTableOrderingComposer,
      $$HabitsTableAnnotationComposer,
      $$HabitsTableCreateCompanionBuilder,
      $$HabitsTableUpdateCompanionBuilder,
      (HabitRow, $$HabitsTableReferences),
      HabitRow,
      PrefetchHooks Function({bool habitPauseHistoryRefs})
    >;
typedef $$HabitPauseHistoryTableCreateCompanionBuilder =
    HabitPauseHistoryCompanion Function({
      required String id,
      required String habitId,
      required int pausedAt,
      required String pausedLocalDate,
      Value<int?> resumedAt,
      Value<String?> resumedLocalDate,
      Value<String?> reason,
      Value<int> rowid,
    });
typedef $$HabitPauseHistoryTableUpdateCompanionBuilder =
    HabitPauseHistoryCompanion Function({
      Value<String> id,
      Value<String> habitId,
      Value<int> pausedAt,
      Value<String> pausedLocalDate,
      Value<int?> resumedAt,
      Value<String?> resumedLocalDate,
      Value<String?> reason,
      Value<int> rowid,
    });

final class $$HabitPauseHistoryTableReferences
    extends
        BaseReferences<_$AppDatabase, $HabitPauseHistoryTable, HabitPauseRow> {
  $$HabitPauseHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $HabitsTable _habitIdTable(_$AppDatabase db) =>
      db.habits.createAlias('habit_pause_history__habit_id__habits__id');

  $$HabitsTableProcessedTableManager get habitId {
    final $_column = $_itemColumn<String>('habit_id')!;

    final manager = $$HabitsTableTableManager(
      $_db,
      $_db.habits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_habitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HabitPauseHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $HabitPauseHistoryTable> {
  $$HabitPauseHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pausedLocalDate => $composableBuilder(
    column: $table.pausedLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resumedAt => $composableBuilder(
    column: $table.resumedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resumedLocalDate => $composableBuilder(
    column: $table.resumedLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  $$HabitsTableFilterComposer get habitId {
    final $$HabitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableFilterComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitPauseHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitPauseHistoryTable> {
  $$HabitPauseHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pausedLocalDate => $composableBuilder(
    column: $table.pausedLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resumedAt => $composableBuilder(
    column: $table.resumedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resumedLocalDate => $composableBuilder(
    column: $table.resumedLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  $$HabitsTableOrderingComposer get habitId {
    final $$HabitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableOrderingComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitPauseHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitPauseHistoryTable> {
  $$HabitPauseHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  GeneratedColumn<String> get pausedLocalDate => $composableBuilder(
    column: $table.pausedLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get resumedAt =>
      $composableBuilder(column: $table.resumedAt, builder: (column) => column);

  GeneratedColumn<String> get resumedLocalDate => $composableBuilder(
    column: $table.resumedLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  $$HabitsTableAnnotationComposer get habitId {
    final $$HabitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitsTableAnnotationComposer(
            $db: $db,
            $table: $db.habits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabitPauseHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitPauseHistoryTable,
          HabitPauseRow,
          $$HabitPauseHistoryTableFilterComposer,
          $$HabitPauseHistoryTableOrderingComposer,
          $$HabitPauseHistoryTableAnnotationComposer,
          $$HabitPauseHistoryTableCreateCompanionBuilder,
          $$HabitPauseHistoryTableUpdateCompanionBuilder,
          (HabitPauseRow, $$HabitPauseHistoryTableReferences),
          HabitPauseRow,
          PrefetchHooks Function({bool habitId})
        > {
  $$HabitPauseHistoryTableTableManager(
    _$AppDatabase db,
    $HabitPauseHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitPauseHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitPauseHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitPauseHistoryTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> habitId = const Value.absent(),
                Value<int> pausedAt = const Value.absent(),
                Value<String> pausedLocalDate = const Value.absent(),
                Value<int?> resumedAt = const Value.absent(),
                Value<String?> resumedLocalDate = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitPauseHistoryCompanion(
                id: id,
                habitId: habitId,
                pausedAt: pausedAt,
                pausedLocalDate: pausedLocalDate,
                resumedAt: resumedAt,
                resumedLocalDate: resumedLocalDate,
                reason: reason,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String habitId,
                required int pausedAt,
                required String pausedLocalDate,
                Value<int?> resumedAt = const Value.absent(),
                Value<String?> resumedLocalDate = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitPauseHistoryCompanion.insert(
                id: id,
                habitId: habitId,
                pausedAt: pausedAt,
                pausedLocalDate: pausedLocalDate,
                resumedAt: resumedAt,
                resumedLocalDate: resumedLocalDate,
                reason: reason,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$HabitPauseHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({habitId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (habitId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.habitId,
                                referencedTable:
                                    $$HabitPauseHistoryTableReferences
                                        ._habitIdTable(db),
                                referencedColumn:
                                    $$HabitPauseHistoryTableReferences
                                        ._habitIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HabitPauseHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitPauseHistoryTable,
      HabitPauseRow,
      $$HabitPauseHistoryTableFilterComposer,
      $$HabitPauseHistoryTableOrderingComposer,
      $$HabitPauseHistoryTableAnnotationComposer,
      $$HabitPauseHistoryTableCreateCompanionBuilder,
      $$HabitPauseHistoryTableUpdateCompanionBuilder,
      (HabitPauseRow, $$HabitPauseHistoryTableReferences),
      HabitPauseRow,
      PrefetchHooks Function({bool habitId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ResolutionsTableTableManager get resolutions =>
      $$ResolutionsTableTableManager(_db, _db.resolutions);
  $$ResolutionSchedulesTableTableManager get resolutionSchedules =>
      $$ResolutionSchedulesTableTableManager(_db, _db.resolutionSchedules);
  $$ResolutionMilestonesTableTableManager get resolutionMilestones =>
      $$ResolutionMilestonesTableTableManager(_db, _db.resolutionMilestones);
  $$ResolutionPauseHistoryTableTableManager get resolutionPauseHistory =>
      $$ResolutionPauseHistoryTableTableManager(
        _db,
        _db.resolutionPauseHistory,
      );
  $$ResolutionAuditEventsTableTableManager get resolutionAuditEvents =>
      $$ResolutionAuditEventsTableTableManager(_db, _db.resolutionAuditEvents);
  $$TargetProgressLogsTableTableManager get targetProgressLogs =>
      $$TargetProgressLogsTableTableManager(_db, _db.targetProgressLogs);
  $$DailyTasksTableTableManager get dailyTasks =>
      $$DailyTasksTableTableManager(_db, _db.dailyTasks);
  $$ActivityLogsTableTableManager get activityLogs =>
      $$ActivityLogsTableTableManager(_db, _db.activityLogs);
  $$HabitsTableTableManager get habits =>
      $$HabitsTableTableManager(_db, _db.habits);
  $$HabitPauseHistoryTableTableManager get habitPauseHistory =>
      $$HabitPauseHistoryTableTableManager(_db, _db.habitPauseHistory);
}
