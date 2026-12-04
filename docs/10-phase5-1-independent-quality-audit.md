# Phase 5.1 — Independent Quality Audit & Architecture Verification

**Project:** Resolution Assistant  
**Scope:** Independent architecture, database, domain, timezone, security, modularity, and QA audit of **Phase 5.1 (Daily Accountability & Habits Foundation)**  
**Audit Method:** Read-only source/schema/test inspection and full verification command execution (no source, schema, test, or dependency modifications performed).

---

## A. Executive Summary

- **Overall Audit Result:** **READY WITH CONDITIONS** (`73/73` unit/migration/repository/widget tests pass; `dart format` and `flutter analyze` exit `0` with zero issues; `v1 -> v2` schema and core repository transactions are sound, **but** concrete Phase 5.2 prerequisite repository gaps, subtle domain/schema enforcement omissions, an asynchronous startup timezone race, and untested migration failure rollback remain).
- **Phase 5.1 Readiness:** The schema foundation (`schemaVersion => 2`), domain policies, and local repository isolation are cleanly structured for Phase 5.2, provided the required Phase 5.2 contract additions and identified policy/constraint gaps are addressed before enabling automated daily task generation and cancellation.
- **Major Strengths:**
  - Strict separation of planned tasks (`daily_tasks`) from append-only factual execution ledgers (`activity_logs`), protected by `uq_daily_task_source_slot` and `uq_activity_log_current_task` partial unique indexes (`lib/core/database/app_database.dart:107-141`).
  - Independent `features/habits/` module without shared Resolution lifecycle coupling (`HabitLifecyclePolicy`, `HabitRecurrenceEvaluator`, `HabitPauseHistory` table).
  - Clean modular file sizes: all 29 handwritten Phase 5.1 `lib/` files are under `200` lines (`9–194` lines).
  - Real SQLite file `v1 -> v2` migration tests (`app_database_migration_test.dart`) using an exact `v1` DDL snapshot (`v1_schema_snapshot.dart`) verified against `v1` table definitions.
- **Major Risks:**
  1. `DailyAccountabilityRepository` / `DailyAccountabilityLocalDataSource` lack batch upsert by `(source_type, source_id, local_date, slot_index)`, future unfinished-task cancellation (`>= fromDate`), and past unfinished rollover queries needed directly by Phase 5.2 and `DailyScheduleSyncPort`.
  2. `DailyTaskLifecyclePolicy.requiresActivityLog` returns `false` for `completed -> inProgress` (`daily_task_lifecycle_policy.dart:18-27, 93-97`), risking orphaned `is_current = 1` completion logs when callers follow policy queries blindly.
  3. Non-awaited `appTimezoneInitProvider` (`app.dart:16`) introduces an early-startup window where `SystemAppClock` combines local `DateTime.now()` dates with `'UTC'` timezone strings, and Android native `flutter_timezone` execution is **NOT VERIFIED** (no local Android SDK/emulator).
  4. Migration rollback on mid-upgrade SQLite failure (Scenario G) is **NOT VERIFIED** by an automated test, and Drift `SchemaVerifier` remains blocked by upstream `drift_dev 2.34.0` vs `drift 2.34.4`.

---

## B. Audit Scope

