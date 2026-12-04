# Phase 5.4 — Batch 2 Implementation Report: Habit Lifecycle Use Cases

**Status:** Complete (Batch 2 only — ready for Batch 3)  
**Date:** 2026-12-04  
**Baseline Schema Version:** `4` (frozen Phase 5 baseline; unchanged)

---

## 1. Use Cases & Helper Implemented

Implemented under `lib/features/habits/domain/usecases/` per `docs/20-phase5-4-habit-lifecycle-architecture-blueprint.md` (Rev 4) and confirmed architecture decisions:

1. **`HabitLifecycleTxHelper`** (`habit_lifecycle_tx_helper.dart`)
   - Enforces outer-to-inner execution order: `_scheduleSyncPort.runSerializedMutation` → `_habitRepository.runInTransaction` → `_clock.todayLocal()` / `_clock.nowUtc()` → repository + sync calls inside the active transaction zone.
   - `requireHabit(habitId)` throws `ResolutionNotFoundException` if missing or soft-deleted.
   - `closePauseClamped(...)` clamps `resumedAtUtcMillis` (`>= pausedAtUtcMillis`) and `resumedLocalDate` (`>= pausedLocalDate`) to handle backward timezone/clock shifts monotonically.
   - `normalizeReason(...)` trims pause reasons and converts blank strings to `null`.
2. **`PauseHabit` & `PauseHabitCommand`** (`pause_habit.dart`)
   - Transitions `active -> paused` via `HabitLifecyclePolicy`, validates no existing open pause, records `HabitPauseRecord(pausedLocalDate: today)` using `_clock.todayLocal()`, calls `_habitRepository.applyPause(...)`, and calls `_scheduleSyncPort.cancelFutureTasks(fromDate: today, nowUtcMillis: nowUtcMillis)`.
   - Supports `idempotent: true` when already `paused`, cancelling any stray future unfinished tasks without creating a duplicate open pause row (`wasIdempotentNoOp: true`).
3. **`ResumeHabit` & `ResumeHabitCommand`** (`resume_habit.dart`)
   - Transitions `paused -> active`, refreshes `habit.timezone = _clock.currentTimezoneName()`, and reconciles forward tasks via `_scheduleSyncPort.syncHabitFromDate(...)`.
   - Closes open pause via `HabitLifecycleTxHelper.closePauseClamped` + `_habitRepository.applyResume(...)` when `openPause != null`, OR transitions cleanly via `_habitRepository.updateStatus(..., closedPause: null)` when `openPause == null` (`UnarchiveHabit -> ResumeHabit`, `[F-3]`).
   - Supports `idempotent: true` when already `active`.
4. **`ArchiveHabit` & `ArchiveHabitCommand`** (`archive_habit.dart`)
   - Transitions `active|paused -> archived`, persists `preArchiveStatus`, `archivedAtUtcMillis`, and `archivedLocalDate = _clock.todayLocal()`, closes any open pause monotonically, calls `_habitRepository.updateStatus(...)`, and calls `_scheduleSyncPort.cancelFutureTasks(...)` inside the same transaction.
   - Supports `idempotent: true` when already `archived` without overwriting original `archivedAtUtcMillis`, `archivedLocalDate`, or `preArchiveStatus`.
5. **`UnarchiveHabit` & `UnarchiveHabitCommand`** (`unarchive_habit.dart`)
   - Strictly gated on `habit.status == HabitStatus.archived` via `HabitLifecyclePolicy.assertTransitionAllowed(..., to: HabitStatus.paused)`.
   - Clears `preArchiveStatus`, `archivedAtUtcMillis`, and `archivedLocalDate` to `null` (satisfying `HabitValidator`), creates **zero** synthetic `HabitPauseRecord`s (`[F-3]`), preserves all historical `DailyTask`s, `ActivityLog`s, and `HabitPauseRecord`s, and calls `cancelFutureTasks(fromDate: today)` (`generatedTaskCount: 0`).

---

## 2. Files Created / Modified

Zero existing files were modified in Batch 2; all deliverables are cohesive new files strictly under `400` lines:

| Action | File | Lines | Purpose |
| :--- | :--- | :---: | :--- |
| Created | `lib/features/habits/domain/usecases/habit_lifecycle_tx_helper.dart` | 82 | Shared serialized/transaction wrapper & `closePauseClamped` |
| Created | `lib/features/habits/domain/usecases/pause_habit.dart` | 107 | `PauseHabit` & `PauseHabitCommand` |
| Created | `lib/features/habits/domain/usecases/resume_habit.dart` | 107 | `ResumeHabit` & `ResumeHabitCommand` |
| Created | `lib/features/habits/domain/usecases/archive_habit.dart` | 107 | `ArchiveHabit` & `ArchiveHabitCommand` |
| Created | `lib/features/habits/domain/usecases/unarchive_habit.dart` | 69 | `UnarchiveHabit` & `UnarchiveHabitCommand` |
| Created | `test/features/habits/domain/usecases/habit_usecase_test_harness.dart` | 241 | Real SQLite (`NativeDatabase.memory()`) + `DriftHabitRepository` + `DriftDailyAccountabilityRepository` `HabitScheduleSyncPort` harness with controlled failure injection |
| Created | `test/features/habits/domain/usecases/habit_pause_resume_test.dart` | 242 | Focused `PauseHabit` & `ResumeHabit` tests |
| Created | `test/features/habits/domain/usecases/habit_archive_unarchive_test.dart` | 174 | Focused `ArchiveHabit` & `UnarchiveHabit` tests |

