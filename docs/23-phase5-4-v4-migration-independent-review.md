# Phase 5.4.4 — Independent Schema v4 Migration Design Audit
## Review of `docs/20-phase5-4-habit-lifecycle-architecture-blueprint.md` (Rev 4)

**Audit Role:** Independent Senior Flutter/Dart & SQLite Migration Reviewer  
**Mode:** Strictly read-only inspection (zero edits to production code, tests, schemas, dependencies, or existing docs)  
**Target Reviewed:** `docs/20-phase5-4-habit-lifecycle-architecture-blueprint.md` (Rev 4) against `lib/core/database/`, `lib/features/habits/`, and `test/core/database/`  
**Final Verdict:** **`APPROVED WITH CONDITIONS`**

---

## 1. Executive Summary

Independent review confirms that the Rev 4 schema `v4` design (`habits.archived_local_date TEXT NULL`) is the **minimum necessary, schema-safe change** needed to preserve exact `< archivedLocalDate` vs. `>= archivedLocalDate` historical rollover separation across all timezones and DST boundaries without adding a tzdb package or rewriting `habit_pause_history` (`ON DELETE CASCADE` preserved intact).

However, inspecting the actual SQLite constraint behavior and existing migration suite revealed **two concrete conditions** that must be applied during implementation:
1. **`[M-1]` Upgrade the `archived_local_date` SQLite `CHECK` Constraint (Audit Req. 1):** Rev 4 specifies `LIKE '____-__-__'`, which SQLite accepts for non-digits (`'abcd-ef-gh'`), overflow days (`'2026-02-30'`, `'2026-04-31'`), invalid months (`'2026-13-01'`), and non-leap `'2026-02-29'`. Replace it with `GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' AND strftime('%Y-%m-%d', archived_local_date) IS archived_local_date`.
2. **`[M-2]` Fix Existing Test Assertion Count & Plan Concrete Rollback Trigger (Audit Reqs. 2 & 3):** `app_database_migration_test.dart` has **`5`** `user_version == 3` assertions (`lines 59, 119, 446, 518, 654`), not `2` as stated in Rev 4 §13; and unlike `v2 -> v3`, a pure `ADD COLUMN NULL` won't fail naturally from valid `v3` data rows without an explicit test hook/duplicate-column trigger to prove atomic rollback to `user_version == 3`.

---

## 2. Audit Area 1: Strict Date Validation (`archived_local_date`)

### Verified Behavior of Proposed `LIKE '____-__-__'`
In SQLite, `_` matches **any single UTF-8 character** and performs **no numeric or calendar checking**. Testing directly against SQLite (`3.50.4`) confirms:
- **Valid `YYYY-MM-DD`:** `'2026-02-28'`, `'2024-02-29'` -> **Accepted**.
- **Length / separator failures:** `'2026-6-1'`, `'invalid'`, `'2026/06/01'` -> **Rejected**.
- **False positives accepted by `LIKE '____-__-__'`:**
  - Non-numeric / hyphens / spaces: `'abcd-ef-gh'`, `'    -  -  '`, `'2026--2--1'` -> **Accepted**!
  - Invalid month / day: `'2026-13-01'`, `'2026-00-15'`, `'2026-04-31'` -> **Accepted**!
  - Invalid February / non-leap year dates: `'2026-02-30'`, `'2026-02-29'`, `'2100-02-29'` -> **Accepted**!

