# Phase 5.4 — Final Architecture Sign-off Audit (Rev 2)
## Independent Pre-Implementation Verification Report

**Audit Role:** Independent Senior Flutter/Dart Architect  
**Mode:** Strictly read-only verification (zero edits to production code, tests, dependencies, schemas, or existing docs)  
**Verified Documents:** `docs/20-phase5-4-habit-lifecycle-architecture-blueprint.md` (Rev 2), `docs/21-phase5-4-architecture-independent-review.md`  
**Audit Method:** Mathematical boundary verification + source-level trace against actual repository implementations  
**Final Sign-off Verdict:** **`APPROVED WITH CONDITIONS`**

---

## 1. Executive Summary

Verification of **Rev 2** (`docs/20-phase5-4-habit-lifecycle-architecture-blueprint.md`) confirms that **`F-1`** (single-entry coordinator serialization & Drift transaction-zone atomicity), **`F-3`** (`UnarchiveHabit` + `ResumeHabit` contract), **`F-4`** (`RolloverMissedTasks` batch termination & mutation-boundary check requirement), **`F-5`** (`HabitScheduleSyncPort` contracts), **`F-6`** (`containsDate` parity preservation), **`F-7`** (`CoordinatorSourceLoader` scope), and **`F-8`** (optional `deletedAt.isNull()` datasource guard) are cleanly addressed and align with the actual codebase (`schemaVersion => 3`, `115/115` passing baseline).

However, rigorous mathematical testing of **`F-2`** demonstrates that Rev 2's proposed universal `utcArchiveDate.addDays(1)` boundary for `HabitStatus.archived` **cannot establish correctness across `UTC-1` through `UTC-12`**. Using concrete UTC/local-date examples below, `task.localDate >= utcArchiveDate.addDays(1)` leaves a **1- to 2-day blind spot (`archivedLocalDate` and `archivedLocalDate + 1`)** in negative UTC offsets where invalid uncancelled tasks on an archived habit would still be marked `missed`. Because mandatory P1 finding **`F-2`** remains **`UNRESOLVED`** for the archived-habit Layer 2 bound, the sign-off verdict cannot be unconditional **`APPROVED`**; it is **`APPROVED WITH CONDITIONS`** requiring adoption of the safer `F-2` boundary rule before or during implementation.

---

## 2. Finding-by-Finding Audit Verification (`F-1` through `F-8`)

### `F-1`: Coordinator `_serialized` Lock Ordering & Drift Transaction Atomicity
- **Evidence from Actual Source:**
  - `lib/features/daily_accountability/domain/services/task_generation_coordinator.dart:64-76, 86-90, 268-272`: `_serialQueue` uses `Completer<T>` chaining `_serialQueue = _serialQueue.then(...)`, which is strictly non-reentrant. `synchronizeWindow` and `syncHabit` both enter `_serialized`.
  - `C:\...\drift-2.34.4\lib\src\runtime\api\connection_user.dart:98-106, 488-520`: `resolvedEngine` binds statements inside `_db.transaction(...)` via `Zone.current[_zoneRootUserKey]` when `fromZone.attachedDatabase == attachedDatabase`, and inner `transaction(...)` calls reuse the outer transaction via nested `SAVEPOINT`s on `NativeDatabase`.
  - Both `HabitLocalDataSource` and `DailyAccountabilityLocalDataSource` depend on singleton `appDatabaseProvider`.
- **Concrete Reasoning:**
  - Under Rev 2 §9: `HabitUseCase` enters `runSerializedMutation` (`TaskGenerationCoordinator._serialized`) **once** at the outer boundary, then opens `HabitRepository.runInTransaction` (`_db.transaction`), performs Habit/Pause reads & writes, and invokes **un-serialized** coordinator helpers (`cancelHabitFutureTasksUnserialized` / `syncHabitFromDateUnserialized`) which share the active Drift `Transaction` zone.
  - `_serialized` is acquired once; `_db.transaction` wraps both Habit and DailyTask writes; any thrown error aborts all writes cleanly and rejects cleanly in `_serialQueue.then(...)`. `RolloverMissedTasks` acquires only `_db.transaction` (never `_serialized`), so no inverse-lock cycle (`_db.transaction -> _serialized`) exists.
