import 'package:drift/drift.dart';

import 'habits_table.dart';

/// Pause and resume history for Habits (`Phase 5.1`, `v2` schema).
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
}
