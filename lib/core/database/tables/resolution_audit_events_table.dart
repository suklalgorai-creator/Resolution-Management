import 'package:drift/drift.dart';

import 'resolutions_table.dart';

/// Immutable lifecycle and plan-revision audit trail (`BR-10`, `BR-11`).
@DataClassName('ResolutionAuditEventRow')
class ResolutionAuditEvents extends Table {
  TextColumn get id => text()();
  TextColumn get resolutionId =>
      text().references(Resolutions, #id, onDelete: KeyAction.cascade)();
  TextColumn get eventType => text()();
  TextColumn get fromStatus => text().nullable()();
  TextColumn get toStatus => text()();
  TextColumn get metadataJson => text().nullable()();
  IntColumn get occurredAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
