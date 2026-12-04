# Resolution Assistant — Complete Database Schema Stabilization Audit (`v4`)

**Audit Role:** Senior Flutter/Dart & Database Architect  
**Mode:** Strictly read-only inspection (zero modifications to source code, tests, schemas, migrations, dependencies, or existing docs)  
**Active Schema Baseline:** `AppDatabase.schemaVersion => 4` (post-Phase 5.4 Batch 0)  
**Audit Objective:** Verify whether the `v4` schema covers all confirmed MVP requirements across remaining Phase 5 (`5.4`, `5.5`, `5.6`) without speculative additions or forced redesigns.  
**Final Verdict:** **`READY FOR REMAINING PHASE 5 IMPLEMENTATION`**

---

## 1. Executive Summary

A full cross-layer audit of all **10 Drift tables**, **15 database indexes/partial unique constraints**, **5 foreign keys**, **SQLite `CHECK` constraints**, **`v1 -> v2 -> v3 -> v4` migrations**, mappers, repositories, datasources, and confirmed PRD/Architecture specifications (`docs/01`, `docs/03`, `docs/08`) confirms that **schema `v4` satisfies 100% of confirmed Phase 5.4, Phase 5.5, and Phase 5.6 MVP data requirements**.

No tables or columns are missing for Habit lifecycle management, Daily Task generation, Activity Log execution/reversal/30-day correction chains, Resolution progress tracking (Time, Consistency, Target, Milestones), or Today/Summary metrics. Zero further schema migrations are required before implementing Phase 5.4 Batch 1–5, Phase 5.5, or Phase 5.6.

Identified non-blocking findings are strictly performance/defense-in-depth hardening items (`idx_activity_logs_task` full-chain lookup index, `v1` Resolution table SQL `CHECK` parity) and deferred Phase 6+ features (notifications, cloud sync, AI) that must remain **outside** the schema until their respective phases begin.

---

## 2. Complete Database Inventory (`schemaVersion: 4`)

**Connection & Integrity Baseline (`lib/core/database/app_database.dart`):**
- `PRAGMA foreign_keys = ON;` enforced in `MigrationStrategy.beforeOpen`.
- Transactional `onUpgrade` wraps all step transitions (`from < 2`, `from < 3`, `from < 4`).

### 2.1 Tables (`10` Total)