### Inspected Files & Modules
- **Dependencies & Android Config:** `pubspec.yaml`, `pubspec.lock`, `android/app/src/main/AndroidManifest.xml`
- **Database & Codegen:** `lib/core/database/app_database.dart`, `lib/core/database/app_database.g.dart` (generated schema version/table/manager inspection), `lib/core/database/database_provider.dart`, all 10 table files under `lib/core/database/tables/`
- **Core Utilities & Startup:** `lib/core/utils/timezone_service.dart`, `lib/core/utils/clock.dart`, `lib/core/utils/local_date.dart`, `lib/core/utils/app_error_mapper.dart`, `lib/app/app.dart`, `lib/app/router/app_router.dart`
- **Daily Accountability Feature:** all files under `lib/features/daily_accountability/` (`domain/`, `data/`, `presentation/providers/`)
- **Habits Feature:** all files under `lib/features/habits/` (`domain/`, `data/`, `presentation/providers/`)
- **Resolutions Contracts & Integration:** `lib/features/resolutions/domain/ports/daily_schedule_sync_port.dart`, `lib/features/resolutions/domain/repositories/resolution_repository.dart`, `lib/features/resolutions/domain/usecases/resolution_usecase_helpers.dart`, `lib/features/resolutions/domain/entities/resolution_schedule.dart`, `lib/features/resolutions/domain/entities/resolution_pause_record.dart`, `lib/features/resolutions/domain/calculators/activity_consistency_calculator.dart`, `lib/features/resolutions/presentation/providers/resolution_providers.dart`
- **Tests:** `test/core/database/v1_schema_snapshot.dart`, `test/core/database/app_database_test.dart`, `test/core/database/app_database_migration_test.dart`, `test/core/utils/timezone_service_test.dart`, `test/features/daily_accountability/domain/policies/daily_task_lifecycle_policy_test.dart`, `test/features/daily_accountability/data/drift_daily_accountability_repository_test.dart`, `test/features/habits/domain/services/habit_recurrence_evaluator_test.dart`, `test/features/habits/data/drift_habit_repository_test.dart`
- **Plugin Package Source & Docs:** `flutter_timezone-5.1.1/lib/flutter_timezone.dart`, `docs/08-daily-accountability-architecture.md`, `docs/09-phase5-1-implementation-report.md`

### Executed Read-Only Verification Commands
- `dart format --output=none --set-exit-if-changed .` (exit `0`)
- `flutter analyze` (exit `0`)
- `flutter test --timeout 30s` (exit `0`, `73` passed)

---

## C. Verification Matrix

| Area | Status | Basis |
|---|---|---|
| Database migration (`v1 -> v2`) | **PASS WITH LIMITATIONS** | Real SQLite `onUpgrade` tested for empty & populated DBs + reopen; Drift `SchemaVerifier` unavailable (`drift_dev` mismatch) and Scenario G rollback untested |
| Schema integrity & constraints | **PASS WITH LIMITATIONS** | All 4 tables, PKs, FKs (`CASCADE`), 7 `v2` indexes verified; several SQL `CHECK` / self-FK constraints missing (`status`, `event_type`, pause bounds, `supersedes_log_id`) |
| Daily Accountability domain correctness | **PASS WITH LIMITATIONS** | Entities, IDs, 30-day policy, and rollover rules are clean; subtle mismatch between `completed -> inProgress` and `requiresActivityLog` |
| Habit recurrence & lifecycle | **PASS WITH LIMITATIONS** | Daily/weekday/interval recurrence and half-open pause logic work; custom-interval & weekday validation missing at DB/repository save boundary |
| Historical correction policy | **PASS** | Pure local calendar-date arithmetic (`LocalDate.differenceInDays` via UTC midnight) verified at `today`, `-30`, `-31`, `+1` boundaries |
| Timezone & clock handling | **PASS WITH LIMITATIONS** | `FlutterTimezoneService` & `SystemAppClock` unit-tested on Windows; startup async race exists (`'UTC'` initial state) and Android native channel **NOT VERIFIED** |
| Repository correctness | **PASS WITH LIMITATIONS** | Atomic `recordActivityAndTransitionTask` and Habit pause/resume transactions verified; missing Phase 5.2 batch/cancel/rollover contracts and key-based upsert |
| Architecture & modularity | **PASS WITH LIMITATIONS** | Clean feature isolation & small files (`<= 194` lines); minor `habits -> resolutions` import for weekday mask helper and unbounded `DailyScheduleSyncPort.getActivityHistory` |
| Security & privacy | **PASS WITH LIMITATIONS** | Parameterized Drift queries, masked UI errors (`AppErrorMapper`), `android:allowBackup="false"` confirmed; SQLite DB itself is unencrypted and `owner_id` scoping is unvalidated |
| Test quality | **PASS WITH LIMITATIONS** | Meaningful real-SQLite tests (`73/73` pass); lacks failure-rollback migration test, year/leap/DST boundary tests, and multi-slot consistency test |
| Phase 5.2 readiness | **READY WITH CONDITIONS** | Core schema & domain support Phase 5.2, but 4 repository/sync contract gaps must be implemented early in Phase 5.2 |

