import 'v1_schema_snapshot.dart';

/// Genuine v3 SQLite DDL capturing the v1 tables/indexes plus the hardened
/// Phase 5.1.1 v3 tables (`daily_tasks`, `activity_logs`, `habits`,
/// `habit_pause_history`) and seven v2 indexes verbatim from `AppDatabase`
/// (`_migrateV2ToV3` & `_createV2Indexes`), prior to adding
/// `habits.archived_local_date` in schema v4.
const List<String> v3SchemaSqlStatements = [
  ...v1SchemaSqlStatements,
  'CREATE TABLE "daily_tasks" ('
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
      ')',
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
      ')',
  'CREATE TABLE "habits" ('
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
      ')',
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
      ')',
  'CREATE UNIQUE INDEX uq_daily_task_source_slot '
      'ON daily_tasks(source_type, source_id, local_date, slot_index) '
      'WHERE deleted_at IS NULL',
  'CREATE INDEX idx_daily_tasks_date_status '
      'ON daily_tasks(local_date, status) '
      'WHERE deleted_at IS NULL',
  'CREATE INDEX idx_daily_tasks_source_date '
      'ON daily_tasks(source_type, source_id, local_date)',
  'CREATE UNIQUE INDEX uq_activity_log_current_task '
      'ON activity_logs(daily_task_id) '
      'WHERE is_current = 1',
  'CREATE INDEX idx_activity_logs_source_date '
      'ON activity_logs(source_type, source_id, logged_local_date, is_current, occurred_at DESC)',
  'CREATE INDEX idx_habits_status '
      'ON habits(status, created_at) '
      'WHERE deleted_at IS NULL',
  'CREATE UNIQUE INDEX uq_habit_open_pause '
      'ON habit_pause_history(habit_id) '
      'WHERE resumed_at IS NULL',
];