| Table (`Drift Class` -> `Row`) | Origin | Primary Columns & Role | Foreign Keys & Cascades | SQLite `CHECK` Constraints |
| --- | --- | --- | --- | --- |
| `resolutions` (`Resolutions` -> `ResolutionRow`) | `v1` | `id`, `owner_id`, `title`, `description`, `motivation`, `category`, `priority`, `status`, `pre_archive_status`, `icon_key`, `accent_key`, `start_date`, `end_date`, `first_activated_local_date`, `timezone`, `target_value`, `target_unit`, `achieved_value`, `deadline_reminder_days_before`, `closure_reason`, `created_at`, `updated_at`, `completed_at`, `closed_at`, `archived_at`, `deleted_at` | None (root aggregate) | Non-blank `title` (`1..120`); `status = 'draft'` or `(category, start_date)` present; `end_date >= start_date`; `target_value > 0`; `achieved_value >= 0` |
| `resolution_schedules` (`ResolutionSchedules` -> `ResolutionScheduleRow`) | `v1` | `id`, `resolution_id`, `recurrence_type`, `selected_days_mask`, `interval_days`, `interval_anchor_date`, `weekly_target_count`, `preferred_time_minutes`, `expected_duration_minutes`, `daily_quantity`, `reminders_enabled`, `reminder_days_mask`, `reminder_offset_minutes`, `effective_from`, `effective_to`, `created_at` | `resolution_id -> resolutions.id` (`ON DELETE CASCADE`) | `effective_to >= effective_from`; `interval_days >= 1`; `weekly_target_count IN 1..7`; `preferred_time_minutes IN 0..1439`; `expected_duration_minutes > 0`; `daily_quantity > 0` |
| `resolution_milestones` (`ResolutionMilestones` -> `ResolutionMilestoneRow`) | `v1` | `id`, `resolution_id`, `title`, `description`, `sequence`, `is_completed`, `completed_at`, `created_at` | `resolution_id -> resolutions.id` (`ON DELETE CASCADE`) | `length(trim(title)) >= 1`; `sequence >= 0` |
| `resolution_pause_history` (`ResolutionPauseHistory` -> `ResolutionPauseRow`) | `v1` | `id`, `resolution_id`, `paused_at`, `paused_local_date`, `resumed_at`, `resumed_local_date`, `reason`, `pause_policy`, `resume_nudge_at`, `extended_days_applied` | `resolution_id -> resolutions.id` (`ON DELETE CASCADE`) | `extended_days_applied >= 0` |
| `resolution_audit_events` (`ResolutionAuditEvents` -> `ResolutionAuditEventRow`) | `v1` | `id`, `resolution_id`, `event_type`, `from_status`, `to_status`, `metadata_json`, `occurred_at` | `resolution_id -> resolutions.id` (`ON DELETE CASCADE`) | None at DB level (enforced in domain enums/mappers) |
| `target_progress_logs` (`TargetProgressLogs` -> `TargetProgressLogRow`) | `v1` | `id`, `resolution_id`, `delta_value`, `source_type`, `source_activity_log_id`, `logged_local_date`, `note`, `created_at` | `resolution_id -> resolutions.id` (`ON DELETE CASCADE`) *(loose string ref `source_activity_log_id` to `activity_logs.id`)* | None at DB level (non-zero delta & recompute floor `>= 0` in domain/datasource) |
| `daily_tasks` (`DailyTasks` -> `DailyTaskRow`) | `v2` / hardened `v3` | `id`, `source_type`, `source_id`, `schedule_version_id`, `local_date`, `slot_index`, `title_snapshot`, `category_snapshot`, `preferred_time_minutes`, `expected_duration_minutes`, `planned_quantity`, `quantity_unit`, `status`, `timezone`, `created_at`, `updated_at`, `completed_at`, `deleted_at` | Polymorphic `(source_type, source_id)` enforced in domain/ports | `source_type IN ('resolution','habit')`; `local_date LIKE '____-__-__'`; `slot_index >= 0`; `length(trim(title_snapshot)) >= 1`; `preferred_time_minutes IN 0..1439`; `expected_duration_minutes > 0`; `planned_quantity > 0`; `status IN (6 values)`; `timezone` non-blank |
| `activity_logs` (`ActivityLogs` -> `ActivityLogRow`) | `v2` / hardened `v3` | `id`, `daily_task_id`, `source_type`, `source_id`, `logged_local_date`, `event_type`, `actual_quantity`, `quantity_unit`, `actual_duration_minutes`, `note`, `supersedes_log_id`, `is_current`, `timezone`, `occurred_at`, `created_at` | `daily_task_id -> daily_tasks.id` (`ON DELETE CASCADE`); self-FK `supersedes_log_id -> activity_logs.id` | `source_type IN (2 values)`; `logged_local_date LIKE '____-__-__'`; `event_type IN (5 values)`; `actual_quantity >= 0`; `actual_duration_minutes >= 0`; `is_current IN (0, 1)`; `timezone` non-blank; `supersedes_log_id != id` |
| `habits` (`Habits` -> `HabitRow`) | `v2` / `v3` / `v4` | `id`, `owner_id`, `title`, `description`, `category`, `status`, `pre_archive_status`, `target_quantity`, `quantity_unit`, `start_date`, `recurrence_type`, `selected_days_mask`, `interval_days`, `interval_anchor_date`, `preferred_time_minutes`, `expected_duration_minutes`, `reminders_enabled`, `reminder_days_mask`, `reminder_offset_minutes`, `timezone`, `created_at`, `updated_at`, `archived_at`, **`archived_local_date` (`v4`)**, `deleted_at` | None (root aggregate) | `title` `1..120`; `category IN (7)`; `status IN ('active','paused','archived')`; `pre_archive_status IN ('active','paused')`; `target_quantity > 0`; `start_date`/`interval_anchor_date LIKE '____-__-__'`; `recurrence_type` + `interval_days >= 1`; `preferred_time_minutes IN 0..1439`; `expected_duration_minutes > 0`; `timezone` non-blank; **`archived_local_date` `GLOB + strftime('%Y-%m-%d', ...)` (`v4`)** |
| `habit_pause_history` (`HabitPauseHistory` -> `HabitPauseRow`) | `v2` / hardened `v3` | `id`, `habit_id`, `paused_at`, `paused_local_date`, `resumed_at`, `resumed_local_date`, `reason` | `habit_id -> habits.id` (`ON DELETE CASCADE`) | `paused_local_date`/`resumed_local_date LIKE '____-__-__'`; paired resume nullability; `resumed_at >= paused_at`; `resumed_local_date >= paused_local_date` |