---

## D. Detailed Findings

### D.1 High / Medium Findings

1. **[High] `DailyAccountabilityRepository` lacks idempotent source-key upsert, task cancellation, and rollover queries required by Phase 5.2**
   - **File:** `lib/features/daily_accountability/domain/repositories/daily_accountability_repository.dart` (lines 9–39); `lib/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart` (lines 11–13)
   - **Class/Method:** `DailyAccountabilityRepository`, `DailyAccountabilityLocalDataSource.upsertTask`
   - **Evidence:** `upsertTask` executes `_db.into(_db.dailyTasks).insertOnConflictUpdate(task)` (line 12), which resolves conflicts ONLY on the primary key (`id`), whereas duplicate scheduling is guarded by partial unique index `uq_daily_task_source_slot(source_type, source_id, local_date, slot_index) WHERE deleted_at IS NULL` (`app_database.dart:109-111`). Meanwhile, `DailyAccountabilityRepository` provides no `cancelUnfinishedTasksFrom` (needed by `DailyScheduleSyncPort.cancelFutureTasks`), no batch generation method, and no query for overdue unfinished tasks (`localDate < today && status IN ('not_started', 'in_progress')`).
   - **Why it matters:** If Phase 5.2 generates a new UUID `id` for an already-existing `(source_type, source_id, local_date, slot_index)` and calls `saveOrUpdateTask`, SQLite throws `SqliteException` instead of idempotently skipping/updating. Phase 5.2 also cannot implement `DriftDailyScheduleSyncAdapter` or system rollover cleanly through the current repository contract.
   - **Recommended correction:** Add transactional methods at the start of Phase 5.2: `ensureGeneratedTasks(List<DailyTask>)` (or `upsertMissingBySourceKey` ignoring existing `uq_daily_task_source_slot` rows), `cancelUnfinishedFutureTasks({required ActivitySourceType sourceType, required String sourceId, required LocalDate fromDate})`, and `getUnfinishedTasksBefore(LocalDate date)` / `markTasksMissed(...)`.

2. **[Medium] `DailyTaskLifecyclePolicy` allows `completed -> inProgress` without requiring an `ActivityLog`**
   - **File:** `lib/features/daily_accountability/domain/policies/daily_task_lifecycle_policy.dart` (lines 18–27, 80–101)
   - **Class/Method:** `DailyTaskLifecyclePolicy.requiresActivityLog`, `DailyTaskLifecyclePolicy._canTransitionFromResolved`
   - **Evidence:** Lines 93–97 allow `DailyTaskStatus.completed` or `DailyTaskStatus.partiallyCompleted` on `today` to transition to `DailyTaskStatus.inProgress` even when `isReversal == false`. Yet lines 18–27 (`requiresActivityLog`) return `false` when `to == DailyTaskStatus.inProgress && isReversal == false`. Meanwhile `completed -> notStarted` on `today` strictly requires `isReversal == true`.
   - **Why it matters:** Phase 5.3 UseCases relying on `requiresActivityLog` before `completed -> inProgress` could update `daily_tasks.status` to `in_progress` while leaving the previous `completed` `ActivityLog` (`is_current = 1`) in `activity_logs` and leaving `TargetProgressLogs` credited.
   - **Recommended correction:** Either require `isReversal: true` in `_canTransitionFromResolved` for `to == DailyTaskStatus.inProgress` (writing a `reverted` `ActivityLog` and zeroing target progress), or update `requiresActivityLog` to accept `from` status and return `true` whenever leaving a resolved state (`from.isResolved`).

