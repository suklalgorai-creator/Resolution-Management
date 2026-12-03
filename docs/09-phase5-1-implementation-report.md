# Phase 5.1 — Daily Accountability: Domain & Data Foundation
## Implementation Report

**Project:** Resolution Assistant (Android-first Flutter + Riverpod + GoRouter + Drift/SQLite)  
**Phase:** 5.1 — Daily Accountability & Habits Domain, `flutter_timezone`, Drift `v2` Schema, Migration, Data Layer & Providers  
**Reference Blueprint:** [08-daily-accountability-architecture.md](08-daily-accountability-architecture.md)  
**Engineering Standards:** [07-architecture-security-scalability-standards.md](07-architecture-security-scalability-standards.md)

---

## 1. Executive Summary

Phase 5.1 establishes the offline-first domain and persistence foundation required by the Daily Accountability Engine without prematurely introducing Task Generation, Today UI, Notification scheduling, AI, or Cloud sync. Specifically, Phase 5.1 delivers:
- Clean, framework-independent domain models, enums, value objects, lifecycle policies, and repository interfaces for both `features/daily_accountability/` and `features/habits/`.
- Real IANA timezone resolution via `flutter_timezone` (`AppTimezoneService` / `FlutterTimezoneService`) replacing `DateTime.now().timeZoneName` abbreviations, with safe fallback to `'UTC'`.
- Drift `v2` database schema adding four normalized tables (`daily_tasks`, `activity_logs`, `habits`, `habit_pause_history`) and seven new indexes/partial unique constraints alongside all six `v1` Resolution tables.
- Transactional, non-destructive `v1 -> v2` migration preserving all existing Resolution data.
- Concrete Drift data sources, mappers, repository implementations, and Riverpod providers wired for startup.
- Comprehensive unit, genuine `v1 -> v2` SQLite migration, and transactional repository tests (`73/73` total project tests passing, `0` analyzer issues).

---

## 2. Phase 5.1 Scope & Out-of-Scope Boundaries

**In Scope (Delivered):**
- Daily Accountability domain models, enums, policies (`HistoricalCorrectionPolicy`, `DailyTaskLifecyclePolicy`), value objects, and `DailyAccountabilityRepository`.
- Independent Habits domain models, pause records, `HabitLifecyclePolicy`, `HabitRecurrenceEvaluator`, and `HabitRepository`.
- `flutter_timezone` integration (`AppTimezoneService`, `SystemAppClock` updates, non-blocking startup initialization).
- Drift `v2` schema (`schemaVersion => 2`), code generation (`app_database.g.dart`), and transactional `onUpgrade` migration.
- Local datasources, Drift row mappers, repository implementations, and Riverpod providers for both features.
- Unit, migration, and repository tests plus documentation updates.

**Strictly Out of Scope (Deferred to Later Phases):**
- Daily Task Generation Engine & `_NoopDailyScheduleSyncPort` replacement (Phase 5.2).
- `CompleteTask`, `LogPartialTask`, `SkipTask`, `UndoOrCorrectTask` UseCases & `TargetAttributionPort` wiring (Phase 5.3).
- Today Screen UI, navigation shell updates (`/today` default route switch), and Habit quick-add/management UI (Phase 5.4–5.5).
- Notification Engine / WorkManager / AlarmManager, Adaptive Assistant, XP/gamification, AI, and Supabase Auth/cloud sync (Phase 6+).

---

## 3. Approved Phase 5.0 Decisions Implemented