### 2.2 Indexes & Partial Uniqueness Constraints (`15` Total)

| Index | Table & Columns | Predicate / Purpose |
| --- | --- | --- |
| `idx_resolutions_status_priority` | `resolutions(status, priority, end_date, created_at)` | `WHERE deleted_at IS NULL` — Home ranking & filtered resolution queries |
| `uq_schedule_current` | `resolution_schedules(resolution_id)` (`UNIQUE`) | `WHERE effective_to IS NULL` — At most one active schedule version (`BR-17`) |
| `idx_schedule_effective_range` | `resolution_schedules(resolution_id, effective_from, effective_to)` | Consistency effective-date walks & task generation |
| `uq_milestone_sequence` | `resolution_milestones(resolution_id, sequence)` (`UNIQUE`) | Deterministic milestone ordering |
| `uq_open_pause` | `resolution_pause_history(resolution_id)` (`UNIQUE`) | `WHERE resumed_at IS NULL` — Single open Resolution pause |
| `idx_audit_resolution_time` | `resolution_audit_events(resolution_id, occurred_at DESC)` | Resolution timeline rendering |
| `uq_progress_activity_source` | `target_progress_logs(source_activity_log_id)` (`UNIQUE`) | `WHERE source_activity_log_id IS NOT NULL` — Zero duplicate attribution |
| `idx_progress_resolution_date` | `target_progress_logs(resolution_id, logged_local_date)` | Target log inspection |
| `uq_daily_task_source_slot` | `daily_tasks(source_type, source_id, local_date, slot_index)` (`UNIQUE`) | `WHERE deleted_at IS NULL` — Idempotent slot identity (`BR-17`) |
| `idx_daily_tasks_date_status` | `daily_tasks(local_date, status)` | `WHERE deleted_at IS NULL` — Today checklist & `RolloverMissedTasks` |
| `idx_daily_tasks_source_date` | `daily_tasks(source_type, source_id, local_date)` | Source reconciliation & range queries |
| `uq_activity_log_current_task` | `activity_logs(daily_task_id)` (`UNIQUE`) | `WHERE is_current = 1` — At most one current log per task |
| `idx_activity_logs_source_date` | `activity_logs(source_type, source_id, logged_local_date, is_current, occurred_at DESC)` | Bounded source history & Consistency queries |
| `idx_habits_status` | `habits(status, created_at)` | `WHERE deleted_at IS NULL` — Active/paused/archived Habit queries |
| `uq_habit_open_pause` | `habit_pause_history(habit_id)` (`UNIQUE`) | `WHERE resumed_at IS NULL` — Single open Habit pause |

---

## 3. MVP Requirement Coverage Matrix