3. **[Medium] Startup timezone initialization race and absent runtime refresh**
   - **File:** `lib/app/app.dart` (lines 13–17); `lib/features/resolutions/presentation/providers/resolution_providers.dart` (lines 77–96); `lib/core/utils/clock.dart` (lines 14–36)
   - **Class/Method:** `ResolutionAssistantApp.build`, `appTimezoneInitProvider`, `SystemAppClock`
   - **Evidence:** `ResolutionAssistantApp.build` calls `ref.watch(appTimezoneInitProvider)` asynchronously without blocking or triggering downstream re-sync. `systemAppClockProvider` initializes synchronously with `_cachedIanaTimezone = 'UTC'`. `todayLocal()` reads OS `DateTime.now()` (system local time) while `currentTimezoneName()` returns `'UTC'` until `FlutterTimezone.getLocalTimezone()` resolves. Additionally, `FutureProvider` executes once for `ProviderScope` lifetime and does not refresh on app resume / timezone change.
   - **Why it matters:** Early writes immediately after launch (creating a Resolution, Habit, or Phase 5.2 Task) can record `timezone: 'UTC'` alongside a non-UTC `todayLocal()`. Long-running Android sessions across travel/DST changes keep stale IANA names unless invalidated.
   - **Recommended correction:** Document startup timing assumptions; trigger `ref.invalidate(appTimezoneInitProvider)` on `AppLifecycleState.resumed` (or await initial timezone resolution during app bootstrap before enabling write actions).

4. **[Medium] Missing database `CHECK` and self-FK constraints relative to domain invariants**
   - **File:** `lib/core/database/tables/daily_tasks_table.dart` (lines 29–36), `lib/core/database/tables/activity_logs_table.dart` (lines 21, 31–36), `lib/core/database/tables/habits_table.dart` (lines 37–44), `lib/core/database/tables/habit_pause_history_table.dart` (lines 7–19)
   - **Tables:** `daily_tasks`, `activity_logs`, `habits`, `habit_pause_history`
   - **Evidence:**
     - `daily_tasks.status` lacks `CHECK (status IN ('not_started', 'in_progress', 'completed', 'partially_completed', 'missed', 'intentionally_skipped'))` (unlike `habits.status`, which does enforce an enum `CHECK`).
     - `activity_logs.event_type` lacks an enum `CHECK`, and `supersedes_log_id` lacks `REFERENCES activity_logs(id)` (or self-FK validation).
     - `habit_pause_history` lacks `CHECK (resumed_local_date IS NULL OR resumed_local_date >= paused_local_date)` and `CHECK (resumed_at IS NULL OR resumed_at >= paused_at)`.
     - `habits` (`category`, `recurrence_type`) lack enum `CHECK`s and custom-interval non-null checks (`recurrence_type != 'custom_interval' OR interval_days >= 1`).
   - **Why it matters:** Raw/buggy writes or future schema consumers can persist invalid state combinations (e.g., `resumed_local_date < paused_local_date` or `custom_interval` habit with `interval_days IS NULL`) that SQLite will silently accept.
   - **Recommended correction:** Because SQLite `ALTER TABLE` cannot add `CHECK` constraints cleanly after creation, enforce missing invariants in domain/repository validation (`Habit` / `DailyTask` validation helpers) or schedule table recreation if a future `v3` migration is ever required.

5. **[Medium] Migration failure rollback (Scenario G) is untested, and `SchemaVerifier` is unrunnable**
   - **File:** `test/core/database/app_database_migration_test.dart` (lines 1–365); `pubspec.lock` (lines 196–211)
   - **Evidence:** `app_database_migration_test.dart` tests empty `v1 -> v2` and populated `v1 -> v2` success paths plus reopen persistence, but does not test mid-migration failure rollback (e.g., pre-existing conflicting index/table causing `onUpgrade` to throw and asserting `user_version` remains `1`). Separately, `drift_dev 2.34.0` cannot execute `schema dump` / `SchemaVerifier` against `drift 2.34.4`.
   - **Why it matters:** While `app_database.dart:50` wraps `v1 -> v2` inside `transaction(() async { ... })`, transaction atomicity during an `onUpgrade` exception is inferred from Drift/SQLite guarantees rather than directly tested.
   - **Recommended correction:** Add a negative migration test using a faulty pre-existing table/trigger to verify rollback leaves `user_version == 1` and `v1` data untouched; re-evaluate `drift_dev SchemaVerifier` when Flutter SDK allows upgrading `drift_dev`.