| Decision ID | Approved Decision | Phase 5.1 Implementation |
|---|---|---|
| **Decision 1** | **Flexible Weekly Targets:** Represent dynamically without generating 7 artificial daily tasks | Added `FlexibleWeeklyProgress` value object in `daily_task_source_key.dart` formatting `'Flexible this week — X/N completed'` (`targetCount` 1..7) |
| **Decision 2** | **Independent Habits Domain + Data:** Decoupled from Resolution lifecycle rules, no full Habit UI | Built `lib/features/habits/` (`Habit`, `HabitPauseRecord`, `HabitLifecyclePolicy`, `HabitRecurrenceEvaluator`, `HabitRepository`, Drift table & data layer) |
| **Decision 3** | **30-Day Historical Correction Window:** `[today - 30 days, today]` editable; older read-only; future (`> today`) blocked | Enforced via `HistoricalCorrectionPolicy` (`correctionWindowDays = 30`) and `DailyTaskLifecyclePolicy` |
| **Decision 4** | **Primary Route Preserved:** Keep `/resolutions` until Today UI ships | `AppRoutes.resolutions` (`'/resolutions'`) retained as `initialLocation` in `app_router.dart` |
| **Decision 5** | **Real IANA Timezone:** Use `flutter_timezone` with `'UTC'` fallback; avoid `.timeZoneName` | Added `flutter_timezone: ^5.1.1`, `FlutterTimezoneService`, and `SystemAppClock.updateIanaTimezone` |

---

## 4. Feature-First Architecture & Module Boundaries

Phase 5.1 extends the feature-first modular monolith while respecting strict dependency isolation:
- `lib/features/daily_accountability/` owns `daily_tasks` and `activity_logs` tables through its repository/datasource only.
- `lib/features/habits/` owns `habits` and `habit_pause_history` tables independently of `features/resolutions/`.
- Domain layers (`domain/`) contain no Flutter UI widgets or Drift `Table`/`Row` imports (exception: shared `LocalDate`, `DomainValidationException`, `InvalidLifecycleTransitionException`, and `ResolutionSchedule.maskForWeekday`).
- `DailyTaskStatus` is canonically defined in `lib/features/daily_accountability/domain/enums/daily_task_status.dart` and re-exported by [daily_schedule_sync_port.dart](../lib/features/resolutions/domain/ports/daily_schedule_sync_port.dart) to eliminate duplicate enums across module contracts.

---

## 5. Daily Accountability Domain Layer (`lib/features/daily_accountability/domain/`)

- **Enums:**
  - `DailyTaskStatus` (`not_started`, `in_progress`, `completed`, `partially_completed`, `missed`, `intentionally_skipped`) with `isResolved`, `isUnfinished`, and `fromStorageKey`.
  - `ActivitySourceType` (`resolution`, `habit`).
  - `ActivityLogEventType` (`completed`, `partially_completed`, `intentionally_skipped`, `missed`, `reverted`).
- **Entities & Value Objects:**
  - `DailyTask` (plan entity with `sourceKey` getter, `scheduleVersionId`, `slotIndex`, display/quantity snapshots, `timezone`, `completedAtUtcMillis`).
  - `ActivityLog` (immutable execution ledger entity supporting `supersedesLogId` and `isCurrent` so corrections/reversals append non-destructively).
  - `DailyTaskSourceKey` (equality & hashing on `(sourceType, sourceId, localDate, slotIndex)`), `BoundedDateRange` (validates `toDateInclusive >= fromDate`), `FlexibleWeeklyProgress`.
- **Policies:**
  - `HistoricalCorrectionPolicy`: allows `[today - 30 days, today]` (`assertEditable`, `isEditableDate`, `isFutureDate`, `oldestPermittedDate`).
  - `DailyTaskLifecyclePolicy`: validates `statusAfterReversal` (`notStarted` if `taskDate == today`, `missed` if `taskDate < today`), `requiresActivityLog`, `canTransition`, `assertTransitionAllowed`, and `isSystemRollover` (`notStarted`/`inProgress` -> `missed` for past dates).
- **Repository Contract:** `DailyAccountabilityRepository`.

---

## 6. Independent Habits Domain Layer (`lib/features/habits/domain/`)

- **Entities:**
  - `Habit` (`HabitStatus { active, paused, archived }`, `HabitCategory`, `HabitRecurrenceType { daily, selectedWeekdays, customInterval }`), with pure `matchesRecurrenceOn(LocalDate date)` evaluating `startDate`, weekday bitmasks, and interval anchoring (`intervalAnchorDate ?? startDate`).
  - `HabitPauseRecord` with half-open `[pausedLocalDate, resumedLocalDate)` closed intervals, closed `[pausedLocalDate, today]` open pause windows, and `close(...)` helper.
