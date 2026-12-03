import 'package:drift/drift.dart';

/// Core resolution table (`03-technical-and-domain-spec.md` §1.1).
@DataClassName('ResolutionRow')
class Resolutions extends Table {
  TextColumn get id => text()();
  TextColumn get ownerId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get motivation => text().nullable()();
  TextColumn get category => text().nullable()();
  TextColumn get priority => text().withDefault(const Constant('medium'))();
  TextColumn get status => text()();
  TextColumn get preArchiveStatus => text().nullable()();
  TextColumn get iconKey => text().nullable()();
  TextColumn get accentKey => text().nullable()();
  TextColumn get startDate => text().nullable()();
  TextColumn get endDate => text().nullable()();
  TextColumn get firstActivatedLocalDate => text().nullable()();
  TextColumn get timezone => text()();
  RealColumn get targetValue => real().nullable()();
  TextColumn get targetUnit => text().nullable()();
  RealColumn get achievedValue => real().withDefault(const Constant(0.0))();
  IntColumn get deadlineReminderDaysBefore => integer().nullable()();
  TextColumn get closureReason => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get closedAt => integer().nullable()();
  IntColumn get archivedAt => integer().nullable()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(trim(title)) BETWEEN 1 AND 120)',
    "CHECK (status = 'draft' OR (category IS NOT NULL AND start_date IS NOT NULL))",
    'CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)',
    'CHECK (target_value IS NULL OR target_value > 0)',
    'CHECK (achieved_value >= 0)',
  ];
}