6. **[Medium] `DriftHabitRepository` lacks lifecycle/schedule validation and batch pause-history lookup; `ActivityConsistencyCalculator` collapses multi-slot days**
   - **File:** `lib/features/habits/data/repositories/drift_habit_repository.dart` (lines 35–76), `lib/features/habits/domain/repositories/habit_repository.dart` (lines 5–32); `lib/features/resolutions/domain/calculators/activity_consistency_calculator.dart` (lines 39–42); `lib/features/resolutions/domain/ports/daily_schedule_sync_port.dart` (line 45)
   - **Evidence:**
     - `DriftHabitRepository.saveHabit` validates only `habit.title` length (`1..120`), not `selectedDaysMask`, `intervalDays` for `customInterval`, `preferredTimeMinutes` (`0..1439`), or `targetQuantity > 0`. Neither `applyPause`, `applyResume`, nor `updateStatus` verifies `HabitLifecyclePolicy` or pause record matching.
     - `HabitRepository` only exposes `getPauseHistory(String habitId)` (single habit), risking N+1 queries during Phase 5.2 generation across all active habits.
     - `ActivityConsistencyCalculator.calculate` indexes `activityHistory` by `logsByDate[log.localDate] = log` (line 41), overwriting prior slots when `slotIndex > 0`, and `DailyScheduleSyncPort.getActivityHistory(String resolutionId)` is unbounded (no `BoundedDateRange` / `limit`).
   - **Why it matters:** Will cause bugs once Phase 5.2/5.4 wire real task generation, Habits CRUD, and `DriftDailyScheduleSyncAdapter`.
   - **Recommended correction:** Add a `HabitValidator` helper (parallel to `ResolutionUseCaseHelpers.validateSchedule`) + bulk `getPauseHistoryForHabits(Set<String>)` in Phase 5.2/5.4, key consistency lookups cleanly for multi-slot support if slots > 0 are scheduled, and bound `getActivityHistory`.

### D.2 Low / Informational Findings

7. **[Low] `Habit` imports `ResolutionSchedule` for weekday bitmask helper**
   - **File:** `lib/features/habits/domain/entities/habit.dart` (lines 2, 108)
   - **Evidence:** `habit.dart` imports `features/resolutions/domain/entities/resolution_schedule.dart` solely to call `ResolutionSchedule.maskForWeekday(date.weekday)`.
   - **Why it matters:** Creates an avoidable cross-feature dependency (`habits` -> `resolutions`) contrary to feature independence (`Standards §B`).
   - **Recommended correction:** Extract weekday bitmask helpers into `lib/core/utils/` (e.g., `weekday_mask.dart`) and reuse in both `ResolutionSchedule` and `Habit`.

8. **[Low] Entity constructors allow internally inconsistent optional timestamps and invalid `LocalDate` day/month pairs**
   - **File:** `lib/features/daily_accountability/domain/entities/daily_task.dart` (lines 9–27); `lib/core/utils/local_date.dart` (lines 3–5)
   - **Evidence:** `DailyTask` permits `status == DailyTaskStatus.completed` with `completedAtUtcMillis == null`, or `status == DailyTaskStatus.notStarted` with non-null `completedAtUtcMillis`. `const LocalDate(2026, 2, 31)` only asserts `day <= 31` in debug mode (whereas `LocalDate.parse` validates real calendar days).
   - **Why it matters:** Low direct impact if constructed through validated UseCases, but reduces fail-fast protection in tests and callers.

9. **[Informational] Multi-week/slot helper missing on `FlexibleWeeklyProgress`; `Habit` has no `endDate` or delete operation**
   - **File:** `lib/features/daily_accountability/domain/value_objects/daily_task_source_key.dart` (lines 53–71); `lib/features/habits/domain/entities/habit.dart`
   - **Evidence:** `FlexibleWeeklyProgress` assumes caller computes `weekStartMonday` (which currently lives privately inside `ActivityConsistencyCalculator` lines 169–173). `Habit` is intentionally open-ended (no `endDate`) and `HabitRepository` exposes archive (`updateStatus`), not `hardDelete`.
   - **Why it matters:** Ensure Phase 5.2 shares one public `weekStartMonday(LocalDate)` utility instead of duplicating `_weekStartMonday`.

