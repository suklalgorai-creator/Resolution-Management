import 'package:drift/drift.dart';

import 'daily_tasks_table.dart';

/// Immutable factual activity execution logs (`Phase 5.1` + `Phase 5.1.1 v3`).
/// Multiple historical logs (`is_current = 0`) are preserved per task;
/// `uq_activity_log_current_task` enforces at most one `is_current = 1` row.
@DataClassName('ActivityLogRow')
class ActivityLogs extends Table {
  TextColumn get id => text()();
  TextColumn get dailyTaskId =>
      text().references(DailyTasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get sourceType => text()();
  TextColumn get sourceId => text()();
  TextColumn get loggedLocalDate => text()();
  TextColumn get eventType => text()();
  RealColumn get actualQuantity => real().nullable()();
  TextColumn get quantityUnit => text().nullable()();
  IntColumn get actualDurationMinutes => integer().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get supersedesLogId => text().nullable()();
  IntColumn get isCurrent => integer().withDefault(const Constant(1))();
  TextColumn get timezone => text()();
  IntColumn get occurredAt => integer()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (source_type IN ('resolution', 'habit'))",
    "CHECK (logged_local_date LIKE '____-__-__')",
    "CHECK (event_type IN ('completed', 'partially_completed', 'intentionally_skipped', 'missed', 'reverted'))",
    'CHECK (actual_quantity IS NULL OR actual_quantity >= 0)',
    'CHECK (actual_duration_minutes IS NULL OR actual_duration_minutes >= 0)',
    'CHECK (is_current IN (0, 1))',
    'CHECK (length(trim(timezone)) >= 1)',
    'CHECK (supersedes_log_id IS NULL OR supersedes_log_id != id)',
    'FOREIGN KEY (supersedes_log_id) REFERENCES activity_logs (id)',
  ];
}
