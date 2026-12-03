import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';

import 'v1_schema_snapshot.dart';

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
      expect(versionRow.read<int>('user_version'), 2);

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
      expect(reopenedVersion.read<int>('user_version'), 2);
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
  });
}