10. **[Informational] Android runtime timezone resolution NOT VERIFIED**
    - **File:** `lib/core/utils/timezone_service.dart`, `pubspec.lock` (`flutter_timezone: 5.1.1`)
    - **Evidence:** Inspected `flutter_timezone-5.1.1/lib/flutter_timezone.dart` (`MethodChannel('flutter_timezone')` `getLocalTimezone()` returning `TimezoneInfo`). Only Windows unit tests ran; no Android device/emulator test was executed (no local Android SDK).

---

## E. Migration Evidence

### What Was Directly Verified
1. **Historical `v1` Accuracy:** Inspected all six `v1` table files (`resolutions_table.dart`, `resolution_schedules_table.dart`, `resolution_milestones_table.dart`, `resolution_pause_history_table.dart`, `resolution_audit_events_table.dart`, `target_progress_logs_table.dart`) and `_createV1Indexes()` (`app_database.dart:68-105`). Every column, FK (`ON DELETE CASCADE`), `DEFAULT`, `CHECK`, and index in `test/core/database/v1_schema_snapshot.dart` matches the real `v1` Drift definition.
2. **Generated `v2` Code:** Verified `lib/core/database/app_database.g.dart` (`$AppDatabase`, `allSchemaEntities`, `$DailyTasksTable`, `$ActivityLogsTable`, `$HabitsTable`, `$HabitPauseHistoryTable`) matches `schemaVersion => 2` (`app_database.dart:39`).
3. **Executed Migration Scenarios (`app_database_migration_test.dart`):**
   - **Scenario A (Empty `v1` -> `v2`):** Real SQLite file initialized at `user_version = 1` upgraded cleanly to `user_version = 2` with `foreign_keys = 1`, all 10 tables, and all 7 `v2` indexes (`lines 36–126`).
   - **Scenario B, C, D, E (Populated `v1` -> `v2`, Resolution & Progress preservation, constraints):** Pre-populated `v1` rows across all 6 `v1` tables survived intact after `onUpgrade`, and `v2` unique/FK constraints (`uq_daily_task_source_slot`, `uq_activity_log_current_task`, `uq_habit_open_pause`, `ON DELETE CASCADE`) were verified post-upgrade (`lines 128–361`).
   - **Scenario F (Close & Reopen):** Both migration tests close `AppDatabase` and reopen the same SQLite file via `NativeDatabase(dbFile)` confirming persistence across restarts.

### What Remains Unverified
- **Scenario G (Migration failure rollback):** Not tested (`app_database_migration_test.dart` has no failing `onUpgrade` test asserting SQLite transaction rollback leaves `user_version = 1`).
- **Drift `SchemaVerifier` (`drift_schemas/`):** Blocked by upstream `drift_dev 2.34.0` compile incompatibility with `drift 2.34.4` (`GeneratedDatabase.schema` under `drift3_preview`).
- **Production multi-version or partial `deleted_at` soft-delete migration data:** Not exercised because `v1 -> v2` is the first migration and `deleted_at` writes are unused in `v2` repositories.

---

## F. Test Results

| Command | Result | Exact Exit Code |
|---|---|---:|
| `dart format --output=none --set-exit-if-changed .` | `Formatted 118 files (0 changed) in 1.65 seconds.` | `0` |
| `flutter analyze` | `Analyzing Resolution Management... No issues found! (ran in 4.9s)` | `0` |
| `flutter test --timeout 30s` | `00:30 +73: All tests passed!` (`73` passed, `0` failed, `0` skipped) | `0` |

