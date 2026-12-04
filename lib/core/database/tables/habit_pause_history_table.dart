import 'package:drift/drift.dart';

import 'habits_table.dart';

/// Pause and resume history for Habits (`Phase 5.1` + `Phase 5.1.1 v3`).
@DataClassName('HabitPauseRow')
class HabitPauseHistory extends Table {
  TextColumn get id => text()();
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();
  IntColumn get pausedAt => integer()();
  TextColumn get pausedLocalDate => text()();
  IntColumn get resumedAt => integer().nullable()();
  TextColumn get resumedLocalDate => text().nullable()();
  TextColumn get reason => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (paused_local_date LIKE '____-__-__')",
    "CHECK (resumed_local_date IS NULL OR resumed_local_date LIKE '____-__-__')",
    'CHECK ((resumed_at IS NULL AND resumed_local_date IS NULL) OR (resumed_at IS NOT NULL AND resumed_local_date IS NOT NULL))',
    'CHECK (resumed_at IS NULL OR resumed_at >= paused_at)',
    'CHECK (resumed_local_date IS NULL OR resumed_local_date >= paused_local_date)',
  ];
}
