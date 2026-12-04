import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';

import 'v1_schema_snapshot.dart';
import 'v2_schema_snapshot.dart';

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('ra_migration_test_');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  Future<Set<String>> readSqliteMasterNames(
    AppDatabase db, {
    required String type,
  }) async {
    final rows = await db
        .customSelect(
          'SELECT name FROM sqlite_master WHERE type = ?;',
          variables: [Variable.withString(type)],
        )
        .get();
    return rows.map((r) => r.read<String>('name')).toSet();
  }

  group('AppDatabase genuine v1 -> v2 migration', () {
    test('upgrades an empty v1 SQLite database to v2 cleanly', () async {
      final dbFile = File('${tempDir.path}${Platform.pathSeparator}empty.db');

      final db = AppDatabase.forTesting(
        NativeDatabase(
          dbFile,
          setup: (rawDb) {
            if (rawDb.userVersion == 0) {
              rawDb.execute('PRAGMA foreign_keys = ON;');
              for (final sql in v1SchemaSqlStatements) {
                rawDb.execute(sql);
              }
              rawDb.execute('PRAGMA user_version = 1;');
            }
          },
        ),
      );

      final versionRow = await db
          .customSelect('PRAGMA user_version;')
          .getSingle();
      expect(versionRow.read<int>('user_version'), 4);

      final fkRow = await db.customSelect('PRAGMA foreign_keys;').getSingle();
      expect(fkRow.read<int>('foreign_keys'), 1);

      final tables = await readSqliteMasterNames(db, type: 'table');
      expect(
        tables,
        containsAll(<String>[
          'resolutions',
          'resolution_schedules',
          'resolution_milestones',
          'resolution_pause_history',
          'resolution_audit_events',
          'target_progress_logs',
          'daily_tasks',
          'activity_logs',
          'habits',
          'habit_pause_history',
        ]),
      );

      final indexes = await readSqliteMasterNames(db, type: 'index');
      expect(
        indexes,
        containsAll(<String>[
          'uq_daily_task_source_slot',
          'idx_daily_tasks_date_status',
          'idx_daily_tasks_source_date',
          'uq_activity_log_current_task',
          'idx_activity_logs_source_date',
          'idx_habits_status',
          'uq_habit_open_pause',
        ]),
      );

      // Verify newly created v2 tables are writable.
      await db
          .into(db.habits)
          .insert(
            HabitsCompanion.insert(
              id: 'habit-empty-upgrade',
              title: 'Morning Stretch',
              category: 'health_fitness',
              status: 'active',
              startDate: '2026-06-01',
              recurrenceType: 'daily',
              selectedDaysMask: 127,
              timezone: 'UTC',
              createdAt: 1000,
              updatedAt: 1000,
            ),
          );
      await db.close();

      // Reopen without setup hook and confirm data & v2 schema persisted.
      final reopened = AppDatabase.forTesting(NativeDatabase(dbFile));
      final reopenedVersion = await reopened
          .customSelect('PRAGMA user_version;')
          .getSingle();
      expect(reopenedVersion.read<int>('user_version'), 4);
      final habits = await reopened.select(reopened.habits).get();
      expect(habits.map((h) => h.id), ['habit-empty-upgrade']);
      await reopened.close();
    });

    test(
      'preserves populated v1 rows across all 6 tables and enforces v2 constraints',
      () async {
        final dbFile = File(
          '${tempDir.path}${Platform.pathSeparator}populated.db',
        );

        final db = AppDatabase.forTesting(
          NativeDatabase(
            dbFile,
            setup: (rawDb) {
              if (rawDb.userVersion == 0) {
                rawDb.execute('PRAGMA foreign_keys = ON;');
                for (final sql in v1SchemaSqlStatements) {
                  rawDb.execute(sql);
                }
                rawDb.execute('''
                  INSERT INTO resolutions (
                    id, title, category, priority, status, start_date, end_date,
                    first_activated_local_date, timezone, target_value, target_unit,
                    achieved_value, created_at, updated_at
                  ) VALUES (
                    'res-1', 'Read 12 Books', 'learning', 'high', 'active',
                    '2026-01-01', '2026-12-31', '2026-01-01', 'Asia/Kolkata',
                    12.0, 'books', 3.0, 1000, 2000
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO resolution_schedules (
                    id, resolution_id, recurrence_type, selected_days_mask,
                    daily_quantity, effective_from, created_at
                  ) VALUES (
                    'sched-1', 'res-1', 'daily', 127, 20.0, '2026-01-01', 1000
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO resolution_milestones (
                    id, resolution_id, title, sequence, is_completed, completed_at, created_at
                  ) VALUES (
                    'ms-1', 'res-1', 'Finish first 3 books', 0, 1, 1500, 1000
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO resolution_pause_history (
                    id, resolution_id, paused_at, paused_local_date,
                    resumed_at, resumed_local_date, reason, pause_policy, extended_days_applied
                  ) VALUES (
                    'pause-1', 'res-1', 1200, '2026-02-01',
                    1300, '2026-02-04', 'Travel', 'freeze_and_extend', 3
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO resolution_audit_events (
                    id, resolution_id, event_type, from_status, to_status, occurred_at
                  ) VALUES (
                    'aud-1', 'res-1', 'activated', 'draft', 'active', 1050
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO target_progress_logs (
                    id, resolution_id, delta_value, source_type, logged_local_date, created_at
                  ) VALUES (
                    'tpl-1', 'res-1', 3.0, 'manual', '2026-03-10', 1800
                  );
                ''');
                rawDb.execute('PRAGMA user_version = 1;');
              }
            },
          ),
        );

        // Verify all 6 v1 tables kept their exact rows after v1 -> v2 upgrade.
        final resRows = await db.select(db.resolutions).get();
        expect(resRows, hasLength(1));
        expect(resRows.single.id, 'res-1');
        expect(resRows.single.achievedValue, 3.0);

        expect(await db.select(db.resolutionSchedules).get(), hasLength(1));
        expect(await db.select(db.resolutionMilestones).get(), hasLength(1));
        expect(await db.select(db.resolutionPauseHistory).get(), hasLength(1));
        expect(await db.select(db.resolutionAuditEvents).get(), hasLength(1));
        expect(await db.select(db.targetProgressLogs).get(), hasLength(1));

        // Verify v2 daily_tasks + uq_daily_task_source_slot constraint.
        await db
            .into(db.dailyTasks)
            .insert(
              DailyTasksCompanion.insert(
                id: 'dt-1',
                sourceType: 'resolution',
                sourceId: 'res-1',
                localDate: '2026-06-15',
                titleSnapshot: 'Read 12 Books',
                status: 'not_started',
                timezone: 'Asia/Kolkata',
                createdAt: 5000,
                updatedAt: 5000,
              ),
            );
        await expectLater(
          db
              .into(db.dailyTasks)
              .insert(
                DailyTasksCompanion.insert(
                  id: 'dt-dup',
                  sourceType: 'resolution',
                  sourceId: 'res-1',
                  localDate: '2026-06-15',
                  titleSnapshot: 'Read 12 Books',
                  status: 'not_started',
                  timezone: 'Asia/Kolkata',
                  createdAt: 5001,
                  updatedAt: 5001,
                ),
              ),
          throwsA(isA<SqliteException>()),
        );

        // Verify v2 activity_logs: allows historical is_current = 0 rows and
        // enforces uq_activity_log_current_task for is_current = 1.
        await db
            .into(db.activityLogs)
            .insert(
              ActivityLogsCompanion.insert(
                id: 'log-hist',
                dailyTaskId: 'dt-1',
                sourceType: 'resolution',
                sourceId: 'res-1',
                loggedLocalDate: '2026-06-15',
                eventType: 'partially_completed',
                isCurrent: const Value(0),
                timezone: 'Asia/Kolkata',
                occurredAt: 5100,
                createdAt: 5100,
              ),
            );
        await db
            .into(db.activityLogs)
            .insert(
              ActivityLogsCompanion.insert(
                id: 'log-curr',
                dailyTaskId: 'dt-1',
                sourceType: 'resolution',
                sourceId: 'res-1',
                loggedLocalDate: '2026-06-15',
                eventType: 'completed',
                isCurrent: const Value(1),
                supersedesLogId: const Value('log-hist'),
                timezone: 'Asia/Kolkata',
                occurredAt: 5200,
                createdAt: 5200,
              ),
            );
        await expectLater(
          db
              .into(db.activityLogs)
              .insert(
                ActivityLogsCompanion.insert(
                  id: 'log-curr-dup',
                  dailyTaskId: 'dt-1',
                  sourceType: 'resolution',
                  sourceId: 'res-1',
                  loggedLocalDate: '2026-06-15',
                  eventType: 'reverted',
                  isCurrent: const Value(1),
                  timezone: 'Asia/Kolkata',
                  occurredAt: 5300,
                  createdAt: 5300,
                ),
              ),
          throwsA(isA<SqliteException>()),
        );

        // Verify uq_habit_open_pause & ON DELETE CASCADE on habit_pause_history.
        await db
            .into(db.habits)
            .insert(
              HabitsCompanion.insert(
                id: 'hab-1',
                title: 'Meditate',
                category: 'mindfulness',
                status: 'paused',
                startDate: '2026-06-01',
                recurrenceType: 'daily',
                selectedDaysMask: 127,
                timezone: 'Asia/Kolkata',
                createdAt: 6000,
                updatedAt: 6000,
              ),
            );
        await db
            .into(db.habitPauseHistory)
            .insert(
              HabitPauseHistoryCompanion.insert(
                id: 'hp-open-1',
                habitId: 'hab-1',
                pausedAt: 6100,
                pausedLocalDate: '2026-06-10',
              ),
            );
        await expectLater(
          db
              .into(db.habitPauseHistory)
              .insert(
                HabitPauseHistoryCompanion.insert(
                  id: 'hp-open-dup',
                  habitId: 'hab-1',
                  pausedAt: 6200,
                  pausedLocalDate: '2026-06-11',
                ),
              ),
          throwsA(isA<SqliteException>()),
        );

        await db.close();

        // Reopen database and confirm preserved v1 + new v2 records + cascade delete.
        final reopened = AppDatabase.forTesting(NativeDatabase(dbFile));
        expect(
          (await reopened.select(reopened.resolutions).get()).single.title,
          'Read 12 Books',
        );
        expect(await reopened.select(reopened.dailyTasks).get(), hasLength(1));
        expect(
          await reopened.select(reopened.activityLogs).get(),
          hasLength(2),
        );

        // Deleting parent habit cascades to habit_pause_history.
        await (reopened.delete(
          reopened.habits,
        )..where((t) => t.id.equals('hab-1'))).go();
        expect(
          await reopened.select(reopened.habitPauseHistory).get(),
          isEmpty,
        );

        await reopened.close();
      },
    );

    test(
      'upgrades populated v2 SQLite database cleanly to v3 and enforces new constraints',
      () async {
        final dbFile = File(
          '${tempDir.path}${Platform.pathSeparator}populated_v2.db',
        );

        final db = AppDatabase.forTesting(
          NativeDatabase(
            dbFile,
            setup: (rawDb) {
              if (rawDb.userVersion == 0) {
                rawDb.execute('PRAGMA foreign_keys = ON;');
                for (final sql in v2SchemaSqlStatements) {
                  rawDb.execute(sql);
                }
                rawDb.execute('''
                  INSERT INTO resolutions (
                    id, title, category, priority, status, start_date, timezone,
                    created_at, updated_at
                  ) VALUES (
                    'res-v2-1', 'Practice Piano', 'learning', 'high', 'active',
                    '2026-06-01', 'Asia/Kolkata', 1000, 1000
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO daily_tasks (
                    id, source_type, source_id, local_date, title_snapshot,
                    status, timezone, created_at, updated_at
                  ) VALUES (
                    'dt-v2-1', 'resolution', 'res-v2-1', '2026-06-15',
                    'Practice Piano', 'completed', 'Asia/Kolkata', 1000, 2000
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO activity_logs (
                    id, daily_task_id, source_type, source_id, logged_local_date,
                    event_type, is_current, timezone, occurred_at, created_at
                  ) VALUES (
                    'log-v2-1', 'dt-v2-1', 'resolution', 'res-v2-1', '2026-06-15',
                    'partially_completed', 0, 'Asia/Kolkata', 1500, 1500
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO activity_logs (
                    id, daily_task_id, source_type, source_id, logged_local_date,
                    event_type, supersedes_log_id, is_current, timezone,
                    occurred_at, created_at
                  ) VALUES (
                    'log-v2-2', 'dt-v2-1', 'resolution', 'res-v2-1', '2026-06-15',
                    'completed', 'log-v2-1', 1, 'Asia/Kolkata', 2000, 2000
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO habits (
                    id, title, category, status, start_date, recurrence_type,
                    selected_days_mask, interval_days, timezone, created_at, updated_at
                  ) VALUES (
                    'hab-v2-1', 'Stretch', 'health_fitness', 'paused',
                    '2026-06-01', 'custom_interval', 127, 2, 'Asia/Kolkata', 1000, 2000
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO habit_pause_history (
                    id, habit_id, paused_at, paused_local_date, resumed_at,
                    resumed_local_date, reason
                  ) VALUES (
                    'hp-v2-1', 'hab-v2-1', 1200, '2026-06-05', 1400,
                    '2026-06-07', 'Travel'
                  );
                ''');
                rawDb.execute('PRAGMA user_version = 2;');
              }
            },
          ),
        );

        final versionRow = await db
            .customSelect('PRAGMA user_version;')
            .getSingle();
        expect(versionRow.read<int>('user_version'), 4);

        // Verify all existing v1 and v2 rows survived v2 -> v3 upgrade.
        expect((await db.select(db.resolutions).get()).single.id, 'res-v2-1');
        expect((await db.select(db.dailyTasks).get()).single.id, 'dt-v2-1');
        expect(await db.select(db.activityLogs).get(), hasLength(2));
        expect((await db.select(db.habits).get()).single.id, 'hab-v2-1');
        expect(
          (await db.select(db.habitPauseHistory).get()).single.id,
          'hp-v2-1',
        );

        // Verify new v3 constraints are actively enforced post-upgrade.
        await expectLater(
          db
              .into(db.dailyTasks)
              .insert(
                DailyTasksCompanion.insert(
                  id: 'bad-status',
                  sourceType: 'resolution',
                  sourceId: 'res-v2-1',
                  localDate: '2026-06-16',
                  titleSnapshot: 'Invalid Status',
                  status: 'unknown_status',
                  timezone: 'Asia/Kolkata',
                  createdAt: 3000,
                  updatedAt: 3000,
                ),
              ),
          throwsA(isA<SqliteException>()),
        );
        await expectLater(
          db
              .into(db.habits)
              .insert(
                HabitsCompanion.insert(
                  id: 'bad-interval',
                  title: 'Missing Interval',
                  category: 'health_fitness',
                  status: 'active',
                  startDate: '2026-06-01',
                  recurrenceType: 'custom_interval',
                  selectedDaysMask: 127,
                  timezone: 'Asia/Kolkata',
                  createdAt: 3000,
                  updatedAt: 3000,
                ),
              ),
          throwsA(isA<SqliteException>()),
        );
        await expectLater(
          db
              .into(db.habitPauseHistory)
              .insert(
                HabitPauseHistoryCompanion.insert(
                  id: 'bad-pause-dates',
                  habitId: 'hab-v2-1',
                  pausedAt: 4000,
                  pausedLocalDate: '2026-06-12',
                  resumedAt: const Value(5000),
                  resumedLocalDate: const Value('2026-06-11'),
                ),
              ),
          throwsA(isA<SqliteException>()),
        );

        await db.close();

        final reopened = AppDatabase.forTesting(NativeDatabase(dbFile));
        expect(
          (await reopened.customSelect('PRAGMA user_version;').getSingle())
              .read<int>('user_version'),
          4,
        );
        expect(
          await reopened.select(reopened.activityLogs).get(),
          hasLength(2),
        );
        await reopened.close();
      },
    );

    test(
      'Scenario G: forced failure mid-migration rolls back transaction leaving v2 intact',
      () async {
        final dbFile = File(
          '${tempDir.path}${Platform.pathSeparator}rollback_v2.db',
        );

        // Step 1: Initialize genuine v2 DB containing pre-existing valid rows PLUS
        // a v2-legal habit_pause_history row whose inverted resume date triggers a
        // real constraint failure near the end of _migrateV2ToV3 (after daily_tasks
        // and activity_logs have already been recreated inside the transaction).
        final failingDb = AppDatabase.forTesting(
          NativeDatabase(
            dbFile,
            setup: (rawDb) {
              if (rawDb.userVersion == 0) {
                rawDb.execute('PRAGMA foreign_keys = ON;');
                for (final sql in v2SchemaSqlStatements) {
                  rawDb.execute(sql);
                }
                rawDb.execute('''
                  INSERT INTO resolutions (
                    id, title, category, priority, status, start_date, timezone,
                    created_at, updated_at
                  ) VALUES (
                    'res-keep', 'Keep Intact', 'learning', 'medium', 'active',
                    '2026-06-01', 'Asia/Kolkata', 1000, 1000
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO daily_tasks (
                    id, source_type, source_id, local_date, title_snapshot,
                    status, timezone, created_at, updated_at
                  ) VALUES (
                    'dt-keep', 'resolution', 'res-keep', '2026-06-15',
                    'Keep Intact', 'completed', 'Asia/Kolkata', 1000, 2000
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO habits (
                    id, title, category, status, start_date, recurrence_type,
                    selected_days_mask, timezone, created_at, updated_at
                  ) VALUES (
                    'hab-keep', 'Hydrate', 'health_fitness', 'active',
                    '2026-06-01', 'daily', 127, 'Asia/Kolkata', 1000, 1000
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO habit_pause_history (
                    id, habit_id, paused_at, paused_local_date, resumed_at,
                    resumed_local_date
                  ) VALUES (
                    'hp-bad-v2', 'hab-keep', 2000, '2026-06-12', 2500, '2026-06-10'
                  );
                ''');
                rawDb.execute('PRAGMA user_version = 2;');
              }
            },
          ),
        );

        await expectLater(
          failingDb.customSelect('SELECT 1;').get(),
          throwsA(isA<SqliteException>()),
        );
        await failingDb.close();

        // Step 2: Verify via raw sqlite3 setup callback that SQLite rolled back the
        // transaction completely (user_version == 2, no leftover temp tables, all
        // original rows preserved), then repair the v2 row and confirm clean upgrade.
        late int rolledBackVersion;
        late Set<String> rolledBackTables;
        late int preservedTaskCount;
        late int preservedPauseCount;

        final recoveredDb = AppDatabase.forTesting(
          NativeDatabase(
            dbFile,
            setup: (rawDb) {
              rolledBackVersion = rawDb.userVersion;
              final tableResult = rawDb.select(
                "SELECT name FROM sqlite_master WHERE type = 'table';",
              );
              rolledBackTables = tableResult
                  .map((r) => r['name'] as String)
                  .toSet();
              preservedTaskCount =
                  rawDb
                          .select('SELECT COUNT(*) AS c FROM daily_tasks;')
                          .single['c']
                      as int;
              preservedPauseCount =
                  rawDb
                          .select(
                            'SELECT COUNT(*) AS c FROM habit_pause_history;',
                          )
                          .single['c']
                      as int;

              // Repair the bad v2 row before Drift runs v2 -> v3 upgrade again.
              rawDb.execute(
                "UPDATE habit_pause_history SET resumed_local_date = '2026-06-13' "
                "WHERE id = 'hp-bad-v2';",
              );
            },
          ),
        );

        // Confirm migration retries & upgrades cleanly after fault resolution.
        final recoveredVersion = await recoveredDb
            .customSelect('PRAGMA user_version;')
            .getSingle();
        expect(rolledBackVersion, 2);
        expect(rolledBackTables.contains('daily_tasks_v3'), isFalse);
        expect(rolledBackTables.contains('habits_v3'), isFalse);
        expect(
          rolledBackTables.contains('_migration_activity_logs_backup'),
          isFalse,
        );
        expect(
          rolledBackTables.contains('_migration_habit_pause_backup'),
          isFalse,
        );
        expect(preservedTaskCount, 1);
        expect(preservedPauseCount, 1);

        expect(recoveredVersion.read<int>('user_version'), 4);
        expect(
          (await recoveredDb.select(recoveredDb.dailyTasks).get()).single.id,
          'dt-keep',
        );
        await recoveredDb.close();
      },
    );
  });
}
