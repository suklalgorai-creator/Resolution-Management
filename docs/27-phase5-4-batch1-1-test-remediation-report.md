# Phase 5.4 — Batch 1.1 Test Remediation Report (`[B1-1]`)

**Status:** Complete (Batch 1.1 tests only — stopped before Batch 2)  
**Date:** 2026-12-04  
**Baseline Schema Version:** `4` (frozen Phase 5 baseline; unchanged)  
**Resolved Audit Finding:** `[B1-1]` (`docs/26-phase5-4-batch1-independent-quality-audit.md`)

---

## 1. Scope & Restrictions Confirmation

- **Production Code Modified:** **None** (`0` edits in `lib/`, `pubspec.yaml`, or schema `v4` tables/migrations).
- **Coordinator, Rollover & Providers:** Untouched.
- **No Batch 2+ Work Performed:** Verified absent (`Test-Path` = `False`):
  - `lib/features/habits/domain/usecases`
  - `lib/features/daily_accountability/data/adapters/drift_habit_schedule_sync_adapter.dart`
  - `lib/app/sync/habit_lifecycle_providers.dart`
- **File-Size Discipline (`< 400` lines):** Because adding all 6 scenarios to existing `test/features/habits/data/habit_lifecycle_infrastructure_test.dart` (`300` lines) would have exceeded `400` lines, the remediation tests were organized into two focused, cohesive test files under `test/features/habits/data/`, keeping every test file strictly under `400` lines.

---

## 2. Files Changed

| Action | File | Lines | Scenarios Covered |
| :--- | :--- | :---: | :--- |
| Created | `test/features/habits/data/habit_lifecycle_transaction_guard_test.dart` | 355 | Nested `reconcileAndPersistTasks` `SAVEPOINT` rollback (`#1`), soft-delete open-pause preservation (`#2`), missing Habit ID rejection (`#3`) |
| Created | `test/features/habits/data/habit_rollover_snapshot_edge_cases_test.dart` | 155 | All-absent IDs (`#5`), open-pause snapshot intervals (`#4`), soft-deleted pause history (`#4`), exact `archivedAtUtcMillis` preservation (`#6`) |

Existing `test/features/habits/data/habit_lifecycle_infrastructure_test.dart` (`300` lines) remained unmodified.

---

## 3. `[B1-1]` Scenarios Added (`5` New Test Cases)

1. **Nested `reconcileAndPersistTasks` `SAVEPOINT` rollback inside `HabitRepository.runInTransaction`:**
   - Verified inner failure (`SqliteException` on duplicate primary key inside `reconcileAndPersistTasks`'s nested `_db.transaction` after obsolete task cancellation) rolls back both `daily_tasks` cancellation and outer `applyResume` / `habit_pause_history` closure.
   - Verified post-reconcile outer `StateError` rolls back both `reconcileAndPersistTasks` (`SAVEPOINT` cancellation + insertion) and outer `applyResume` writes.
   - Verified clean retry commits all writes atomically.
2. **Soft-delete mutation guard rollback with pre-existing open `habit_pause_history` row:**
   - Paused a Habit (`hp-existing-open`), soft-deleted the Habit (`deletedAt = 5000`), and attempted `applyResume` and `updateStatus(..., closedPause: ...)`.
   - Verified both throw `ResolutionNotFoundException`, `getHabitById` remains `null`, `getOpenPause` still returns `hp-existing-open`, and `getPauseHistory` retains the unclosed pause (`resumedAtUtcMillis == null`).
3. **Missing Habit ID rejection (`applyPause`, `applyResume`, `updateStatus`):**
   - Verified never-inserted ID `'hab-never-inserted'` throws `ResolutionNotFoundException` across all three methods with `getHabitById == null` and `getPauseHistory == empty`.
4. **`getRolloverSnapshotsByIds` open-pause & soft-deleted pause preservation:**
   - Verified active open pause (`hp-open-1`, `resumedAtUtcMillis == null`, `isCurrentlyPaused == true`) and soft-deleted paused Habit (`isDeleted == true`, retaining `hp-del-open`) are faithfully returned in `HabitRolloverSnapshot.pauseHistory`.
5. **`getRolloverSnapshotsByIds` when all requested IDs are absent:**
   - Verified `{ 'absent-1', 'absent-2' }` returns an empty map even when unrelated Habits exist in `habits` (`rows.isEmpty` branch).
6. **`archivedAtUtcMillis` snapshot preservation:**
   - Verified exact epoch millis (`1781520000123` for legacy `v3` archived with `archivedLocalDate == null`; `1781606400456` for `v4` archived with `archivedLocalDate == LocalDate(2026, 6, 16)`) alongside `status`, `isDeleted`, and empty `pauseHistory`.

---

## 4. Verification Results

All checks ran on the final unedited test files:

| Check | Command | Outcome |
| :--- | :--- | :--- |
| Formatting check | `dart format --output=none --set-exit-if-changed .` | Passed — `Formatted 162 files (0 changed)` (Exit `0`) |
| Static analysis | `flutter analyze --no-pub` | Passed — `No issues found!` (Exit `0`) |
| Focused Habit tests | `flutter test --timeout 30s --no-pub test/features/habits/` | Passed — **`20/20`** (`0` failed, `0` skipped; up from `15/15`) |
| Full test suite | `flutter test --timeout 30s --no-pub` | Passed — **`124/124`** (`0` failed, `0` skipped; up from `119/119`) |

*(Note: An intermediate back-to-back invocation saw a transient Windows `sqlite3_initialize` native-asset lookup failure when launching a second `flutter test` run immediately after the first; re-running `flutter test --timeout 30s --no-pub` cleanly completed `124/124` in `01:03` with exit code `0`.)*

---

## 5. Remaining Audit Conditions (`docs/26`)

- **`[B1-1]` (P2 — Missing Batch 1 Edge-Case Tests):** **CLOSED** by Batch 1.1 (`+5` tests across `habit_lifecycle_transaction_guard_test.dart` and `habit_rollover_snapshot_edge_cases_test.dart`).
- **`[B1-2]` (P2 — Single-Entry `_serialized` Runtime Lock Enforcement):** **REMAINS OPEN (Deferred to Batch 3 / Batch 5 by design)** — must be verified when `DriftHabitScheduleSyncAdapter` and un-serialized `TaskGenerationCoordinator` helpers are implemented in Batch 3.
- **`[B1-3]`, `[B1-4]` (P3 — Low / Optional):** No action required for Batch 2; tracked as low-risk hardening notes.
- **Host / Deferred Limitations:** Android physical/emulator runtime and Drift `SchemaVerifier` (`v3_schema_snapshot.dart` / `v4_migration_test.dart`, Batch 5) remain `NOT VERIFIED`.
