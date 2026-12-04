import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';

import 'tables/activity_logs_table.dart';
import 'tables/daily_tasks_table.dart';
import 'tables/habit_pause_history_table.dart';
import 'tables/habits_table.dart';
import 'tables/resolution_audit_events_table.dart';
import 'tables/resolution_milestones_table.dart';
import 'tables/resolution_pause_history_table.dart';
import 'tables/resolution_schedules_table.dart';
import 'tables/resolutions_table.dart';
import 'tables/target_progress_logs_table.dart';

part 'app_database.g.dart';

/// Application SQLite database backed by Drift (`schemaVersion: 4`).
@DriftDatabase(
  tables: [
    Resolutions,
    ResolutionSchedules,
    ResolutionMilestones,
    ResolutionPauseHistory,
    ResolutionAuditEvents,
    TargetProgressLogs,
    DailyTasks,
    ActivityLogs,
    Habits,
    HabitPauseHistory,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : _onAfterV3ToV4ForTest = null,
      super(executor ?? _openConnection());

  /// Constructor dedicated to isolated in-memory/temp-file tests.
  AppDatabase.forTesting(
    super.executor, {
    @visibleForTesting Future<void> Function()? onAfterV3ToV4ForTest,
  }) : _onAfterV3ToV4ForTest = onAfterV3ToV4ForTest;

  final Future<void> Function()? _onAfterV3ToV4ForTest;

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _createV1Indexes();
      await _createV2Indexes();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 1 || to > schemaVersion || from > to) {
        throw StateError('Unsupported database migration from v$from to v$to.');
      }
      if (from == to) return;

      await transaction(() async {
        if (from < 2 && to >= 2) {
          await _migrateV1ToV2(m);
        }
        if (from < 3 && to >= 3) {
          await _migrateV2ToV3();
        }
        if (from < 4 && to >= 4) {
          await _migrateV3ToV4();
        }
      });
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );

  Future<void> _migrateV1ToV2(Migrator m) async {
    await m.createTable(dailyTasks);
    await m.createTable(activityLogs);
    await m.createTable(habits);
    await m.createTable(habitPauseHistory);
    await _createV2Indexes();
  }

  /// Hardens Phase 5.1 tables (`daily_tasks`, `activity_logs`, `habits`,
  /// `habit_pause_history`) with SQLite `CHECK` and self-FK constraints without
  /// touching any `v1` Resolution tables or discarding existing rows.
  Future<void> _migrateV2ToV3() async {
    await customStatement(
      'CREATE TABLE "daily_tasks_v3" ('
      '"id" TEXT NOT NULL, '
      '"source_type" TEXT NOT NULL, '
      '"source_id" TEXT NOT NULL, '
      '"schedule_version_id" TEXT NULL, '
      '"local_date" TEXT NOT NULL, '
      '"slot_index" INTEGER NOT NULL DEFAULT 0, '
      '"title_snapshot" TEXT NOT NULL, '
      '"category_snapshot" TEXT NULL, '
      '"preferred_time_minutes" INTEGER NULL, '
      '"expected_duration_minutes" INTEGER NULL, '
      '"planned_quantity" REAL NULL, '
      '"quantity_unit" TEXT NULL, '
      '"status" TEXT NOT NULL, '
      '"timezone" TEXT NOT NULL, '
      '"created_at" INTEGER NOT NULL, '
      '"updated_at" INTEGER NOT NULL, '
      '"completed_at" INTEGER NULL, '
      '"deleted_at" INTEGER NULL, '
      'PRIMARY KEY ("id"), '
      "CHECK (source_type IN ('resolution', 'habit')), "
      "CHECK (local_date LIKE '____-__-__'), "
      'CHECK (slot_index >= 0), '
      'CHECK (length(trim(title_snapshot)) >= 1), '
      'CHECK (preferred_time_minutes IS NULL OR (preferred_time_minutes BETWEEN 0 AND 1439)), '
      'CHECK (expected_duration_minutes IS NULL OR expected_duration_minutes > 0), '
      'CHECK (planned_quantity IS NULL OR planned_quantity > 0), '
      "CHECK (status IN ('not_started', 'in_progress', 'completed', 'partially_completed', 'missed', 'intentionally_skipped')), "
      'CHECK (length(trim(timezone)) >= 1)'
      ');',
    );
    await customStatement(
      'INSERT INTO "daily_tasks_v3" ('
      'id, source_type, source_id, schedule_version_id, local_date, slot_index, '
      'title_snapshot, category_snapshot, preferred_time_minutes, '
      'expected_duration_minutes, planned_quantity, quantity_unit, status, '
      'timezone, created_at, updated_at, completed_at, deleted_at'
      ') SELECT '
      'id, source_type, source_id, schedule_version_id, local_date, slot_index, '
      'title_snapshot, category_snapshot, preferred_time_minutes, '
      'expected_duration_minutes, planned_quantity, quantity_unit, status, '
      'timezone, created_at, updated_at, completed_at, deleted_at '
      'FROM "daily_tasks";',
    );

    await customStatement(
      'CREATE TABLE "_migration_activity_logs_backup" AS '
      'SELECT * FROM "activity_logs";',
    );
    await customStatement('DROP TABLE "activity_logs";');
    await customStatement('DROP TABLE "daily_tasks";');
    await customStatement(
      'ALTER TABLE "daily_tasks_v3" RENAME TO "daily_tasks";',
    );

    await customStatement(
      'CREATE TABLE "activity_logs" ('
      '"id" TEXT NOT NULL, '
      '"daily_task_id" TEXT NOT NULL REFERENCES daily_tasks (id) ON DELETE CASCADE, '
      '"source_type" TEXT NOT NULL, '
      '"source_id" TEXT NOT NULL, '
      '"logged_local_date" TEXT NOT NULL, '
      '"event_type" TEXT NOT NULL, '
      '"actual_quantity" REAL NULL, '
      '"quantity_unit" TEXT NULL, '
      '"actual_duration_minutes" INTEGER NULL, '
      '"note" TEXT NULL, '
      '"supersedes_log_id" TEXT NULL, '
      '"is_current" INTEGER NOT NULL DEFAULT 1, '
      '"timezone" TEXT NOT NULL, '
      '"occurred_at" INTEGER NOT NULL, '
      '"created_at" INTEGER NOT NULL, '
      'PRIMARY KEY ("id"), '
      "CHECK (source_type IN ('resolution', 'habit')), "
      "CHECK (logged_local_date LIKE '____-__-__'), "
      "CHECK (event_type IN ('completed', 'partially_completed', 'intentionally_skipped', 'missed', 'reverted')), "
      'CHECK (actual_quantity IS NULL OR actual_quantity >= 0), '
      'CHECK (actual_duration_minutes IS NULL OR actual_duration_minutes >= 0), '
      'CHECK (is_current IN (0, 1)), '
      'CHECK (length(trim(timezone)) >= 1), '
      'CHECK (supersedes_log_id IS NULL OR supersedes_log_id != id), '
      'FOREIGN KEY (supersedes_log_id) REFERENCES activity_logs (id)'
      ');',
    );
    await customStatement(
      'INSERT INTO "activity_logs" ('
      'id, daily_task_id, source_type, source_id, logged_local_date, event_type, '
      'actual_quantity, quantity_unit, actual_duration_minutes, note, '
      'supersedes_log_id, is_current, timezone, occurred_at, created_at'
      ') SELECT '
      'id, daily_task_id, source_type, source_id, logged_local_date, event_type, '
      'actual_quantity, quantity_unit, actual_duration_minutes, note, '
      'supersedes_log_id, is_current, timezone, occurred_at, created_at '
      'FROM "_migration_activity_logs_backup" '
      'ORDER BY occurred_at ASC, created_at ASC;',
    );
    await customStatement('DROP TABLE "_migration_activity_logs_backup";');

    await customStatement(
      'CREATE TABLE "habits_v3" ('
      '"id" TEXT NOT NULL, '
      '"owner_id" TEXT NULL, '
      '"title" TEXT NOT NULL, '
      '"description" TEXT NULL, '
      '"category" TEXT NOT NULL, '
      '"status" TEXT NOT NULL, '
      '"pre_archive_status" TEXT NULL, '
      '"target_quantity" REAL NULL, '
      '"quantity_unit" TEXT NULL, '
      '"start_date" TEXT NOT NULL, '
      '"recurrence_type" TEXT NOT NULL, '
      '"selected_days_mask" INTEGER NOT NULL, '
      '"interval_days" INTEGER NULL, '
      '"interval_anchor_date" TEXT NULL, '
      '"preferred_time_minutes" INTEGER NULL, '
      '"expected_duration_minutes" INTEGER NULL, '
      '"reminders_enabled" INTEGER NOT NULL DEFAULT 0, '
      '"reminder_days_mask" INTEGER NULL, '
      '"reminder_offset_minutes" INTEGER NOT NULL DEFAULT 0, '
      '"timezone" TEXT NOT NULL, '
      '"created_at" INTEGER NOT NULL, '
      '"updated_at" INTEGER NOT NULL, '
      '"archived_at" INTEGER NULL, '
      '"deleted_at" INTEGER NULL, '
      'PRIMARY KEY ("id"), '
      'CHECK (length(trim(title)) BETWEEN 1 AND 120), '
      "CHECK (category IN ('health_fitness', 'mindfulness', 'learning', 'productivity', 'finance', 'lifestyle', 'other')), "
      "CHECK (status IN ('active', 'paused', 'archived')), "
      "CHECK (pre_archive_status IS NULL OR pre_archive_status IN ('active', 'paused')), "
      'CHECK (target_quantity IS NULL OR target_quantity > 0), '
      "CHECK (start_date LIKE '____-__-__'), "
      "CHECK (recurrence_type IN ('daily', 'selected_weekdays', 'custom_interval')), "
      'CHECK (interval_days IS NULL OR interval_days >= 1), '
      "CHECK (recurrence_type != 'custom_interval' OR (interval_days IS NOT NULL AND interval_days >= 1)), "
      "CHECK (interval_anchor_date IS NULL OR interval_anchor_date LIKE '____-__-__'), "
      'CHECK (preferred_time_minutes IS NULL OR (preferred_time_minutes BETWEEN 0 AND 1439)), '
      'CHECK (expected_duration_minutes IS NULL OR expected_duration_minutes > 0), '
      'CHECK (length(trim(timezone)) >= 1)'
      ');',
    );
    await customStatement(
      'INSERT INTO "habits_v3" ('
      'id, owner_id, title, description, category, status, pre_archive_status, '
      'target_quantity, quantity_unit, start_date, recurrence_type, '
      'selected_days_mask, interval_days, interval_anchor_date, '
      'preferred_time_minutes, expected_duration_minutes, reminders_enabled, '
      'reminder_days_mask, reminder_offset_minutes, timezone, created_at, '
      'updated_at, archived_at, deleted_at'
      ') SELECT '
      'id, owner_id, title, description, category, status, pre_archive_status, '
      'target_quantity, quantity_unit, start_date, recurrence_type, '
      'selected_days_mask, interval_days, interval_anchor_date, '
      'preferred_time_minutes, expected_duration_minutes, reminders_enabled, '
      'reminder_days_mask, reminder_offset_minutes, timezone, created_at, '
      'updated_at, archived_at, deleted_at '
      'FROM "habits";',
    );

    await customStatement(
      'CREATE TABLE "_migration_habit_pause_backup" AS '
      'SELECT * FROM "habit_pause_history";',
    );
    await customStatement('DROP TABLE "habit_pause_history";');
    await customStatement('DROP TABLE "habits";');
    await customStatement('ALTER TABLE "habits_v3" RENAME TO "habits";');

    await customStatement(
      'CREATE TABLE "habit_pause_history" ('
      '"id" TEXT NOT NULL, '
      '"habit_id" TEXT NOT NULL REFERENCES habits (id) ON DELETE CASCADE, '
      '"paused_at" INTEGER NOT NULL, '
      '"paused_local_date" TEXT NOT NULL, '
      '"resumed_at" INTEGER NULL, '
      '"resumed_local_date" TEXT NULL, '
      '"reason" TEXT NULL, '
      'PRIMARY KEY ("id"), '
      "CHECK (paused_local_date LIKE '____-__-__'), "
      "CHECK (resumed_local_date IS NULL OR resumed_local_date LIKE '____-__-__'), "
      'CHECK ((resumed_at IS NULL AND resumed_local_date IS NULL) OR (resumed_at IS NOT NULL AND resumed_local_date IS NOT NULL)), '
      'CHECK (resumed_at IS NULL OR resumed_at >= paused_at), '
      'CHECK (resumed_local_date IS NULL OR resumed_local_date >= paused_local_date)'
      ');',
    );
    await customStatement(
      'INSERT INTO "habit_pause_history" ('
      'id, habit_id, paused_at, paused_local_date, resumed_at, '
      'resumed_local_date, reason'
      ') SELECT '
      'id, habit_id, paused_at, paused_local_date, resumed_at, '
      'resumed_local_date, reason '
      'FROM "_migration_habit_pause_backup";',
    );
    await customStatement('DROP TABLE "_migration_habit_pause_backup";');

    await _createV2Indexes();
  }

  /// Adds nullable `habits.archived_local_date` (`YYYY-MM-DD`) in v4 so
  /// pre-archive missed tasks stay distinguishable from post-archive tasks
  /// while existing v3 archived rows retain `NULL` cleanly.
  Future<void> _migrateV3ToV4() async {
    await customStatement(
      'ALTER TABLE "habits" ADD COLUMN "archived_local_date" TEXT NULL '
      "CHECK (archived_local_date IS NULL OR (archived_local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' AND strftime('%Y-%m-%d', archived_local_date) IS archived_local_date));",
    );
    await _onAfterV3ToV4ForTest?.call();
  }

  Future<void> _createV1Indexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_resolutions_status_priority '
      'ON resolutions(status, priority, end_date, created_at) '
      'WHERE deleted_at IS NULL;',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS uq_schedule_current '
      'ON resolution_schedules(resolution_id) '
      'WHERE effective_to IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_schedule_effective_range '
      'ON resolution_schedules(resolution_id, effective_from, effective_to);',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS uq_milestone_sequence '
      'ON resolution_milestones(resolution_id, sequence);',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS uq_open_pause '
      'ON resolution_pause_history(resolution_id) '
      'WHERE resumed_at IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_audit_resolution_time '
      'ON resolution_audit_events(resolution_id, occurred_at DESC);',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS uq_progress_activity_source '
      'ON target_progress_logs(source_activity_log_id) '
      'WHERE source_activity_log_id IS NOT NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_progress_resolution_date '
      'ON target_progress_logs(resolution_id, logged_local_date);',
    );
  }

  Future<void> _createV2Indexes() async {
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS uq_daily_task_source_slot '
      'ON daily_tasks(source_type, source_id, local_date, slot_index) '
      'WHERE deleted_at IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_daily_tasks_date_status '
      'ON daily_tasks(local_date, status) '
      'WHERE deleted_at IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_daily_tasks_source_date '
      'ON daily_tasks(source_type, source_id, local_date);',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS uq_activity_log_current_task '
      'ON activity_logs(daily_task_id) '
      'WHERE is_current = 1;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_activity_logs_source_date '
      'ON activity_logs(source_type, source_id, logged_local_date, is_current, occurred_at DESC);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_habits_status '
      'ON habits(status, created_at) '
      'WHERE deleted_at IS NULL;',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS uq_habit_open_pause '
      'ON habit_pause_history(habit_id) '
      'WHERE resumed_at IS NULL;',
    );
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'resolution_assistant');
  }
}