- **Status:** **`RESOLVED`**
- **Remaining Implementation Constraint:** Add a runtime debug/zone guard or private helper naming inside `TaskGenerationCoordinator` ensuring `cancelHabitFutureTasksUnserialized` and `syncHabitFromDateUnserialized` are invoked **only** while an active `_serialized` turn holds the queue (never exposed to un-serialized UI callers).

---

### `F-2`: Archive Boundary, Timezone Correctness & Orphan Habit Rows
- **Evidence from Actual Source:**
  - `pubspec.yaml`: declares `drift`, `drift_flutter`, `flutter_timezone: ^5.1.1`, `uuid`, `flutter_riverpod`, `go_router` — **zero IANA tzdb historical projection library**.
  - `lib/core/utils/clock.dart` & `timezone_service.dart`: expose only `nowUtc()`, `todayLocal()`, and current device `currentTimezoneName()`.
  - `lib/core/database/tables/habits_table.dart` (`51` lines): has `archivedAt` (`int?` UTC millis) and `timezone`, **no `archived_local_date` column** in schema `v3`.
  - `test/features/daily_accountability/domain/usecases/rollover_missed_tasks_test.dart:57-63, 110-113`: tests `past-habit-overdue` (`sourceType: habit, sourceId: 'hab-1'`) with **empty `habits` table** and expects `DailyTaskStatus.missed`.

- **Concrete Mathematical Verification of Rev 2's `utcArchiveDate.addDays(1)` Rule:**
  1. **Scenario 1 — Habit at `UTC+14` (`Pacific/Kiritimati`) near midnight:**
     - Archive instant: `2026-06-15 10:30:00Z` -> User local time is `2026-06-16 00:30` (`archivedLocalDate = 2026-06-16`). Layer 1 cancels `>= 2026-06-16`.
     - `utcArchiveDate = 2026-06-15`; Rev 2 bound `utcArchiveDate.addDays(1) = 2026-06-16`.
     - Task on `2026-06-15` (legitimately before archive): `< 2026-06-16` -> `markMissed` (Correct). Task on `2026-06-16`: `>= 2026-06-16` -> `softCancel` (Correct).
     - Archive instant `2026-06-15 23:30:00Z` -> User local time `2026-06-16 13:30` (`archivedLocalDate = 2026-06-16`), bound `= 2026-06-16` (Exact match).
  2. **Scenario 2 — Habit at `UTC-12` (`Etc/GMT+12`) / `UTC-10` (`Pacific/Honolulu`) — PROVEN FAILURE:**
     - Suppose `UTC-12` archive instant = `2026-06-15 10:00:00Z` -> User local time is **`2026-06-14 22:00`** (`archivedLocalDate = 2026-06-14`).
     - `utcArchiveDate = 2026-06-15`; Rev 2 bound `utcArchiveDate.addDays(1) = 2026-06-16`.
     - If any unfinished tasks remained on **`2026-06-14`** (archive day) or **`2026-06-15`** (day *after* archive) and reached Layer 2 on `2026-06-17`, BOTH dates satisfy `task.localDate < 2026-06-16` -> **wrongly marked `DailyTaskStatus.missed`**!
     - Even in `America/New_York` (`UTC-4` EDT) evening archive at `2026-06-16 02:00:00Z` (`2026-06-15 22:00` EDT, `archivedLocalDate = 2026-06-15`), `utcArchiveDate.addDays(1) = 2026-06-17` fails to soft-cancel both `2026-06-15` and `2026-06-16`!
  3. **Scenario 3 — DST Transition (`America/New_York` UTC-5 <-> UTC-4):**
     - `UTC-4` vs `UTC-5` only widens/narrows when `localDate` crosses midnight between `04:00Z` and `05:00Z`, exposing the identical midnight-split failure whenever evening archiving falls in `[00:00Z, 05:00Z)`.
  4. **Scenario 4 — Timezone Change Around Archive (Layer 1 vs. Layer 2 Consistency):**
     - *Forward travel:* User in `UTC-10` archives on `2026-06-15 15:00` (`2026-06-16 01:00Z`). Layer 1 soft-deletes `>= 2026-06-15`. User flies to `UTC+14` (`2026-06-17`). Because `2026-06-15` & `2026-06-16` already have `deleted_at != null` in SQLite, `getOverdueUnfinishedTasks` (`WHERE deleted_at IS NULL`) never sees them; pre-archive `2026-06-14` rolls over to `missed`. Layer 1 and Layer 2 do **not** contradict each other here because Layer 1 uses exact local `today`.
     - *Backward travel:* User in `UTC+14` archives `2026-06-16` (Layer 1 deletes `>= 2026-06-16`). User flies west so `today` becomes `2026-06-15`. Rollover only inspects `< 2026-06-15` (`<= 2026-06-14`), which is strictly before `2026-06-16`. No contradiction with Layer 1; **however**, in direct DB tests or uncancelled bypass paths (`Layer 2` tested standalone without `ArchiveHabit`), the negative-UTC 1-to-2-day blind spot (`archivedLocalDate` & `archivedLocalDate + 1`) fails correctness!
  5. **Can `utcArchiveDate.addDays(1)` falsely cancel legitimate pre-archive tasks?**
     - Since every standard zone satisfies `-12h <= offset <= +14h`, `archivedLocalDate <= utcArchiveDate + 1` always holds. Therefore `task.localDate >= utcArchiveDate.addDays(1)` never touches `d < archivedLocalDate`.

