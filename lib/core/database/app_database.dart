import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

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

/// Application SQLite database backed by Drift (`schemaVersion: 2`).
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
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// Constructor dedicated to isolated in-memory tests.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _createV1Indexes();
      await _createV2Indexes();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2 && to >= 2) {
        await transaction(() async {
          await m.createTable(dailyTasks);
          await m.createTable(activityLogs);
          await m.createTable(habits);
          await m.createTable(habitPauseHistory);
          await _createV2Indexes();
        });
        return;
      }
      if (from != to) {
        throw StateError('Unsupported database migration from v$from to v$to.');
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );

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
