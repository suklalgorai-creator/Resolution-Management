import 'package:drift/drift.dart';

import 'resolutions_table.dart';

/// Reversible target progress attribution entries.
@DataClassName('TargetProgressLogRow')
class TargetProgressLogs extends Table {
  TextColumn get id => text()();
  TextColumn get resolutionId =>
      text().references(Resolutions, #id, onDelete: KeyAction.cascade)();
  RealColumn get deltaValue => real()();
  TextColumn get sourceType => text()();
  TextColumn get sourceActivityLogId => text().nullable()();
  TextColumn get loggedLocalDate => text()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