*(Also verified: SQLite's `date('2026-02-30')` silently normalizes to `'2026-03-02'` and `date('2026-02-29')` to `'2026-03-01'`, so `date(col) IS NOT NULL` alone does NOT catch overflow days.)*

### Recommended Strongest Practical Defense-in-Depth (`[M-1]`)
Verified directly on SQLite (`CREATE TABLE` and `ALTER TABLE ... ADD COLUMN ... CHECK`):
- **Database Constraint (`habits_table.dart` & `_migrateV3ToV4()`):**
  ```sql
  CHECK (
    archived_local_date IS NULL
    OR (
      archived_local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
      AND strftime('%Y-%m-%d', archived_local_date) IS archived_local_date
    )
  )
  ```
  Verified behavior on SQLite:
  - `'2026-02-28'`, `'2024-02-29'` (leap year), `NULL` -> **Accepted**
  - `'abcd-ef-gh'`, `'2026--2--1'`, `'2026-06-01 '` -> **Rejected** (`GLOB` fails)
  - `'2026-13-01'` -> **Rejected** (`strftime` returns `NULL`)
  - `'2026-02-29'`, `'2100-02-29'`, `'2026-02-30'`, `'2026-04-31'` -> **Rejected** (`strftime` normalizes `'2026-03-01'` / `'2026-03-02'` / `'2026-05-01'`, failing `IS archived_local_date`!)
- **Domain Validation:** `LocalDate.parse` (`lib/core/utils/local_date.dart:10-27`) already rejects non-numeric input and calendar overflows via `DateTime.utc(year, month, day)` round-trip verification; `HabitValidator.validateHabit` continues enforcing semantic invariants (`status != archived => archivedLocalDate == null`).
- **Existing Columns:** Keep existing `v3` date columns (`start_date`, `paused_local_date`, etc.) untouched in `v4` to respect minimum-necessary migration scope.

---

## 3. Audit Area 2: Genuine `v3` Migration Fixture & Test Updates

Verified `lib/core/database/app_database.dart`, `test/core/database/v1_schema_snapshot.dart`, `test/core/database/v2_schema_snapshot.dart`, and `test/core/database/app_database_migration_test.dart`:

1. **Requirements for `test/core/database/v3_schema_snapshot.dart`:**
   - Must combine `v1SchemaSqlStatements` + exact `v3` recreations from `app_database.dart:80-263` (`daily_tasks`, `activity_logs` with `ON DELETE CASCADE` to `daily_tasks` & self-FK `supersedes_log_id`, `habits` **without** `archived_local_date`, `habit_pause_history` with `ON DELETE CASCADE` to `habits` and resume date `CHECK`s) + all 7 `v2` indexes (`app_database.dart:319-350`), ending with `PRAGMA user_version = 3;`.
   - Must match [daily_tasks_table.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/core/database/tables/daily_tasks_table.dart), [activity_logs_table.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/core/database/tables/activity_logs_table.dart), [habits_table.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/core/database/tables/habits_table.dart) (pre-v4), and [habit_pause_history_table.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/core/database/tables/habit_pause_history_table.dart) verbatim.
2. **Existing Assertions Requiring Update (`[M-2]`):**
   - `docs/20` §13 erroneously states *"update 2 existing assertions"*. Direct inspection of `test/core/database/app_database_migration_test.dart` confirms **all 5 assertions** check `user_version == 3`:
     - Line `59` (empty `v1` upgrade)
     - Line `119` (empty `v1` reopened)
     - Line `446` (populated `v2` upgrade)
     - Line `518` (populated `v2` reopened)
     - Line `654` (`Scenario G` post-repair recovery)
   - Once `AppDatabase.schemaVersion => 4`, all 5 must expect `4` (verified `app_database_test.dart` and no other `lib/`/`test/` files hardcode `user_version == 3`).

---

## 4. Audit Area 3: Migration Correctness (`v3 -> v4`, `v2 -> v4`, `v1 -> v4`)

Traced directly through `AppDatabase.migration` (`lib/core/database/app_database.dart:42-276`):
- **`v3 -> v4`:** `_migrateV3ToV4()` executes `ALTER TABLE "habits" ADD COLUMN "archived_local_date" TEXT NULL CHECK (...);` inside `onUpgrade`'s `await transaction(...)`.
  - Existing archived `v3` rows (`archived_at != NULL`) receive `archived_local_date = NULL` cleanly; active and paused rows remain untouched with `archived_local_date = NULL`.
  - Existing indexes (`idx_habits_status`, `uq_habit_open_pause`) and foreign-key cascades (`habit_pause_history.habit_id REFERENCES habits(id) ON DELETE CASCADE`) are completely undisturbed because `habits` is not dropped or rebuilt.
- **`v2 -> v4`:** `_migrateV2ToV3()` creates exact `v3` tables & constraints -> `_migrateV3ToV4()` appends `archived_local_date`. Clean.
- **`v1 -> v4`:** `_migrateV1ToV2(m)` creates `v4` `habits` (via current Drift definition) -> `_migrateV2ToV3()` rebuilds `habits_v3` copying explicit columns (`id..deleted_at`, no `archived_local_date`) -> `_migrateV3ToV4()` appends `archived_local_date` cleanly. Verified zero column conflict across all upgrade paths.
- **Atomic Rollback Verification (`[M-2]`):** `onUpgrade` wraps all step upgrades inside `transaction(() async { ... })`. Because plain `ADD COLUMN ... NULL` won't naturally collide with `v3` row data (unlike `v2 -> v3`'s `Scenario G`), `v4_migration_test.dart` should verify rollback cleanly using an explicit deterministic failure trigger (e.g., an optional `@visibleForTesting` `AppDatabase.forTesting(..., onAfterV3ToV4ForTest: ...)` hook or pre-existing conflicting column setup in test DB) asserting `user_version == 3`, zero column partiality, and clean retry recovery to `v4`.

