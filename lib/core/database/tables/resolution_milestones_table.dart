import 'package:drift/drift.dart';

import 'resolutions_table.dart';

/// Ordered checklist milestones attached optionally to a resolution.
@DataClassName('ResolutionMilestoneRow')
class ResolutionMilestones extends Table {
  TextColumn get id => text()();
  TextColumn get resolutionId =>
      text().references(Resolutions, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  IntColumn get sequence => integer()();
  IntColumn get isCompleted => integer().withDefault(const Constant(0))();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(trim(title)) >= 1)',
    'CHECK (sequence >= 0)',
  ];
}
