import 'package:drift/drift.dart';

import 'resolutions_table.dart';

/// Pause and resume history (`BR-04`, `BR-09`, `BR-10`).
@DataClassName('ResolutionPauseRow')
class ResolutionPauseHistory extends Table {
  TextColumn get id => text()();
  TextColumn get resolutionId =>
      text().references(Resolutions, #id, onDelete: KeyAction.cascade)();
  IntColumn get pausedAt => integer()();
  TextColumn get pausedLocalDate => text()();
  IntColumn get resumedAt => integer().nullable()();
  TextColumn get resumedLocalDate => text().nullable()();
  TextColumn get reason => text().nullable()();
  TextColumn get pausePolicy => text()();
  IntColumn get resumeNudgeAt => integer().nullable()();
  IntColumn get extendedDaysApplied =>
      integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (extended_days_applied >= 0)'];
}
