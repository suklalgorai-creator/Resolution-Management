import 'package:drift/drift.dart';

/// Everyday Habit definition table (`Phase 5.1` + `Phase 5.1.1 v3` constraints).
@DataClassName('HabitRow')
class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get ownerId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get category => text()();
  TextColumn get status => text()();
  TextColumn get preArchiveStatus => text().nullable()();
  RealColumn get targetQuantity => real().nullable()();
  TextColumn get quantityUnit => text().nullable()();
  TextColumn get startDate => text()();
  TextColumn get recurrenceType => text()();
  IntColumn get selectedDaysMask => integer()();
  IntColumn get intervalDays => integer().nullable()();
  TextColumn get intervalAnchorDate => text().nullable()();
  IntColumn get preferredTimeMinutes => integer().nullable()();
  IntColumn get expectedDurationMinutes => integer().nullable()();
  IntColumn get remindersEnabled => integer().withDefault(const Constant(0))();
  IntColumn get reminderDaysMask => integer().nullable()();
  IntColumn get reminderOffsetMinutes =>
      integer().withDefault(const Constant(0))();
  TextColumn get timezone => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get archivedAt => integer().nullable()();
  TextColumn get archivedLocalDate => text().nullable()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(trim(title)) BETWEEN 1 AND 120)',
    "CHECK (category IN ('health_fitness', 'mindfulness', 'learning', 'productivity', 'finance', 'lifestyle', 'other'))",
    "CHECK (status IN ('active', 'paused', 'archived'))",
    "CHECK (pre_archive_status IS NULL OR pre_archive_status IN ('active', 'paused'))",
    'CHECK (target_quantity IS NULL OR target_quantity > 0)',
    "CHECK (start_date LIKE '____-__-__')",
    "CHECK (recurrence_type IN ('daily', 'selected_weekdays', 'custom_interval'))",
    'CHECK (interval_days IS NULL OR interval_days >= 1)',
    "CHECK (recurrence_type != 'custom_interval' OR (interval_days IS NOT NULL AND interval_days >= 1))",
    "CHECK (interval_anchor_date IS NULL OR interval_anchor_date LIKE '____-__-__')",
    'CHECK (preferred_time_minutes IS NULL OR (preferred_time_minutes BETWEEN 0 AND 1439))',
    'CHECK (expected_duration_minutes IS NULL OR expected_duration_minutes > 0)',
    'CHECK (length(trim(timezone)) >= 1)',
    "CHECK (archived_local_date IS NULL OR (archived_local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' AND strftime('%Y-%m-%d', archived_local_date) IS archived_local_date))",
  ];
}