- **Policies & Services:**
  - `HabitLifecyclePolicy`: allows `active <-> paused`, `active -> archived`, `paused -> archived`, and `archived -> paused`, while rejecting self-transitions and direct `archived -> active`.
  - `HabitRecurrenceEvaluator`: checks `habit.status == HabitStatus.active`, absence of covering `HabitPauseRecord`, and `habit.matchesRecurrenceOn(date)`.
- **Repository Contract:** `HabitRepository`.

---

## 7. Timezone & Deterministic Clock Foundation (`flutter_timezone`)

- Added dependency `flutter_timezone: ^5.1.1` in `pubspec.yaml`.
- Created [timezone_service.dart](../lib/core/utils/timezone_service.dart) defining `AppTimezoneService` and `FlutterTimezoneService`:
  - `isPlausibleIanaIdentifier(String?)` accepts `'UTC'` or slash-containing identifiers (`Region/City`, `Etc/...`) and rejects abbreviations (`'IST'`, `'PST'`, blank/`null`).
  - `getLocalIanaTimezone()` safely catches `MissingPluginException`, `PlatformException`, and unexpected errors, returning `fallbackTimezone` (`'UTC'`).
- Updated [clock.dart](../lib/core/utils/clock.dart):
  - `SystemAppClock({String initialTimezone = 'UTC'})` initializes safely to `'UTC'` if the initial identifier fails IANA validation.
  - `updateIanaTimezone(String)` trims and updates cached timezone only for plausible IANA identifiers; `currentTimezoneName()` never calls `DateTime.now().timeZoneName`.

---

## 8. Drift `v2` Schema Design (`daily_tasks`, `activity_logs`, `habits`, `habit_pause_history`)

Added four Drift `Table` definitions under `lib/core/database/tables/` and registered them in `@DriftDatabase` (`schemaVersion => 2`):
1. `DailyTasks` (`@DataClassName('DailyTaskRow')`, `daily_tasks`): stores task plans, snapshots, `status`, `timezone`, `created_at`, `updated_at`, `completed_at`, `deleted_at`, plus SQL `CHECK` constraints (`source_type IN ('resolution', 'habit')`, `slot_index >= 0`, non-blank `title_snapshot`, `preferred_time_minutes BETWEEN 0 AND 1439`, `expected_duration_minutes > 0`, `planned_quantity > 0`).
2. `ActivityLogs` (`@DataClassName('ActivityLogRow')`, `activity_logs`): foreign key `daily_task_id` -> `DailyTasks.id` (`ON DELETE CASCADE`), `event_type`, `actual_quantity`, `quantity_unit`, `actual_duration_minutes`, `supersedes_log_id`, `is_current` (`CHECK (is_current IN (0, 1))`), `occurred_at`, `created_at`, plus non-negative checks.
3. `Habits` (`@DataClassName('HabitRow')`, `habits`): independent habit configuration with `CHECK` constraints (`length(trim(title)) BETWEEN 1 AND 120`, `status IN ('active', 'paused', 'archived')`, `target_quantity > 0`, `interval_days >= 1`, `preferred_time_minutes` `0..1439`, `expected_duration_minutes > 0`).
4. `HabitPauseHistory` (`@DataClassName('HabitPauseRow')`, `habit_pause_history`): foreign key `habit_id` -> `Habits.id` (`ON DELETE CASCADE`) storing pause/resume timestamps, local dates, and optional reason.

---

## 9. Database Indexes & Uniqueness Constraints (`v2`)