### Test Count Breakdown Verified
- **Confirmed Total:** `73` passing test cases across the repository (`50` pre-existing Phase 1–4 tests + `23` Phase 5.1 tests).
- **Phase 5.1 Test Quality Critique:**
  - **Strong:** `app_database_migration_test.dart` tests real SQLite file creation, upgrade, constraint errors, cascade deletes, and close/reopen. Repository tests verify transaction rollback upon SQLite `CHECK` / partial unique index violations (`drift_daily_accountability_repository_test.dart:249-280`, `drift_habit_repository_test.dart:118-137`) and `supersedesLogId` log chains.
  - **Coverage Limitations / Missing Edge Cases:**
    - `timezone_service_test.dart` (`3` tests) only triggers the `MissingPluginException -> 'UTC'` fallback because no MethodChannel mock simulates valid `'Asia/Kolkata'` or platform `PlatformException` responses from `flutter_timezone`.
    - `daily_task_lifecycle_policy_test.dart` (`8` tests) validates `2026-06-15` -> `2026-05-16` (May/June month boundary), but does **not** test leap-day boundaries (`2024-02-29` / `2024-03-01`), year rollovers (`Dec -> Jan`), or `completed -> inProgress` interaction with `requiresActivityLog`.
    - `habit_recurrence_evaluator_test.dart` (`5` tests) does **not** test invalid `intervalDays` (`<= 0` or `null`), leap days, Monday/Sunday boundary masks, or multiple sequential pause windows.
    - No migration failure rollback test (Scenario G) exists.

---

## G. File Size & Modularity Report

All handwritten Dart files added or substantially updated in Phase 5.1 (excluding `14,119`-line generated `app_database.g.dart`):

| File | Lines | Category |
|---|---:|---|
| `lib/features/resolutions/presentation/providers/resolution_providers.dart` *(modified)* | 262 | 200–300: Review responsibility (provider registry) |
| `lib/features/habits/domain/entities/habit.dart` | 194 | < 200: Healthy |
| `lib/core/database/app_database.dart` *(modified)* | 146 | < 200: Healthy |
| `lib/features/daily_accountability/domain/policies/daily_task_lifecycle_policy.dart` | 128 | < 200: Healthy |
| `lib/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart` | 123 | < 200: Healthy |
| `lib/features/daily_accountability/data/repositories/drift_daily_accountability_repository.dart` | 117 | < 200: Healthy |
| `lib/features/daily_accountability/domain/entities/daily_task.dart` | 100 | < 200: Healthy |
| `lib/features/daily_accountability/data/mappers/daily_accountability_mappers.dart` | 93 | < 200: Healthy |
| `lib/features/habits/data/mappers/habit_mappers.dart` | 92 | < 200: Healthy |
| `lib/features/habits/data/repositories/drift_habit_repository.dart` | 89 | < 200: Healthy |
| `lib/features/habits/data/datasources/habit_local_datasource.dart` | 81 | < 200: Healthy |
| `lib/features/daily_accountability/domain/value_objects/daily_task_source_key.dart` | 69 | < 200: Healthy |
| `lib/features/habits/domain/entities/habit_pause_record.dart` | 49 | < 200: Healthy |
| `lib/features/resolutions/domain/ports/daily_schedule_sync_port.dart` *(modified)* | 46 | < 200: Healthy |
| `lib/core/database/tables/habits_table.dart` | 44 | < 200: Healthy |
| `lib/features/daily_accountability/domain/entities/activity_log.dart` | 44 | < 200: Healthy |
| `lib/core/utils/timezone_service.dart` | 40 | < 200: Healthy |
| `lib/features/daily_accountability/domain/repositories/daily_accountability_repository.dart` | 39 | < 200: Healthy |
| `lib/features/daily_accountability/domain/policies/historical_correction_policy.dart` | 38 | < 200: Healthy |
| `lib/core/utils/clock.dart` *(modified)* | 37 | < 200: Healthy |
| `lib/core/database/tables/daily_tasks_table.dart` | 37 | < 200: Healthy |
| `lib/core/database/tables/activity_logs_table.dart` | 37 | < 200: Healthy |
| `lib/features/habits/domain/repositories/habit_repository.dart` | 32 | < 200: Healthy |
| `lib/features/habits/domain/policies/habit_lifecycle_policy.dart` | 30 | < 200: Healthy |
| `lib/app/app.dart` *(modified)* | 26 | < 200: Healthy |
| `lib/features/daily_accountability/domain/enums/daily_task_status.dart` | 26 | < 200: Healthy |
| `lib/features/habits/domain/services/habit_recurrence_evaluator.dart` | 21 | < 200: Healthy |
| `lib/core/database/tables/habit_pause_history_table.dart` | 19 | < 200: Healthy |
| `lib/features/daily_accountability/presentation/providers/daily_accountability_providers.dart` | 19 | < 200: Healthy |
| `lib/features/habits/presentation/providers/habit_providers.dart` | 19 | < 200: Healthy |
| `lib/features/daily_accountability/domain/enums/activity_log_event_type.dart` | 16 | < 200: Healthy |
| `lib/features/daily_accountability/domain/enums/activity_source_type.dart` | 13 | < 200: Healthy |