| MVP Workflow / Requirement | Backing Schema Elements (`v4`) | Coverage Status |
| --- | --- | --- |
| Resolution CRUD, Drafts, Activation, Edit, Extend, Complete, Not Achieved, Archive/Unarchive (`docs/01` §5–8, `BR-01`..`BR-20`) | `resolutions`, `resolution_schedules` (`uq_schedule_current`), `resolution_milestones`, `resolution_pause_history` (`uq_open_pause`), `resolution_audit_events`, `target_progress_logs` | **Complete** |
| Habit Lifecycle: Pause, Resume, Archive, Unarchive (`docs/20` Rev 4) | `habits` (`status`, `pre_archive_status`, `archived_at`, **`archived_local_date`** `v4`), `habit_pause_history` (`uq_habit_open_pause`) | **Complete** (`v4` closes exact `< archived_local_date` vs `>= archived_local_date` history) |
| Daily Task Generation & Rolling Reconciliation (`docs/08` §5, Phase 5.2) | `daily_tasks` (`uq_daily_task_source_slot`, `deleted_at` soft-cancel, snapshot columns), `resolution_schedules`, `habits`, pause tables | **Complete** |
| Flexible Weekly Targets (`N times/week`) (`docs/09` Decision 1) | `resolution_schedules.weekly_target_count`, `activity_logs` (`idx_activity_logs_source_date`) | **Complete** (`FlexibleWeeklyProgressGenerator` derives dynamically) |
| Activity Logging, Partial Logs, Skips, Missed Rollover, Reversals & 30-Day Corrections (Phase 5.3) | `daily_tasks`, `activity_logs` (`supersedes_log_id` self-FK, `uq_activity_log_current_task`), `RolloverMissedTasks`, `HistoricalCorrectionPolicy` | **Complete** |
| Atomic Resolution Target Attribution (`docs/03` §1.6) | `target_progress_logs` (`uq_progress_activity_source`) + `resolutions.achieved_value` in single Drift `Transaction` zone | **Complete** |
| Today Screen UI, 30-Day Switcher & Weekly/Monthly Summaries (Phase 5.5–5.6, `docs/08` §8–9) | `daily_tasks` (`idx_daily_tasks_date_status`, `preferred_time_minutes`, `planned_quantity`, `quantity_unit`, `source_type`), `activity_logs` (`actual_quantity`, `actual_duration_minutes`, `note`), `resolutions`, `habits` | **Complete** — zero schema additions needed for Phase 5.5 or 5.6 |

---

## 4. Schema Findings: Gaps, Redundancies, and Scope Boundaries

### 4.1 Missing MVP Tables or Columns?
- **None for confirmed Phase 5 MVP (`5.4`, `5.5`, `5.6`).** Every UI readout, execution action, lifecycle transition, rollover rule, and calculation across `docs/01`, `docs/03`, `docs/08`, and `docs/20` maps directly to existing `v4` columns.

### 4.2 Non-Blocking Missing Indexes & Constraint Asymmetries
1. **Unindexed Full-Chain `getActivityLogsForTask(dailyTaskId)` Query (`Medium` — Performance at Scale, Non-Blocking for MVP):**
   - `activity_logs` has `uq_activity_log_current_task ON activity_logs(daily_task_id) WHERE is_current = 1`, which SQLite cannot use for queries omitting `is_current = 1` (such as `ActivityExecutionLocalDataSource.getActivityLogsForTask`, called on every `executeTaskTransition` to load current + superseded logs).
   - **Impact:** Negligible at single-user MVP row counts (hundreds/low thousands), linear scan at very large multi-year histories. Safe to add `CREATE INDEX IF NOT EXISTS idx_activity_logs_task ON activity_logs(daily_task_id, is_current DESC, occurred_at DESC, created_at DESC)` only if a future `v5` migration occurs (do **not** trigger a `v5` migration solely for this during Phase 5).
2. **`v1` Resolution Tables vs. `v3`/`v4` SQLite `CHECK` Depth (`Low` — Non-Blocking):**
   - `resolutions`, `resolution_pause_history`, `resolution_audit_events`, and `target_progress_logs` (`v1`) rely more heavily on Dart domain mappers/validators than `v3`/`v4` tables (e.g., no SQL `CHECK` on `resolution_pause_history.resumed_local_date >= paused_local_date` or `resolutions.status IN (...)`). Domain policies already enforce these cleanly; retroactive `v1` table rebuilds are unnecessary risk during Phase 5.
3. **`Resolutions.archived_at` Symmetry Note (`Low` — Non-Blocking):**
   - Unlike `habits.archived_local_date` (`v4`), `resolutions` records `archived_at` (UTC) without `archived_local_date`. Because `ArchiveResolution` already invokes `DailyScheduleSyncPort.cancelFutureTasks(fromDate: today)` and `ResolutionPauseHistory` stores `paused_local_date`/`resumed_local_date`, this does not force a `v5` migration unless out-of-band archived Resolution recovery is later introduced.