`_createV2Indexes()` in [app_database.dart](../lib/core/database/app_database.dart) creates seven indexes:
- `uq_daily_task_source_slot`: `UNIQUE INDEX` on `daily_tasks(source_type, source_id, local_date, slot_index) WHERE deleted_at IS NULL` (`BR-17` duplicate task prevention).
- `idx_daily_tasks_date_status`: index on `daily_tasks(local_date, status) WHERE deleted_at IS NULL`.
- `idx_daily_tasks_source_date`: index on `daily_tasks(source_type, source_id, local_date)`.
- `uq_activity_log_current_task`: `UNIQUE INDEX` on `activity_logs(daily_task_id) WHERE is_current = 1` (guarantees at most one current log per task while allowing unlimited historical `is_current = 0` logs).
- `idx_activity_logs_source_date`: index on `activity_logs(source_type, source_id, logged_local_date, is_current, occurred_at DESC)`.
- `idx_habits_status`: index on `habits(status, created_at) WHERE deleted_at IS NULL`.
- `uq_habit_open_pause`: `UNIQUE INDEX` on `habit_pause_history(habit_id) WHERE resumed_at IS NULL` (guarantees at most one active open pause per habit).

---

## 10. Transactional `v1 -> v2` Migration Strategy

- `AppDatabase.schemaVersion => 2`.
- `onCreate`: runs `m.createAll()`, `_createV1Indexes()`, and `_createV2Indexes()`.
- `onUpgrade`: when `from < 2 && to >= 2`, executes inside `await transaction(() async { ... })`:
  - `m.createTable(dailyTasks)`, `m.createTable(activityLogs)`, `m.createTable(habits)`, `m.createTable(habitPauseHistory)`
  - `_createV2Indexes()`
  - Zero destructive operations; no `v1` tables or rows are modified.
  - Unsupported transitions throw `StateError('Unsupported database migration from v$from to v$to.')`.
- `beforeOpen`: continues executing `PRAGMA foreign_keys = ON;`.

---

## 11. Daily Accountability Data Layer (Mappers, LocalDataSource & Repository)

- [daily_accountability_mappers.dart](../lib/features/daily_accountability/data/mappers/daily_accountability_mappers.dart): bidirectional `DailyTaskRow <-> DailyTask` and `ActivityLogRow <-> ActivityLog` conversions with `LocalDate.parse` / `toIsoString()` and Drift `Value(...)`.
- [daily_accountability_local_datasource.dart](../lib/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart):
  - Indexed lookups (`getTaskById`, `findTaskBySourceKey`, `getTasksForDate`, `watchTasksForDate`, `getTasksInRange`).
  - Atomic `recordActivityAndTransitionTask` transaction: upserts `updatedTask`, flips prior `is_current = 1` rows for that task to `0`, and inserts `newLog`.
  - Ordered, paginated `getActivityHistoryForSource` (`limit` / `offset` on bounded date ranges).
- [drift_daily_accountability_repository.dart](../lib/features/daily_accountability/data/repositories/drift_daily_accountability_repository.dart): enforces non-empty `titleSnapshot`, `newLog.dailyTaskId == updatedTask.id`, `newLog.isCurrent == true`, and `limit > 0 && offset >= 0` before delegating.

---

## 12. Habits Data Layer (Mappers, LocalDataSource & Repository)

- [habit_mappers.dart](../lib/features/habits/data/mappers/habit_mappers.dart): bidirectional `HabitRow <-> Habit` and `HabitPauseRow <-> HabitPauseRecord` conversions.
- [habit_local_datasource.dart](../lib/features/habits/data/datasources/habit_local_datasource.dart): status queries, `watchByStatuses`, active habit queries, pause history / open pause queries, and atomic transactions (`applyPause`, `applyResume`, `updateStatus`).
- [drift_habit_repository.dart](../lib/features/habits/data/repositories/drift_habit_repository.dart): validates trimmed habit title length (`1..120`) and delegates transactional pause/resume/status updates.

---

## 13. Riverpod Dependency Injection & Startup Initialization

