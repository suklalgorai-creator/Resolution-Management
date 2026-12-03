import 'package:drift/drift.dart';

import 'resolutions_table.dart';

/// Effective-dated schedule versions (`BR-05`, `BR-18`).
@DataClassName('ResolutionScheduleRow')
class ResolutionSchedules extends Table {
  TextColumn get id => text()();
  TextColumn get resolutionId =>
      text().references(Resolutions, #id, onDelete: KeyAction.cascade)();
  TextColumn get recurrenceType => text()();
  IntColumn get selectedDaysMask => integer()();
  IntColumn get intervalDays => integer().nullable()();
  TextColumn get intervalAnchorDate => text().nullable()();
  IntColumn get weeklyTargetCount => integer().nullable()();
  IntColumn get preferredTimeMinutes => integer().nullable()();
  IntColumn get expectedDurationMinutes => integer().nullable()();
  RealColumn get dailyQuantity => real().nullable()();
  IntColumn get remindersEnabled => integer().withDefault(const Constant(0))();
  IntColumn get reminderDaysMask => integer().nullable()();
  IntColumn get reminderOffsetMinutes =>
      integer().withDefault(const Constant(0))();
  TextColumn get effectiveFrom => text()();
  TextColumn get effectiveTo => text().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (effective_to IS NULL OR effective_to >= effective_from)',
    'CHECK (interval_days IS NULL OR interval_days >= 1)',
    'CHECK (weekly_target_count IS NULL OR (weekly_target_count BETWEEN 1 AND 7))',
    'CHECK (preferred_time_minutes IS NULL OR (preferred_time_minutes BETWEEN 0 AND 1439))',
    'CHECK (expected_duration_minutes IS NULL OR expected_duration_minutes > 0)',
    'CHECK (daily_quantity IS NULL OR daily_quantity > 0)',
  ];
}
