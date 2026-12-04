import 'package:drift/drift.dart';

/// Scheduled daily task plan rows (`Phase 5.1` + `Phase 5.1.1 v3` constraints).
@DataClassName('DailyTaskRow')
class DailyTasks extends Table {
  TextColumn get id => text()();
  TextColumn get sourceType => text()();
  TextColumn get sourceId => text()();
  TextColumn get scheduleVersionId => text().nullable()();
  TextColumn get localDate => text()();
  IntColumn get slotIndex => integer().withDefault(const Constant(0))();
  TextColumn get titleSnapshot => text()();
  TextColumn get categorySnapshot => text().nullable()();
  IntColumn get preferredTimeMinutes => integer().nullable()();
  IntColumn get expectedDurationMinutes => integer().nullable()();
  RealColumn get plannedQuantity => real().nullable()();
  TextColumn get quantityUnit => text().nullable()();
  TextColumn get status => text()();
  TextColumn get timezone => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (source_type IN ('resolution', 'habit'))",
    "CHECK (local_date LIKE '____-__-__')",
    'CHECK (slot_index >= 0)',
    'CHECK (length(trim(title_snapshot)) >= 1)',
    'CHECK (preferred_time_minutes IS NULL OR (preferred_time_minutes BETWEEN 0 AND 1439))',
    'CHECK (expected_duration_minutes IS NULL OR expected_duration_minutes > 0)',
    'CHECK (planned_quantity IS NULL OR planned_quantity > 0)',
    "CHECK (status IN ('not_started', 'in_progress', 'completed', 'partially_completed', 'missed', 'intentionally_skipped'))",
    'CHECK (length(trim(timezone)) >= 1)',
  ];
}