*(Note: Two pre-existing Phase 4 presentation files not touched in Phase 5.1 exceed `400` lines: `resolution_detail_screen.dart` at `497` lines and `wizard_steps_plan.dart` at `472` lines. Zero Phase 5.1 files exceed `300` or `400` lines.)*

---

## H. Phase 5.2 Blockers

### 1. Must Fix Before / At Entry to Phase 5.2
- **Key-safe idempotent upsert & future task cancellation on `DailyAccountabilityRepository`:** Add `upsertMissingBySourceKey` (or `ON CONFLICT DO NOTHING` / query-or-insert), `cancelUnfinishedFutureTasks`, and overdue rollover queries so Phase 5.2 can implement `DailyScheduleSyncPort` cleanly without `uq_daily_task_source_slot` collisions.
- **Clarify `DailyTaskLifecyclePolicy.requiresActivityLog` vs `completed -> inProgress`:** Prevent orphaned current completion logs before Phase 5.2/5.3 builds task state transitions.

### 2. Should Fix Soon
- **Bulk habit pause-history lookup + `Habit` recurrence validation (`customInterval` / `selectedDaysMask`)** in `HabitRepository` / UseCases before Habits task generation runs.
- **Migration Scenario G rollback test** and **Mocked `MethodChannel('flutter_timezone')` + year/leap-day boundary tests**.
- **Shared Monday week-start & weekday-mask helpers** in `lib/core/utils/` (removing `habits -> resolutions` import and avoiding duplicated week-bucketing logic for `FlexibleWeeklyProgress`).
- **Startup timezone lifecycle refresh (`AppLifecycleState.resumed`)** and **Android emulator/device runtime check** once Android SDK is available.

### 3. Can Be Deferred Safely
- SQLite `CHECK` constraints on `daily_tasks.status`, `activity_logs.event_type`, `habit_pause_history` dates, and `activity_logs.supersedes_log_id` FK (unless a `v3` table recreation is scheduled; enforce in domain UseCases/mappers meanwhile).
- Multi-slot aggregation changes in `ActivityConsistencyCalculator` and bounding `DailyScheduleSyncPort.getActivityHistory` (no multi-slot schedule exists yet in Phase 5.1).

---

## I. Final Verdict

**2. READY WITH CONDITIONS — Only specified low/medium-risk work remains.**

**Evidence:**
- `AppDatabase` (`schemaVersion => 2`), all 4 `v2` tables, 7 `v2` indexes, and transactional `v1 -> v2` migration are cleanly built, formatted (`0` changes), statically clean (`No issues found!`), and verified by `73/73` passing tests including real SQLite `v1 -> v2` upgrades and constraint/transaction rollback tests.
- Every identified issue is localized to pre-5.2 contract additions (`upsertMissingBySourceKey` / cancellation / rollover), one small policy guard (`completed -> inProgress` log requirement), domain/test hardening, and unverified native Android runtime execution — none require redesigning Phase 5.1 tables, entities, or feature boundaries.

---

## J. Recommended Next Action

Before wiring the Phase 5.2 Daily Task Generation Engine, complete a small pre-5.2 hardening step:
1. Add idempotent source-key generation (`insertMissingTasks` / `upsertMissingBySourceKey`), `cancelUnfinishedFutureTasks`, and past-unfinished rollover query/update methods to `DailyAccountabilityRepository` & `DailyAccountabilityLocalDataSource`.
2. Fix `DailyTaskLifecyclePolicy` so `completed` / `partiallyCompleted` -> `inProgress` requires reversal logging consistency (`requiresActivityLog`).
3. Add Scenario G migration rollback tests plus leap-day/year-boundary and mocked `flutter_timezone` channel tests.