- [daily_accountability_providers.dart](../lib/features/daily_accountability/presentation/providers/daily_accountability_providers.dart): exposes `dailyAccountabilityLocalDataSourceProvider` and `dailyAccountabilityRepositoryProvider` backed by `appDatabaseProvider`.
- [habit_providers.dart](../lib/features/habits/presentation/providers/habit_providers.dart): exposes `habitLocalDataSourceProvider`, `habitRepositoryProvider`, and `habitRecurrenceEvaluatorProvider`.
- [resolution_providers.dart](../lib/features/resolutions/presentation/providers/resolution_providers.dart): exposes `appTimezoneServiceProvider`, `systemAppClockProvider`, `appClockProvider`, and non-blocking `appTimezoneInitProvider` (`FutureProvider<String>`).
- [app.dart](../lib/app/app.dart): invokes `ref.watch(appTimezoneInitProvider)` inside `ResolutionAssistantApp.build` so timezone initialization starts lazily without blocking first frame rendering.

---

## 14. Resolution Module Port Integration & Remaining `_NoopDailyScheduleSyncPort`

Per Phase 5.0/5.1 scope, [resolution_providers.dart](../lib/features/resolutions/presentation/providers/resolution_providers.dart) preserves `_NoopDailyScheduleSyncPort` for `DailyScheduleSyncPort` during Phase 5.1. Full task generation (`syncTasksForResolution`, `cancelFutureTasks`) and `getActivityHistory` bridging via `DriftDailyScheduleSyncAdapter` belong to Phase 5.2 (Task Generation Engine) and Phase 5.3–5.4. Only the shared enum `DailyTaskStatus` was consolidated into `features/daily_accountability/` and re-exported cleanly via `daily_schedule_sync_port.dart`.

---

## 15. Navigation & Primary Landing Route Preservation (`/resolutions`)

Verified in [app_router.dart](../lib/app/router/app_router.dart):
- `AppRoutes.resolutions` (`'/resolutions'`) remains `GoRouter.initialLocation`.
- Existing routes (`/resolutions`, `/resolutions/create`, `/resolutions/:id`, `/design-showcase`) and ID validation regex (`^[A-Za-z0-9_-]{1,64}$`) remain unchanged.
- `/today` is intentionally not registered until Phase 5.5.

---

## 16. Security, Privacy & Error-Masking Compliance (`docs/07`)

- **Parameterized SQL:** All Drift queries and migration SQL use bound parameters or static schema DDL (`PRAGMA user_version`, `PRAGMA foreign_keys`, `sqlite_master` queries only in tests).
- **Sensitive Content Privacy:** User-authored notes (`activity_logs.note`), habit descriptions, and pause reasons remain stored locally in SQLite without telemetry, debug logging of user fields, or cloud transmission.
- **Boundary & Input Validation:** Repositories validate entity bounds (`titleSnapshot`, `Habit.title`, `BoundedDateRange`, `limit`/`offset`, `isCurrent`) via `DomainValidationException` before DB writes, and UI-facing error masking (`AppErrorMapper`) remains isolated from domain layers.

---

## 17. Modularity & File Size Audit (Measured Line Counts)

All Phase 5.1 production files are well below the 200–300 line target and 400-line warning threshold (`docs/07`):