---

## 5. Audit Area 4: Domain & Persistence Consistency

Verified directly against [habit.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/features/habits/domain/entities/habit.dart), [habit_mappers.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/features/habits/data/mappers/habit_mappers.dart), and [habit_validator.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/features/habits/domain/validators/habit_validator.dart):
- `Habit.archivedLocalDate` defaulting to `null` preserves backward constructor compatibility across existing tests (such as `drift_habit_repository_test.dart`).
- Adding `Object? archivedLocalDate = _habitSentinel` in `Habit.copyWith` matches existing sentinel semantics and lets `UnarchiveHabit` clear `archivedLocalDate: null` cleanly.
- `HabitRowMapper` (`archivedLocalDate == null ? null : LocalDate.parse(archivedLocalDate!)`) & `HabitDomainMapper` (`Value(archivedLocalDate?.toIsoString())`) serialize/deserialize losslessly.
- `HabitValidator.validateHabit` rejects `status != HabitStatus.archived && archivedLocalDate != null` while accepting `status == archived && archivedLocalDate == null` (legacy `v3` rows) — fully compatible with both upgraded `v3` archived rows and new `v4` archived rows.
- `ArchiveHabit` writes `archivedLocalDate = today` + `archivedAtUtcMillis` atomically alongside `cancelFutureTasks(fromDate: today)`; repeated `ArchiveHabit(idempotent: true)` preserves original `archivedLocalDate` & `archivedAtUtcMillis`; `UnarchiveHabit` clears `preArchiveStatus`, `archivedAtUtcMillis`, and `archivedLocalDate` atomically.

---

## 6. Audit Area 5: Scope & Acceptance Criteria Assessment

- Schema change is strictly limited to `habits.archived_local_date TEXT NULL` and its `CHECK` constraint — zero unrelated columns, tables, indexes, or dependencies introduced.
- `RolloverSourceEligibilityPort` rules (`< archivedLocalDate => missed`, `>= archivedLocalDate => softCancel`, `archivedLocalDate == null => softCancel`) are minimal, complete, and compatible with all existing `RolloverMissedTasks` / `DailyTask` invariants.

---

## 7. Final Verdict & Conditions

**Verdict:** **`APPROVED WITH CONDITIONS`**

Phase 5.4 implementation + schema `v4` migration are approved to proceed subject to satisfying these two remaining conditions during implementation (plus preserving existing `F-1`..`F-8` design constraints from `docs/20` Rev 4):

1. **`[M-1]` Strengthen `archived_local_date` SQLite `CHECK` Constraint:** Replace `LIKE '____-__-__'` in `habits_table.dart` and `_migrateV3ToV4()` with:
   `CHECK (archived_local_date IS NULL OR (archived_local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' AND strftime('%Y-%m-%d', archived_local_date) IS archived_local_date))`
   and test rejection of `'abcd-ef-gh'`, `'2026-13-01'`, `'2026-04-31'`, `'2026-02-30'`, and `'2026-02-29'` alongside acceptance of leap `'2024-02-29'`.
2. **`[M-2]` Update All 5 Existing Migration Assertions & Implement Deterministic `v3 -> v4` Rollback Test:** Update all **5** `user_version == 3` assertions in `test/core/database/app_database_migration_test.dart` (`lines 59, 119, 446, 518, 654`) to `4`, build genuine `test/core/database/v3_schema_snapshot.dart`, and implement `test/core/database/v4_migration_test.dart` covering `v3 -> v4`, `v2 -> v4`, `v1 -> v4`, legacy `NULL` row preservation, and deterministic `v3 -> v4` rollback verification.

Stopping here and awaiting explicit user approval to begin Phase 5.4 implementation.