---

## 3. Transaction & Synchronization Design

- **Transaction Boundary:** Every workflow opens `HabitRepository.runInTransaction` inside `HabitScheduleSyncPort.runSerializedMutation`. Inside tests, `DbBackedHabitSyncPort` delegates directly to real `DriftDailyAccountabilityRepository.cancelUnfinishedFutureTasks` and `DriftDailyAccountabilityRepository.reconcileAndPersistTasks` over the same `NativeDatabase.memory()` `AppDatabase` instance. Injecting `StateError` after task cancellation or reconciliation rolls back both `habits` / `habit_pause_history` and `daily_tasks` atomically.
- **No Premature Batch 3 Wiring:** `TaskGenerationCoordinator` was not modified and `DriftHabitScheduleSyncAdapter` was not created in Batch 2. Production `AppSyncController` / coordinator lock runtime enforcement remains wired in Batch 3.
- **Historical Integrity:** Completed (`completed`) and historical (`missed`) tasks remain untouched on Pause/Archive/Unarchive; paused intervals are never backfilled on Resume, and `intervalAnchorDate` stays unchanged for custom-interval continuity.

---

## 4. Tests Added & Exact Verification Results

Added **7** focused use-case tests (`4` in `habit_pause_resume_test.dart`, `3` in `habit_archive_unarchive_test.dart`) without duplicating Batch 1.1 tests:
- `PauseHabit`: pause creation, reason trimming/blank-to-null, unfinished future cancellation, completed/missed preservation, invalid transition rejection, `idempotent` no-op, real DB rollback on failed cancel.
- `ResumeHabit`: open-pause closure, timezone refresh, custom-interval anchor continuity with zero pause-window backfill, backward timezone/clock clamping, same-day pause+resume, `idempotent` sync, real DB rollback on failed sync.
- `ArchiveHabit`: `active -> archived` (`preArchiveStatus`, `archivedAtUtcMillis`, `archivedLocalDate`), `paused -> archived` clamped pause closure, completed task preservation, `idempotent` archive date preservation, real DB rollback on failed cancel.
- `UnarchiveHabit`: `archived -> paused` clearing archive markers without synthetic pause rows (`[F-3]`), strict `archived` precondition rejecting normal `paused` habits, multi-cycle `archive -> unarchive -> archive -> unarchive -> resume`, real DB rollback on failed cancel.

All verification commands passed cleanly after the final edit:

| Check | Command | Outcome |
| :--- | :--- | :--- |
| Formatting check | `dart format --output=none --set-exit-if-changed .` | Passed — `Formatted 170 files (0 changed)` (Exit `0`) |
| Static analysis | `flutter analyze --no-pub` | Passed — `No issues found!` (Exit `0`) |
| Focused Habit tests | `flutter test --timeout 30s --no-pub test/features/habits/` | Passed — **`27/27`** (`0` failed, `0` skipped) |
| Full test suite | `flutter test --timeout 30s --no-pub` | Passed — **`131/131`** (`0` failed, `0` skipped) |

---

## 5. Schema, Scope & Deferred Work (`Batches 3–5`)

- **Database Schema:** Confirmed **`AppDatabase.schemaVersion => 4`** (`lib/core/database/app_database.dart:39`). Zero schema, table, column, or migration changes.
- **Scope Confirmation:** Verified no changes to Resolution use cases, `TaskGenerationCoordinator`, `RolloverMissedTasks`, Riverpod providers, UI screens, notification engine, Supabase sync, or AI. Verified absent:
  - `lib/features/daily_accountability/data/adapters/drift_habit_schedule_sync_adapter.dart` (`False`)
  - `lib/features/daily_accountability/domain/ports/rollover_source_eligibility_port.dart` (`False`)
  - `lib/app/sync/habit_lifecycle_providers.dart` (`False`)
- **Known Limitations:**
  - Android physical/emulator runtime: `NOT VERIFIED`.
  - Drift `SchemaVerifier` (`v3_schema_snapshot.dart` / `v4_migration_test.dart`): `NOT VERIFIED` (scheduled in Batch 5).
  - Production `HabitScheduleSyncPort` coordinator serialization (`[B1-2]`): wired via test port in Batch 2; production coordinator wiring & runtime non-reentrancy assertion occur in Batch 3.
- **Deferred Work:**
  - **Batch 3:** `CoordinatorSourceLoader` (`F-7`), `TaskGenerationCoordinator` un-serialized helpers + `_serialized` guard (`F-1`, `[B1-2]`), `DriftHabitScheduleSyncAdapter`, `RolloverSourceEligibilityPort` / adapter (`P2-2`, `F-2`, `F-4`), `softCancelTasksInTx`.
  - **Batch 4:** `habit_lifecycle_providers.dart` and `accountability_execution_providers.dart` wiring.
  - **Batch 5:** `v3_schema_snapshot.dart`, `v4_migration_test.dart`, coordinator concurrency/deadlock tests, and `RolloverMissedTasks` exclusion tests.