- **Concrete Reasoning Summary:**
  - The orphan-fixture (`snapshot == null => markMissed`), soft-delete (`deletedAt != null => softCancel`), and pause-window (`HabitPauseRecord` exact `YYYY-MM-DD` => `softCancel`) rules are sound and preserve `rollover_missed_tasks_test.dart`.
  - **However**, `utcArchiveDate.addDays(1)` only prevents false pre-archive erasure at the cost of allowing up to **2 post-archive days (`UTC-1..-12`)** to become `missed` whenever Layer 2 evaluates an uncancelled `archived` Habit task. Correctness across all timezones **cannot** be established from `archivedAtUtcMillis` alone without either persisting `archived_local_date` (schema `v4`) or using a closed pause record / removing the flawed `utcArchiveDate.addDays(1)` claim.

- **Status:** **`UNRESOLVED`** *(specifically for Layer 2's archived-habit UTC+14 date bound when an archived Habit was not cancelled via Layer 1)*

- **Safer Supported Recommendation (No Invented Timezone Dependency):**
  - **If schema MUST remain strictly `v3` (zero migration):**
    - Do **NOT** specify `utcArchiveDate.addDays(1)` as a timezone-complete archive boundary.
    - Recognize the actual invariant of schema `v3`: **Paused-to-Archived** has an exact `resumed_local_date` in `habit_pause_history`; **Active-to-Archived** relies on **Layer 1 (`ArchiveHabit`)** running atomically with `clock.todayLocal()` to cancel all `>= archivedLocalDate` tasks at transition time, leaving only pre-archive `< archivedLocalDate` tasks active (which are legitimately `missed`).
    - If `RolloverSourceEligibilityPort` encounters an uncancelled overdue row on `HabitStatus.archived`: (a) soft-cancel any row covered by a `HabitPauseRecord`, and (b) acknowledge explicitly that `v3` lacks `archived_local_date` — **either** treat any remaining `< today` unfinished row on an `archived` habit as `softCancel` ONLY if product rules confirm `ArchiveHabit` / startup sync always resolves active pre-archive misses before archiving (risking erasing a 1-day-old unrolled-over pre-archive miss if user archived before first rollover), **OR** keep Layer 1 authoritative for `active -> archived` while opening a tracked **`v4` `habits.archived_local_date` (`YYYY-MM-DD`)** column prerequisite before claiming universal Layer 2 archived-date rollover exclusion!

---

### `F-3`: `UnarchiveHabit` and `ResumeHabit` Contract
- **Evidence from Actual Source:**
  - `lib/core/database/tables/habits_table.dart:39-40`: `CHECK (status IN ('active', 'paused', 'archived'))` and `CHECK (pre_archive_status IS NULL OR pre_archive_status IN ('active', 'paused'))`.
  - `lib/features/habits/domain/validators/habit_validator.dart:58-63`: permits `status == paused` with `preArchiveStatus == null` and no pause rows.
  - `lib/features/habits/domain/entities/habit.dart:123-195`: `_habitSentinel` clears `preArchiveStatus: null` and `archivedAtUtcMillis: null`.
  - `lib/features/habits/data/repositories/drift_habit_repository.dart:74-114`: `applyResume` requires closed pause; `updateStatus` takes `HabitPauseRecord? closedPause` (nullable!).
  - `lib/features/habits/domain/policies/habit_lifecycle_policy.dart:6-18`: `archived -> paused` valid; `paused -> active` valid; `archived -> active` invalid; `paused -> paused` invalid.
- **Concrete Reasoning:**
  - `UnarchiveHabit` transitions `archived -> paused` with `closedPause: null` via `updateStatus` without creating synthetic pause rows.
  - `ResumeHabit` transitions `paused -> active` cleanly via `applyResume` when `openPause != null` (clamping monotonically `max(today, pausedLocalDate)` and `max(nowUtc, pausedAtUtc)`), and cleanly via `updateStatus` when `openPause == null` (after `UnarchiveHabit`), refreshing `habit.timezone = _clock.currentTimezoneName()` to match `ResumeResolution`.
  - Re-pausing later (`UnarchiveHabit -> ResumeHabit -> PauseHabit`) creates a clean open pause without hitting `uq_habit_open_pause`. Re-archiving (`UnarchiveHabit -> ArchiveHabit`) finds `openPause == null` and closes cleanly via `updateStatus`.
- **Status:** **`RESOLVED`**
- **Remaining Implementation Constraint:** Fix the idempotency edge noted in Rev 2 §5.4 line 126: a normally paused habit (from `PauseHabit`) also has `status == paused && preArchiveStatus == null && archivedAtUtcMillis == null`. Therefore `UnarchiveHabit` should keep strict `HabitLifecyclePolicy` checks (`status == archived`, so calling `UnarchiveHabit(idempotent: true)` on a normally paused habit never masks an invalid transition as `wasIdempotentNoOp`).

---

### `F-4`: Rollover Batch Accounting & Mutation-Boundary Eligibility
- **Evidence from Actual Source:**
  - `lib/features/daily_accountability/domain/usecases/rollover_missed_tasks.dart:28-93`: `rolloverOverdueTasks()` runs inside `_dailyRepository.runInTransaction` and exits early at line 63 (`if (transitionedInBatch == 0 || overdueBatch.length < _batchLimit) break;`). `markTaskMissed` (`line 78`) currently performs a pre-tx `getTaskById` read before entering `_executor.transition(...)`.
- **Concrete Reasoning:**
  - Counting `handledInBatch = missedInBatch + softCancelledInBatch` prevents premature loop exit when 200 soft-cancelled tasks fill batch 1 ahead of real missed tasks in batch 2.
  - Moving `RolloverSourceEligibilityPort` evaluation inside `_dailyRepository.runInTransaction(...)` for both `rolloverOverdueTasks()` and `markTaskMissed()` guarantees no TOCTOU window between source inspection and `DailyTask` mutation.
- **Status:** **`RESOLVED`**
- **Remaining Implementation Constraint:** `markTaskMissed(taskId)` must open `_dailyRepository.runInTransaction` first, read task + source eligibility inside SQLite's transaction lock, and reject (`InvalidLifecycleTransitionException`) or soft-cancel if ineligible rather than evaluating eligibility before acquiring the transaction.

---

### `F-5`: `HabitScheduleSyncPort` Contracts & Return Values
- **Evidence from Actual Source:**
  - `lib/features/resolutions/domain/ports/daily_schedule_sync_port.dart:28-51` and `lib/features/daily_accountability/domain/services/task_generation_coordinator.dart:268-337`: `syncHabit` already returns `TaskGenerationResult` containing `insertedCount`, `updatedCount`, and `cancelledObsoleteCount`.
- **Concrete Reasoning:**
  - Exposing `runSerializedMutation<T>`, `cancelFutureTasks` -> `Future<int>`, and `syncHabitFromDate` -> `Future<HabitTaskSyncCounts>` with explicit `nowUtcMillis` maps 1:1 onto existing coordinator return values without inventing extra DTO bloat or timestamp drift inside transactions.
- **Status:** **`RESOLVED`**
- **Remaining Implementation Constraint:** Verify `syncHabitFromDateUnserialized` passes caller-provided `fromDate` / `nowUtcMillis` directly to `HabitTaskGenerator` rather than minting a separate `_clock.nowUtc()` timestamp mid-transaction.

---

### `F-6`: Pause Date Boundary Parity (`HabitPauseRecord.containsDate` / Phase 5.2 `P2-3`)
- **Evidence from Actual Source:**
  - `lib/features/habits/domain/entities/habit_pause_record.dart:27-33`, `lib/features/resolutions/domain/entities/resolution_pause_record.dart:46-52`, `lib/features/habits/domain/services/habit_recurrence_evaluator.dart:15`.
- **Concrete Reasoning:**
  - Leaving `HabitPauseRecord.containsDate` unchanged preserves identical `[pausedLocalDate, today]` semantics with `ResolutionPauseRecord` and passes `habit_recurrence_evaluator_test.dart` without unrelated mutation.
- **Status:** **`RESOLVED`** (Confirmed not required in Phase 5.4)
- **Remaining Implementation Constraint:** None.

---

### `F-7`: `CoordinatorSourceLoader` Extraction & Scope Discipline
- **Evidence from Actual Source:**
  - `lib/features/daily_accountability/domain/services/task_generation_coordinator.dart`: currently `406` lines (`lines 98-170` & `369-384` assemble Resolution & Habit inputs before calling pure generators and `reconcileAndPersistTasks`).
- **Concrete Reasoning:**
  - Extracting `_loadActiveResolutionSources` and batch Habit source loading into `CoordinatorSourceLoader` separates persistence-input assembly cleanly from `TaskGenerationCoordinator`'s queue/window orchestration, bringing `TaskGenerationCoordinator` down to ~`335` lines without adding gratuitous interfaces or touching unrelated files.
- **Status:** **`RESOLVED`**
- **Remaining Implementation Constraint:** Keep `CoordinatorSourceLoader` a simple concrete helper inside `daily_accountability/domain/services/` (`<= 90` lines) without introducing extra abstract ports or modifying unrelated coordinators.

---

### `F-8`: Soft-Delete Update Guard in `HabitLocalDataSource`
- **Evidence from Actual Source:**
  - `lib/features/habits/data/datasources/habit_local_datasource.dart:42-74`: uses `insertOnConflictUpdate`. Note `habits` already runs inside `_serialized -> _db.transaction` after `getHabitById` (`where deletedAt.isNull()`).
- **Concrete Reasoning:**
  - Keeping `F-8` as an **Optional improvement** is proportionate; converting touched `applyPause`/`applyResume`/`updateStatus` updates to `WHERE id = :id AND deleted_at IS NULL` + `updatedRows == 1` check is low-risk (~10 lines) and matches `ActivityExecutionLocalDataSource`.
- **Status:** **`RESOLVED`** *(Optional improvement)*
- **Remaining Implementation Constraint:** Keep optional hardening limited to touched lifecycle write paths without refactoring unrelated `upsertHabit`.

---

## 3. Summary Matrix

| Finding | Status | Blocking Implementation? | Key Action / Constraint |
| --- | --- | --- | --- |
| **`F-1`** | **RESOLVED** | No (verify at impl) | Enforce single-entry `_serialized -> _db.transaction -> unserialized sync` with internal assert. |
| **`F-2`** | **UNRESOLVED** *(Archive Layer 2 UTC+14 bound)* | **Yes (Must fix rule)** | Remove invalid claim that `utcArchiveDate.addDays(1)` covers all timezones; align on exact `v3` scope (Layer 1 + pauses + `deletedAt`) or approve `v4` `archived_local_date`. |
| **`F-3`** | **RESOLVED** | No | Keep `UnarchiveHabit` strict on `status == archived` (avoid false `idempotent` no-op on normal pauses). |
| **`F-4`** | **RESOLVED** | No | Wrap `markTaskMissed` eligibility check inside `_dailyRepository.runInTransaction`. |
| **`F-5`** | **RESOLVED** | No | Pass single transaction `nowUtcMillis` end-to-end. |
| **`F-6`** | **RESOLVED** | No | Keep `containsDate` untouched. |
| **`F-7`** | **RESOLVED** | No | Keep `CoordinatorSourceLoader` minimal (`<= 90` lines). |
| **`F-8`** | **RESOLVED** | No | Optional `deletedAt.isNull()` `updatedRows == 1` guard on touched lifecycle writes. |

---

## 4. Final Architecture Sign-off Verdict

**Verdict:** **`APPROVED WITH CONDITIONS`**

All Phase 5.4 lifecycle mechanics (`F-1`, `F-3`, `F-4`, `F-5`, `F-6`, `F-7`, `F-8`) are architecturally verified against the repository and ready for implementation; however, **`UNRESOLVED` P1 finding `F-2`** bars an unconditional `APPROVED` verdict because mathematical verification proves `utcArchiveDate.addDays(1)` leaves a **1- to 2-day blind spot (`UTC-1..-12`)** in Layer 2 archived-habit rollover classification.

**Required Condition Before / At Start of Phase 5.4 Implementation:**
Select and lock one explicit, non-contradictory `F-2` archived-habit rollover rule in Layer 2 (without inventing an unsupported tzdb dependency):
1. **Option 1 (`v3` Zero-Migration Safe Scope — Recommended if `ArchiveHabit` is the sole archival path):** Drop the false `utcArchiveDate.addDays(1)` universal-coverage claim in Layer 2; rely on **Layer 1 (`ArchiveHabit`)** atomic `>= today` cancellation at archive time plus **Layer 2** exact cancellation for `deletedAt != null` and all `HabitPauseRecord` windows (`paused -> archived` covered cleanly), leaving pre-archive `< archivedLocalDate` tasks eligible for `missed` — **without** guessing archive calendar dates from UTC millis.
2. **Option 2 (`v4` Exact Column — Required ONLY if Layer 2 must also classify out-of-band archived habits lacking Layer 1 cancellation):** Add nullable `archived_local_date TEXT NULL` to `habits` in an explicit `v4` migration so both Pause (`paused_local_date`) and Archive (`archived_local_date`) carry timezone-exact `YYYY-MM-DD` calendar truth.

Awaiting explicit user approval and Option 1 vs. Option 2 selection before beginning Phase 5.4 implementation.