| File | Measured Lines |
|---|---:|
| `lib/features/habits/domain/entities/habit.dart` | 194 |
| `lib/core/database/app_database.dart` | 146 |
| `lib/features/daily_accountability/domain/policies/daily_task_lifecycle_policy.dart` | 128 |
| `lib/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart` | 123 |
| `lib/features/daily_accountability/data/repositories/drift_daily_accountability_repository.dart` | 117 |
| `lib/features/daily_accountability/domain/entities/daily_task.dart` | 100 |
| `lib/features/daily_accountability/data/mappers/daily_accountability_mappers.dart` | 93 |
| `lib/features/habits/data/mappers/habit_mappers.dart` | 92 |
| `lib/features/habits/data/repositories/drift_habit_repository.dart` | 89 |
| `lib/features/habits/data/datasources/habit_local_datasource.dart` | 81 |
| `lib/features/daily_accountability/domain/value_objects/daily_task_source_key.dart` | 69 |
| `lib/features/habits/domain/entities/habit_pause_record.dart` | 49 |
| `lib/core/database/tables/habits_table.dart` | 44 |
| `lib/features/daily_accountability/domain/entities/activity_log.dart` | 44 |
| `lib/core/utils/timezone_service.dart` | 40 |
| `lib/features/daily_accountability/domain/repositories/daily_accountability_repository.dart` | 39 |
| `lib/features/daily_accountability/domain/policies/historical_correction_policy.dart` | 38 |
| `lib/core/utils/clock.dart` | 37 |
| `lib/core/database/tables/daily_tasks_table.dart` | 37 |
| `lib/core/database/tables/activity_logs_table.dart` | 37 |
| `lib/features/habits/domain/repositories/habit_repository.dart` | 32 |
| `lib/features/habits/domain/policies/habit_lifecycle_policy.dart` | 30 |
| `lib/features/daily_accountability/domain/enums/daily_task_status.dart` | 26 |
| `lib/features/habits/domain/services/habit_recurrence_evaluator.dart` | 21 |
| `lib/core/database/tables/habit_pause_history_table.dart` | 19 |
| `lib/features/daily_accountability/presentation/providers/daily_accountability_providers.dart` | 19 |
| `lib/features/habits/presentation/providers/habit_providers.dart` | 19 |
| `lib/features/daily_accountability/domain/enums/activity_log_event_type.dart` | 16 |
| `lib/features/daily_accountability/domain/enums/activity_source_type.dart` | 13 |

*(Generated code `lib/core/database/app_database.g.dart` is 14,119 lines and excluded from manual modularity limits.)*

---

## 18. Scalability & Query Performance Controls

- Composite partial and covering indexes match expected Phase 5.2–5.6 access patterns (`local_date, status WHERE deleted_at IS NULL`, `source_type, source_id, local_date`, `source_type, source_id, logged_local_date, is_current, occurred_at DESC`).
- Date-window queries enforce explicit `BoundedDateRange` boundaries rather than loading full history.
- Activity history reads enforce SQL `LIMIT`/`OFFSET` pagination (`getActivityHistoryForSource`), avoiding full-ledger scans.
- `appTimezoneInitProvider` resolves once and updates `SystemAppClock` asynchronously without blocking UI startup.

---

## 19. `drift_dev SchemaVerifier` Limitation & Verified SQLite Migration Strategy

**Observed Upstream Limitation:**  
Attempting `dart run drift_dev schema dump` failed because `drift_dev 2.34.0` has a compile-time API mismatch (`GeneratedDatabase.schema` / `allSchemaEntities` under `drift3_preview/src/database/db_base.dart`) against `drift 2.34.4`, and `flutter pub upgrade drift drift_dev --dry-run` confirmed Flutter `3.41.5` SDK pins prevent upgrading `drift_dev` in this environment. Consequently, generated Drift `SchemaVerifier` (`drift_schemas/`) could not be compiled or executed.

**Verified Replacement Used:**  
Before modifying `AppDatabase`, the exact `v1` SQLite DDL (all 6 `CREATE TABLE` statements and 8 indexes) was captured directly from unmodified `v1` `AppDatabase` into [v1_schema_snapshot.dart](../test/core/database/v1_schema_snapshot.dart). [app_database_migration_test.dart](../test/core/database/app_database_migration_test.dart) initializes genuine temp-file SQLite databases (`PRAGMA user_version = 1`) with this `v1` schema + populated `v1` rows across all 6 tables, opens `AppDatabase` (`schemaVersion => 2`) to trigger the real SQLite `onUpgrade(m, 1, 2)` path, validates `PRAGMA user_version == 2`, `PRAGMA foreign_keys == 1`, all 10 tables, all 7 `v2` indexes, full `v1` data preservation, `v2` constraints, and close/reopen persistence.

---

## 20. Unit Test Coverage & Verification