4. **Cross-Feature Polymorphic Integrity (`daily_tasks.source_type / source_id`):**
   - Polymorphic references cannot declare SQLite FKs to two tables simultaneously. Preserved safely by soft-deletion (`deleted_at`), `DriftResolutionRepository.hardDelete` (`draft`/`archived` only), and upcoming `RolloverSourceEligibilityPort`.

### 4.3 Existing Schema Elements: Zero Redundancy / Reserved Placeholders
Inspected column usage across `lib/` and confirmed **zero truly dead/redundant columns**:
- `owner_id` (`resolutions`, `habits`): Reserved nullable guest-first cloud sync key (`null` in MVP).
- `deleted_at`: Actively used on `daily_tasks` (soft-cancel preserving `activity_logs`) and indexed/filtered (`WHERE deleted_at IS NULL`) across `resolutions` and `habits`.
- Reminder metadata (`reminders_enabled`, `reminder_days_mask`, `reminder_offset_minutes`, `deadline_reminder_days_before`, `resume_nudge_at`): Actively configured in Resolution wizard/edit controllers and mapped in `Habit` / `ResolutionSchedule` for future Notification Engine consumption.
- `icon_key`, `accent_key`, `motivation`, `closure_reason`: Active domain/UI Resolution fields.

### 4.4 Deferred Features Properly Kept Outside `v4`
- Notification scheduling queues / Android exact alarm tracking & quiet-hours global preferences (Phase 6 Notification Engine — preferences can also live outside core entity tables).
- Cloud sync metadata (`sync_cursor`, `dirty_flag`, conflict logs -> Supabase phase).
- AI coaching / Adaptive Assistant telemetry caches, XP / badges, templates, and social features (`docs/01` §3.3 non-goals).
- Weighted milestones / milestone DAGs (`docs/01` §6.2.C Phase 2).

---

## 5. Migration Risk Assessment (`v1 -> v2 -> v3 -> v4`)

- **Current State (`Post-Batch 0`):** `AppDatabase.schemaVersion == 4` already passes `dart format`, `flutter analyze` (`0` issues), `build_runner`, `app_database_migration_test.dart` (`v1 -> v4`, `v2 -> v4`, `Scenario G` `v2 -> v3 -> v4`), and `116/116` total tests.
- **Zero-Rebuild `v3 -> v4` Safety:** `_migrateV3ToV4()` uses `ALTER TABLE "habits" ADD COLUMN ... CHECK (...)`, avoiding any `DROP TABLE habits` or `habit_pause_history` `ON DELETE CASCADE` interaction and keeping existing `v3` archived rows valid (`archived_local_date = NULL`).
- **Two Verification Items Tracked (Not Requiring Schema Changes):**
  1. **Batch 5 Genuine `v3` Migration Suite:** `v3_schema_snapshot.dart` and `v4_migration_test.dart` (`v3 -> v4` + deterministic rollback to `v3`) must execute in Phase 5.4 Batch 5 (`docs/20` Rev 4 §13 + `docs/23` `[M-2]`).
  2. **Android Host Verification Gap (`NOT VERIFIED` on Windows):** Physical Android / emulator test execution is still pending to verify bundled `sqlite3_flutter_libs` enforcement of `strftime('%Y-%m-%d', archived_local_date)` inside `CHECK` constraints on-device (`Drift SchemaVerifier` also remains `NOT VERIFIED` due to upstream `drift_dev 2.34.0` vs `drift 2.34.4`).

---

## 6. Recommended Schema Stabilization Strategy

1. **Freeze Schema at `v4` Through Phase 5 Completion:** Treat `schemaVersion => 4` as frozen across **Phase 5.4 (Batches 1–5)**, **Phase 5.5 (Today Screen UI)**, and **Phase 5.6 (Weekly/Monthly Summaries & E2E)**. Reject speculative column additions unless an unforeseen hard correctness defect arises.
2. **Complete Batch 5 Migration Verification:** Deliver `v3_schema_snapshot.dart` and `v4_migration_test.dart` (`v3 -> v4`, `v2 -> v4`, `v1 -> v4`, `NULL` legacy rows, `GLOB`+`strftime` `CHECK` rejection, and forced rollback to `v3`) during Batch 5.
3. **Defer Non-Blocking Schema Enhancements to Post-MVP / Phase 6:** Batch any additive performance index (`idx_activity_logs_task`) or `v1` `CHECK` hardening into the eventual Notification/Sync schema revision (`v5`) rather than forcing extra migrations during Phase 5.

