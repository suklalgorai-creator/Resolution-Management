import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:resolution_assistant/features/habits/data/repositories/drift_habit_repository.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';

import 'v1_schema_snapshot.dart';
import 'v2_schema_snapshot.dart';
import 'v3_schema_snapshot.dart';

Future<Set<String>> _readHabitColumns(AppDatabase db) async {
  final rows = await db.customSelect("PRAGMA table_info('habits');").get();
  return rows.map((r) => r.read<String>('name')).toSet();
}

Future<void> _assertArchivedLocalDateCheck(
  AppDatabase db, {
  required String prefix,
}) async {
  for (final invalidDate in const [
    'abcd-ef-gh',
    '2026-13-01',
    '2026-04-31',
    '2026-02-30',
    '2026-02-29',
    '2100-02-29',
    '2026-6-1',
  ]) {
    await expectLater(
      db
          .into(db.habits)
          .insert(
            HabitsCompanion.insert(
              id: '$prefix-bad-$invalidDate',
              title: 'Invalid Date Check',
              category: 'health_fitness',
              status: 'archived',
              preArchiveStatus: const Value('active'),
              startDate: '2026-01-01',
              recurrenceType: 'daily',
              selectedDaysMask: 127,
              timezone: 'UTC',
              createdAt: 1000,
              updatedAt: 1000,
              archivedAt: const Value(2000),
              archivedLocalDate: Value(invalidDate),
            ),
          ),
      throwsA(isA<SqliteException>()),
      reason: 'SQLite CHECK must reject invalid date "$invalidDate"',
    );
  }

  await db
      .into(db.habits)
      .insert(
        HabitsCompanion.insert(
          id: '$prefix-leap-ok',
          title: 'Leap Day Archive',
          category: 'health_fitness',
          status: 'archived',
          preArchiveStatus: const Value('active'),
          startDate: '2024-01-01',
          recurrenceType: 'daily',
          selectedDaysMask: 127,
          timezone: 'UTC',
          createdAt: 1000,
          updatedAt: 2000,
          archivedAt: const Value(2000),
          archivedLocalDate: const Value('2024-02-29'),
        ),
      );
}

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('ra_v4_migration_');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('Phase 5.4 Batch 5 — Schema v4 creation, upgrades & rollback', () {
    test(
      'fresh v4 onCreate creates archived_local_date and enforces strict date CHECKs',
      () async {
        final dbFile = File('${tempDir.path}${Platform.pathSeparator}fresh.db');
        final db = AppDatabase.forTesting(NativeDatabase(dbFile));
        addTearDown(db.close);

        expect(
          (await db.customSelect('PRAGMA user_version;').getSingle()).read<int>(
            'user_version',
          ),
          4,
        );
        expect(
          (await db.customSelect('PRAGMA foreign_keys;').getSingle()).read<int>(
            'foreign_keys',
          ),
          1,
        );
        expect(await _readHabitColumns(db), contains('archived_local_date'));
        await _assertArchivedLocalDateCheck(db, prefix: 'fresh');
      },
    );

    test(
      'upgrades genuine populated v3 database cleanly to v4 keeping legacy archived_local_date NULL and enforcing CHECKs',
      () async {
        final dbFile = File('${tempDir.path}${Platform.pathSeparator}v3.db');
        final db = AppDatabase.forTesting(
          NativeDatabase(
            dbFile,
            setup: (rawDb) {
              if (rawDb.userVersion == 0) {
                rawDb.execute('PRAGMA foreign_keys = ON;');
                for (final sql in v3SchemaSqlStatements) {
                  rawDb.execute(sql);
                }
                rawDb.execute('''
                  INSERT INTO resolutions (
                    id, title, category, priority, status, start_date, timezone,
                    created_at, updated_at
                  ) VALUES (
                    'res-v3', 'Write Docs', 'learning', 'medium', 'active',
                    '2026-06-01', 'Asia/Kolkata', 1000, 1000
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO habits (
                    id, title, category, status, pre_archive_status, start_date,
                    recurrence_type, selected_days_mask, timezone, created_at,
                    updated_at, archived_at
                  ) VALUES
                    ('hab-v3-active', 'Run', 'health_fitness', 'active', NULL, '2026-06-01', 'daily', 127, 'Asia/Kolkata', 1000, 1000, NULL),
                    ('hab-v3-paused', 'Read', 'learning', 'paused', NULL, '2026-06-01', 'daily', 127, 'Asia/Kolkata', 1000, 2000, NULL),
                    ('hab-v3-archived', 'Old Habit', 'other', 'archived', 'active', '2026-05-01', 'daily', 127, 'Asia/Kolkata', 1000, 3000, 3000);
                ''');
                rawDb.execute('''
                  INSERT INTO habit_pause_history (
                    id, habit_id, paused_at, paused_local_date
                  ) VALUES (
                    'hp-v3-open', 'hab-v3-paused', 2000, '2026-06-10'
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO daily_tasks (
                    id, source_type, source_id, local_date, title_snapshot,
                    status, timezone, created_at, updated_at
                  ) VALUES (
                    'dt-v3-1', 'habit', 'hab-v3-active', '2026-06-14', 'Run',
                    'completed', 'Asia/Kolkata', 1000, 1500
                  );
                ''');
                rawDb.execute('''
                  INSERT INTO activity_logs (
                    id, daily_task_id, source_type, source_id, logged_local_date,
                    event_type, is_current, timezone, occurred_at, created_at
                  ) VALUES (
                    'al-v3-1', 'dt-v3-1', 'habit', 'hab-v3-active', '2026-06-14',
                    'completed', 1, 'Asia/Kolkata', 1500, 1500
                  );
                ''');
                rawDb.execute('PRAGMA user_version = 3;');
              }
            },
          ),
        );

        expect(
          (await db.customSelect('PRAGMA user_version;').getSingle()).read<int>(
            'user_version',
          ),
          4,
        );
        expect(
          (await db.customSelect('PRAGMA foreign_keys;').getSingle()).read<int>(
            'foreign_keys',
          ),
          1,
        );
        expect(await _readHabitColumns(db), contains('archived_local_date'));

        final habitRepo = DriftHabitRepository(HabitLocalDataSource(db));
        final legacyArchived = await habitRepo.getHabitById('hab-v3-archived');
        expect(legacyArchived?.archivedAtUtcMillis, 3000);
        expect(legacyArchived?.archivedLocalDate, isNull);

        final snapshots = await habitRepo.getRolloverSnapshotsByIds(const {
          'hab-v3-archived',
          'hab-v3-paused',
        });
        expect(snapshots['hab-v3-archived']?.archivedLocalDate, isNull);
        expect(snapshots['hab-v3-archived']?.archivedAtUtcMillis, 3000);
        expect(
          snapshots['hab-v3-paused']?.pauseHistory.single.id,
          'hp-v3-open',
        );

        expect(await db.select(db.dailyTasks).get(), hasLength(1));
        expect(await db.select(db.activityLogs).get(), hasLength(1));

        await _assertArchivedLocalDateCheck(db, prefix: 'v3');
        await db.close();

        final reopened = AppDatabase.forTesting(NativeDatabase(dbFile));
        addTearDown(reopened.close);
        expect(
          (await reopened.select(reopened.habits).get()).map((h) => h.id),
          containsAll(['hab-v3-active', 'hab-v3-paused', 'hab-v3-archived']),
        );
      },
    );

    test(
      'multi-step v1 -> v4 and v2 -> v4 paths terminate with archived_local_date and strict CHECKs',
      () async {
        final v1File = File('${tempDir.path}${Platform.pathSeparator}v1_v4.db');
        final db1 = AppDatabase.forTesting(
          NativeDatabase(
            v1File,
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
        await _assertArchivedLocalDateCheck(db1, prefix: 'v1');
        expect(
          (await db1.customSelect('PRAGMA user_version;').getSingle())
              .read<int>('user_version'),
          4,
        );
        await db1.close();

        final v2File = File('${tempDir.path}${Platform.pathSeparator}v2_v4.db');
        final db2 = AppDatabase.forTesting(
          NativeDatabase(
            v2File,
            setup: (rawDb) {
              if (rawDb.userVersion == 0) {
                rawDb.execute('PRAGMA foreign_keys = ON;');
                for (final sql in v2SchemaSqlStatements) {
                  rawDb.execute(sql);
                }
                rawDb.execute('PRAGMA user_version = 2;');
              }
            },
          ),
        );
        await _assertArchivedLocalDateCheck(db2, prefix: 'v2');
        expect(
          (await db2.customSelect('PRAGMA user_version;').getSingle())
              .read<int>('user_version'),
          4,
        );
        await db2.close();
      },
    );

    test(
      'v3 -> v4 failure mid-migration rolls back ALTER TABLE leaving v3 intact and retries cleanly to v4',
      () async {
        final dbFile = File(
          '${tempDir.path}${Platform.pathSeparator}rollback_v3.db',
        );
        final failingDb = AppDatabase.forTesting(
          NativeDatabase(
            dbFile,
            setup: (rawDb) {
              if (rawDb.userVersion == 0) {
                rawDb.execute('PRAGMA foreign_keys = ON;');
                for (final sql in v3SchemaSqlStatements) {
                  rawDb.execute(sql);
                }
                rawDb.execute('''
                  INSERT INTO habits (
                    id, title, category, status, start_date, recurrence_type,
                    selected_days_mask, timezone, created_at, updated_at
                  ) VALUES (
                    'hab-rb-v3', 'Journal', 'mindfulness', 'active',
                    '2026-06-01', 'daily', 127, 'Asia/Kolkata', 1000, 1000
                  );
                ''');
                rawDb.execute('PRAGMA user_version = 3;');
              }
            },
          ),
          onAfterV3ToV4ForTest: () async {
            throw StateError('Simulated failure after ALTER TABLE habits');
          },
        );

        await expectLater(
          failingDb.customSelect('SELECT 1;').get(),
          throwsStateError,
        );
        await failingDb.close();

        late int rolledBackVersion;
        late Set<String> rolledBackCols;
        final recoveredDb = AppDatabase.forTesting(
          NativeDatabase(
            dbFile,
            setup: (rawDb) {
              rolledBackVersion = rawDb.userVersion;
              rolledBackCols = rawDb
                  .select("PRAGMA table_info('habits');")
                  .map((r) => r['name'] as String)
                  .toSet();
            },
          ),
        );
        addTearDown(recoveredDb.close);

        expect(
          (await recoveredDb.customSelect('PRAGMA user_version;').getSingle())
              .read<int>('user_version'),
          4,
        );
        expect(rolledBackVersion, 3);
        expect(rolledBackCols.contains('archived_local_date'), isFalse);
        expect(
          await _readHabitColumns(recoveredDb),
          contains('archived_local_date'),
        );
        final recoveredRepo = DriftHabitRepository(
          HabitLocalDataSource(recoveredDb),
        );
        final recoveredHabit = await recoveredRepo.getHabitById('hab-rb-v3');
        expect(recoveredHabit?.title, 'Journal');
        // Post-recovery writes support v4 archivedLocalDate cleanly.
        await recoveredRepo.updateStatus(
          habit: recoveredHabit!.copyWith(
            status: HabitStatus.archived,
            preArchiveStatus: HabitStatus.active,
            archivedAtUtcMillis: 2000,
            archivedLocalDate: const LocalDate(2026, 6, 15),
            updatedAtUtcMillis: 2000,
          ),
        );
        expect(
          (await recoveredRepo.getHabitById('hab-rb-v3'))?.archivedLocalDate,
          const LocalDate(2026, 6, 15),
        );
      },
    );
  });
}