- [timezone_service_test.dart](../test/core/utils/timezone_service_test.dart) (`3` tests): IANA identifier validation, `'UTC'`/custom safe fallback when platform plugin channel is absent, `SystemAppClock` non-IANA rejection & valid trimmed updates.
- [daily_task_lifecycle_policy_test.dart](../test/features/daily_accountability/domain/policies/daily_task_lifecycle_policy_test.dart) (`8` tests): 30-day editable window `[today - 30, today]`, future/31-day read-only rejection, `statusAfterReversal`, `requiresActivityLog`, all transition rules & `isSystemRollover`, `FlexibleWeeklyProgress`, `BoundedDateRange`.
- [habit_recurrence_evaluator_test.dart](../test/features/habits/domain/services/habit_recurrence_evaluator_test.dart) (`5` tests): `HabitLifecyclePolicy` transitions, daily/weekday/interval recurrence evaluation, paused/archived status suppression, half-open closed pauses & open pause windows.

---

## 21. Genuine `v1 -> v2` Migration Test Coverage & Verification

- [app_database_migration_test.dart](../test/core/database/app_database_migration_test.dart) (`2` multi-step temp-file SQLite tests):
  1. Empty `v1` SQLite database -> `v2` upgrade: asserts `user_version == 2`, `foreign_keys == 1`, all 10 tables & 7 `v2` indexes present, new tables writable, and close/reopen persistence.
  2. Populated `v1` database -> `v2` upgrade: seeds all 6 `v1` tables (`resolutions`, `resolution_schedules`, `resolution_milestones`, `resolution_pause_history`, `resolution_audit_events`, `target_progress_logs`), migrates to `v2`, verifies 100% row survival, verifies `uq_daily_task_source_slot`, historical + single current log via `uq_activity_log_current_task`, `uq_habit_open_pause`, `ON DELETE CASCADE` on `habit_pause_history`, and close/reopen persistence.

---

## 22. Repository & Transaction Atomicity Test Coverage & Verification

- [drift_daily_accountability_repository_test.dart](../test/features/daily_accountability/data/drift_daily_accountability_repository_test.dart) (`3` tests): CRUD/source-key lookup, duplicate slot rejection, date sorting, `watchTasksForDate`, bounded range queries, atomic `recordActivityAndTransitionTask` superseding chain & rollback upon SQLite `CHECK` violation, and paginated `getActivityHistoryForSource`.
- [drift_habit_repository_test.dart](../test/features/habits/data/drift_habit_repository_test.dart) (`2` tests): title validation, active/status watches, atomic `applyPause`, single-open-pause enforcement & rollback, `applyResume`, and archiving paused habits cleanly.

---

## 23. Observed Verification Commands, Platform Constraints & Environment Notes

- **Environment:** Windows (`windows_x64`), Flutter `3.41.5`, Dart SDK `^3.11.3`. Local Android SDK is not installed on this workstation; **physical Android device / emulator execution of `flutter_timezone` was not performed**.
- **Code Generation:** `dart run build_runner build --delete-conflicting-outputs` exited with code `0` (`wrote 201 outputs`).
- **Formatting & Fixes:** `dart fix --apply` resolved 39 `prefer_const_constructors` infos in Phase 5.1 tests; `dart format .` completed with exit code `0` (`118 files (0 changed)`).
- **Static Analysis:** `flutter analyze` exited with code `0` (`No issues found!`).
- **Test Suite:** `flutter test --timeout 30s` exited with code `0` (`73/73` tests passed: 50 existing tests + 23 new Phase 5.1 tests, zero skipped or relaxed assertions).

---

## 24. Readiness Gate & Exact Handoff to Phase 5.2

Phase 5.1 is complete, formatted, statically clean, and fully tested (`73/73` passing). The repository is ready for **Phase 5.2 — Daily Task Generation Engine**:
- Implement deterministic daily task materialization over the 14-day horizon for scheduled Resolutions and eligible active Habits using `uq_daily_task_source_slot` idempotency.
- Implement system rollover transitioning past unfinished (`not_started` / `in_progress`) tasks to `missed` using `DailyTaskLifecyclePolicy.canTransition(..., isSystemRollover: true)`.
- Replace `_NoopDailyScheduleSyncPort` with a concrete Drift adapter syncing future tasks whenever Resolutions are created, edited, paused, resumed, completed, closed, or archived, plus dynamic `FlexibleWeeklyProgress` aggregation.