---

## 7. Exact Files Inspected

- **Documentation:** `docs/01-prd-resolution-management.md`, `docs/03-technical-and-domain-spec.md`, `docs/07-architecture-security-scalability-standards.md`, `docs/08-daily-accountability-architecture.md`, `docs/09-phase5-1-implementation-report.md`, `docs/13-phase5-2-independent-quality-audit.md`, `docs/14-phase5-2-p1-remediation-report.md`, `docs/15-phase5-3-implementation-report.md`, `docs/16-phase5-3-independent-quality-audit.md`, `docs/19-phase5-3-formal-closure.md`, `docs/20-phase5-4-habit-lifecycle-architecture-blueprint.md`, `docs/21-phase5-4-architecture-independent-review.md`, `docs/22-phase5-4-final-architecture-signoff.md`, `docs/23-phase5-4-v4-migration-independent-review.md`, `docs/24-phase5-4-batch0-implementation-report.md`
- **Database, Tables & Migration Tests:** `lib/core/database/app_database.dart`, `lib/core/database/app_database.g.dart`, `lib/core/database/tables/resolutions_table.dart`, `resolution_schedules_table.dart`, `resolution_milestones_table.dart`, `resolution_pause_history_table.dart`, `resolution_audit_events_table.dart`, `target_progress_logs_table.dart`, `daily_tasks_table.dart`, `activity_logs_table.dart`, `habits_table.dart`, `habit_pause_history_table.dart`, `test/core/database/v1_schema_snapshot.dart`, `v2_schema_snapshot.dart`, `app_database_migration_test.dart`, `app_database_test.dart`
- **Core Utilities:** `lib/core/utils/local_date.dart`, `clock.dart`, `timezone_service.dart`, `pubspec.yaml`
- **Resolutions Module:** `resolution_mappers.dart`, `resolution_local_datasource.dart`, `drift_resolution_repository.dart`, `resolution_providers.dart`, `daily_schedule_sync_port.dart`, `pause_resolution.dart`, `resume_resolution.dart`, `archive_resolution.dart`, `unarchive_resolution.dart`, `resolution_pause_record.dart`
- **Habits Module:** `habit.dart`, `habit_pause_record.dart`, `habit_lifecycle_policy.dart`, `habit_recurrence_evaluator.dart`, `habit_task_generator.dart`, `habit_validator.dart`, `habit_repository.dart`, `habit_mappers.dart`, `habit_local_datasource.dart`, `drift_habit_repository.dart`, `habit_providers.dart`, `test/features/habits/data/drift_habit_repository_test.dart`
- **Daily Accountability & Sync:** `daily_accountability_mappers.dart`, `daily_accountability_local_datasource.dart`, `activity_execution_local_datasource.dart`, `drift_daily_accountability_repository.dart`, `drift_daily_schedule_sync_adapter.dart`, `task_generation_coordinator.dart`, `rollover_missed_tasks.dart`, `missed_task_policy.dart`, `app_sync_controller.dart`, `accountability_execution_providers.dart`, `test/features/daily_accountability/domain/usecases/rollover_missed_tasks_test.dart`

---

## 8. Final Verdict

**Verdict:** **`READY FOR REMAINING PHASE 5 IMPLEMENTATION`**

Schema `v4` (`10` tables, `15` indexes/partial unique constraints, transactional Drift zone guarantees, and `habits.archived_local_date`) covers every confirmed Phase 5.4, Phase 5.5, and Phase 5.6 MVP requirement with zero structural gaps requiring a schema redesign or pre-Batch 1 migration. Freeze schema at `v4` through Phase 5 completion, verify `v3 -> v4` snapshots/rollback in Phase 5.4 Batch 5, and execute Android runtime smoke tests once a device/emulator environment is attached.

Stopping here and awaiting explicit approval to proceed to Phase 5.4 Batch 1.
