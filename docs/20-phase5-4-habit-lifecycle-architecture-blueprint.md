# Phase 5.4 — Architecture Discovery & Implementation Blueprint (Rev 4)
## Habit Lifecycle Management, Schedule Reconciliation, Rollover Exclusion & Schema v4 Migration

**Project:** Resolution Assistant  
**Target Phase:** Phase 5.4 — Habit Lifecycle Management  
**Prerequisites:** Phase 5.1.1, Phase 5.2, and Phase 5.3 / 5.3.1 (`CLOSED WITH CONDITIONS` in `docs/19-phase5-3-formal-closure.md`)  
**Audit & Decision Alignment:** Incorporates `F-1`..`F-8` (`docs/21`, `docs/22`) and Phase 5.4.3 Schema `v4` Migration Approval (`habits.archived_local_date`)  
**Database Schema Version:** **`4`** *(Upgrades `v3 -> v4` cleanly via `ALTER TABLE habits ADD COLUMN archived_local_date TEXT NULL ...`)*  
**New Dependencies:** None  

---

## 1. Phase 5.4 Objective & Scope

Phase 5.4 implements the domain and data lifecycle workflows for **Habits** (`Pause`, `Resume`, `Archive`, `Unarchive` / `Restore`), executes Habit state mutations and `DailyTask` schedule updates inside a **single atomic SQLite transaction** without coordinator deadlocks, and resolves Phase 5.3 Finding **`P2-2`** (preventing overdue tasks in paused, soft-deleted, or post-archive Habit windows from being rolled over to `missed`).

Phase 5.4 remains strictly at the domain/data/provider layer (`lib/features/habits/`, `lib/features/daily_accountability/`, `lib/app/sync/`), leaving Habit UI, Today Screen UI (`Phase 5.5`), notifications, AI, cloud sync, and Resolution `HistoricalCorrectionPolicy` (`P2-1`) untouched.

---

## 2. Comparison: Resolution Lifecycle vs. Habit Lifecycle

| Dimension | Resolutions (Implemented Reference) | Habits (Phase 5.4 Blueprint) |
| --- | --- | --- |
| Lifecycle States | `draft`, `active`, `paused`, `completed`, `notAchieved`, `archived` | `active`, `paused`, `archived` only (`HabitStatus`) |
| Deadlines & End Conditions | `deadlineDate` / `endDate`, `extendDeadline`, `PausePolicy` quotas | **None** — Habits are ongoing everyday routines |
| Target Progress Attribution | `TargetProgressLogs` / `resolutions.achieved_value` synced on execution | **None** (`ActivityTargetAttributionPort` ignores `ActivitySourceType.habit`) |
| Schedule Storage | Effective-dated child table `ResolutionSchedules` | Inline schedule fields on `Habits` (`startDate`, `recurrenceType`, `selectedDaysMask`, `intervalDays`, `intervalAnchorDate`, `preferredTimeMinutes`) |
| Multi-Slot & Flexible Weekly | Supports `slotCount > 1` & `FlexibleWeeklyProgressGenerator` | Single slot (`slotIndex = 0`) only; **zero** `FlexibleWeeklyProgress` involvement |
| Pause & Audit Storage | `ResolutionPauseHistory` (`uq_open_pause`) + `ResolutionAuditEvents` | `HabitPauseHistory` (`uq_habit_open_pause`) + `habits.archivedAt`, `archivedLocalDate` (`v4`), & `preArchiveStatus` (no `HabitAuditEvents` table) |
| Archive / Unarchive Path | `active\|paused -> archived`; `archived -> paused` (`UnarchiveResolution` creates no pause row, though `ResumeResolution` rejects `openPause == null`) | `active\|paused -> archived`; `archived -> paused` ONLY; **`ResumeHabit` cleanly supports both closed-pause resume and no-pause post-unarchive resume (`[F-3]`)** |
| Tx Atomicity with Tasks | `PauseResolution`/`ResumeResolution`/`ArchiveResolution` run in 2 separate txs | **Single shared SQLite transaction (`_serialized -> _db.transaction -> unserialized sync`) (`[F-1]`)** |

---

## 3. Existing Habits Domain & Data Inventory

Verified directly in repository source files (`schemaVersion => 3`, upgrading to `4`):

### Persistence (`lib/core/database/`)
- `lib/core/database/tables/habits_table.dart` (`Habits` -> `HabitRow`): `status IN ('active', 'paused', 'archived')`, `pre_archive_status IS NULL OR pre_archive_status IN ('active', 'paused')`, `archived_at`, `updated_at`, `deleted_at`, index `idx_habits_status`. **Phase 5.4 (`schemaVersion => 4`) adds `archived_local_date TEXT NULL` with `CHECK (archived_local_date IS NULL OR archived_local_date LIKE '____-__-__')`.**
- `lib/core/database/tables/habit_pause_history_table.dart` (`HabitPauseHistory` -> `HabitPauseRow`): `FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE`, paired `resumed_at` & `resumed_local_date` nullability `CHECK`, `resumed_at >= paused_at`, `resumed_local_date >= paused_local_date`, and unique partial index `uq_habit_open_pause ON habit_pause_history(habit_id) WHERE resumed_at IS NULL`.

### Domain & Data Layer Already Present
- `lib/features/habits/domain/entities/habit.dart`: `Habit` (`copyWith` uses `_habitSentinel` supporting explicit `null` clearing on `preArchiveStatus` and `archivedAtUtcMillis`), `matchesRecurrenceOn(LocalDate)`.
- `lib/features/habits/domain/entities/habit_pause_record.dart`: `HabitPauseRecord`, `containsDate(date, today: today)` (`[pausedLocalDate, resumedLocalDate)` closed; `[pausedLocalDate, today]` open — matches `docs/03` §2.1 & `ResolutionPauseRecord`).
- `lib/features/habits/domain/policies/habit_lifecycle_policy.dart`: `active -> paused | archived`, `paused -> active | archived`, `archived -> paused` (rejects self-transitions and `archived -> active`).
- `lib/features/habits/domain/validators/habit_validator.dart`, `habit_recurrence_evaluator.dart`, `habit_task_generator.dart`.
- `lib/features/habits/domain/repositories/habit_repository.dart`, `habit_local_datasource.dart`, `drift_habit_repository.dart`, `habit_mappers.dart`, `habit_providers.dart`.

### Missing Phase 5.4 Components to Implement
1. `lib/features/habits/domain/usecases/` (`PauseHabit`, `ResumeHabit`, `ArchiveHabit`, `UnarchiveHabit`, `HabitLifecycleTxHelper`).
2. `HabitRepository.runInTransaction` and soft-delete-aware batch rollover snapshot query `getHabitRolloverSnapshotsByIds`.
3. `HabitScheduleSyncPort` + `DriftHabitScheduleSyncAdapter` (with single-entry coordinator lock order).
4. `RolloverSourceEligibilityPort` + `RolloverSourceEligibilityAdapter` + `RolloverMissedTasks` batch/single guards (`P2-2`).

---

## 4. Habit Lifecycle State Machine & Transition Matrix

Enforced by `HabitLifecyclePolicy`:

| From State | To State | Allowed? | UseCase | `preArchiveStatus` Effect | `HabitPauseHistory` Effect |
| --- | --- | --- | --- | --- | --- |
| `active` | `paused` | **Yes** | `PauseHabit` | Preserved (`null`) | Inserts open pause (`pausedLocalDate: today`) |
| `active` | `archived` | **Yes** | `ArchiveHabit` | `HabitStatus.active` | Sets `archivedAtUtcMillis` & exact `archivedLocalDate = today`; pauses unchanged |
| `paused` | `active` | **Yes** | `ResumeHabit` | Preserved (`null`) | Closes open pause if `openPause != null`; clean `updateStatus` if `openPause == null` (`[F-3]`) |
| `paused` | `archived` | **Yes** | `ArchiveHabit` | `HabitStatus.paused` | Sets `archivedAtUtcMillis` & exact `archivedLocalDate = today`; closes open pause with monotonic TZ-clamped dates |
| `archived` | `paused` | **Yes** | `UnarchiveHabit` | Cleared (`null`) | Clears `archivedAtUtcMillis` & `archivedLocalDate`; **does NOT fabricate an open pause row (`[F-3]`)** |
| `archived` | `active` | **No** | *Rejected* | — | Throws `InvalidLifecycleTransitionException` |
| `X` | `X` | **Rejected by default** | *Rejected unless `idempotent: true`* | Unchanged | If `idempotent: true`, executes idempotent future-task sync/cancel without duplicate pause inserts |

---

## 5. Lifecycle Workflows Specification

All four UseCases operate inside one serialized, single-transaction call via `HabitLifecycleTxHelper` using injected `AppClock` and UUIDv7 `idGenerator`.

### 5.1 `PauseHabit`
- **Command:** `habitId`, optional `reason` (trimmed; `null` if blank), `bool idempotent = false`.
- **Execution inside `_scheduleSyncPort.runSerializedMutation` -> `_habitRepository.runInTransaction`:**
  1. Read `habit = await _habitRepository.getHabitById(habitId)`. If `null` (missing or soft-deleted), throw `ResolutionNotFoundException`.
  2. If `habit.status == HabitStatus.paused && idempotent`: verify existing `openPause = await _habitRepository.getOpenPause(habit.id)`; call `_scheduleSyncPort.cancelFutureTasks(habitId: habit.id, fromDate: today, nowUtcMillis: nowUtcMillis)` (cancelling any uncancelled tasks `>= today` without inserting a second open pause row); return `HabitLifecycleResult(..., wasIdempotentNoOp: true)`.
  3. Assert `HabitLifecyclePolicy.assertTransitionAllowed(from: habit.status, to: HabitStatus.paused)` (rejects self-transition when `idempotent == false`, and rejects `archived -> paused` cleanly so callers use `UnarchiveHabit`).
  4. Verify `await _habitRepository.getOpenPause(habit.id) == null`; insert `HabitPauseRecord(id: _idGenerator(), habitId: habit.id, pausedAtUtcMillis: nowUtcMillis, pausedLocalDate: today, reason: normalizedReason)`.
  5. Update `habit.copyWith(status: HabitStatus.paused, updatedAtUtcMillis: nowUtcMillis)` via `_habitRepository.applyPause`.
  6. Soft-cancel unfinished tasks `>= today` via `_scheduleSyncPort.cancelFutureTasks(habitId: habit.id, fromDate: today, nowUtcMillis: nowUtcMillis)`.
- **Preservation:** All `DailyTask` rows `< today` (`completed`, `partiallyCompleted`, `intentionallySkipped`, `missed`) and `ActivityLog` rows remain completely untouched. Completed tasks on `today` (completed prior to pausing) remain `completed` and untouched (`status IN ('not_started', 'in_progress')` filter in `cancelUnfinishedFutureTasks`).

### 5.2 `ResumeHabit` (Resolves `[F-3]`)
- **Command:** `habitId`, `bool idempotent = false`.
- **Execution inside `_scheduleSyncPort.runSerializedMutation` -> `_habitRepository.runInTransaction`:**
  1. Read `habit = await _habitRepository.getHabitById(habitId)`. If `null`, throw `ResolutionNotFoundException`.
  2. If `habit.status == HabitStatus.active && idempotent`: reconcile `[today, today + horizon - 1]` via `_scheduleSyncPort.syncHabitFromDate(habit: habit, fromDate: today, nowUtcMillis: nowUtcMillis)` and return `HabitLifecycleResult(..., wasIdempotentNoOp: true)`.
  3. Assert `HabitLifecyclePolicy.assertTransitionAllowed(from: habit.status, to: HabitStatus.active)` (rejects `archived -> active` and active self-transitions when `!idempotent`).
  4. Build `updated = habit.copyWith(status: HabitStatus.active, updatedAtUtcMillis: nowUtcMillis)`.
  5. Read `openPause = await _habitRepository.getOpenPause(habit.id)`:
     - **Case A (`openPause != null` — normal `PauseHabit -> ResumeHabit`):**
       - Monotonically clamp closure so DB `CHECK`s never fail after backward timezone travel (`[F-10]` / `§10`):
         - `safeResumedAt = max(nowUtcMillis, openPause.pausedAtUtcMillis)`
         - `safeResumedLocalDate = today < openPause.pausedLocalDate ? openPause.pausedLocalDate : today`
       - `closedPause = openPause.close(resumedAtUtcMillis: safeResumedAt, resumedLocalDate: safeResumedLocalDate)`
       - Persist via `_habitRepository.applyResume(habit: updated, closedPause: closedPause)`.
     - **Case B (`openPause == null` — restored-paused `ArchiveHabit -> UnarchiveHabit -> ResumeHabit` path, `[F-3]`):**
       - Do **NOT** throw! Persist cleanly via `_habitRepository.updateStatus(habit: updated, closedPause: null)`.
  6. Ensure `updated.updatedAtUtcMillis` is monotonic (`>= safeResumedAt` in Case A) and reconcile forward schedule atomically via `_scheduleSyncPort.syncHabitFromDate(habit: updated, fromDate: today, nowUtcMillis: safeSyncMillis)`:
     - Generates tasks for `[max(today, habit.startDate), today + horizonDays - 1]`.
     - Half-open `[pausedLocalDate, resumedLocalDate)` excludes prior paused days and treats `today == resumedLocalDate` (including same-day pause+resume `[D, D)`) as immediately active.
     - **Zero backfill** inside `[pausedLocalDate, today)`. Preserves any already-completed task on `today`. Preserves `startDate` and `intervalAnchorDate` unchanged for interval recurrence continuity.

### 5.3 `ArchiveHabit` (`schemaVersion => 4`, Contract & Idempotency)
- **Command:** `habitId`, `bool idempotent = false`.
- **Execution inside `_scheduleSyncPort.runSerializedMutation` -> `_habitRepository.runInTransaction`:**
  1. Read `habit = await _habitRepository.getHabitById(habitId)`. If `null` (missing or soft-deleted), throw `ResolutionNotFoundException`.
  2. Resolve exact Habit-local archive calendar date & UTC instant inside the serialized lock: `today = _clock.todayLocal()` and `nowUtcMillis = _clock.nowUtc().millisecondsSinceEpoch`.
  3. If `habit.status == HabitStatus.archived`:
     - If `idempotent == false`, assert `HabitLifecyclePolicy.assertTransitionAllowed` -> throws `InvalidLifecycleTransitionException`.
     - If `idempotent == true`: **do NOT overwrite `habit.archivedAtUtcMillis`, `habit.archivedLocalDate`, or `habit.preArchiveStatus` (preserves original archive date!)**; re-run `_scheduleSyncPort.cancelFutureTasks(habitId: habit.id, fromDate: today, nowUtcMillis: nowUtcMillis)` cleanly inside the transaction and return `HabitLifecycleResult(..., wasIdempotentNoOp: true)`.
  4. Assert `HabitLifecyclePolicy.assertTransitionAllowed(from: habit.status, to: HabitStatus.archived)`.
  5. Read `openPause = await _habitRepository.getOpenPause(habit.id)`. If `openPause != null`, close it atomically via `closePauseClamped` (`max(nowUtcMillis, pausedAt)` and `max(today, pausedLocalDate)`).
  6. Update `archived = habit.copyWith(status: HabitStatus.archived, preArchiveStatus: habit.status, archivedAtUtcMillis: effectiveNowMillis, archivedLocalDate: today, updatedAtUtcMillis: effectiveNowMillis)` via `_habitRepository.updateStatus(habit: archived, closedPause: closedPause)`.
  7. Soft-cancel all eligible unfinished tasks (`not_started`, `in_progress`, `localDate >= today`) atomically inside the **same Drift transaction** (`_scheduleSyncPort.cancelFutureTasks`). If cancellation fails, the Habit status update (`archivedLocalDate`, `archivedAtUtcMillis`, `status`) and pause closure roll back completely.
- **Immutability Under Later TZ Changes:** Because `archivedLocalDate` is persisted as `YYYY-MM-DD` text, subsequent device timezone changes never alter `habit.archivedLocalDate`, and `archivedLocalDate` is never re-derived from `archivedAtUtcMillis`.
- **Preservation:** All `completed`, `partiallyCompleted`, `intentionallySkipped`, and previously rolled-over `missed` `DailyTask` rows as well as all historical `ActivityLog` rows remain untouched and queryable.

### 5.4 `UnarchiveHabit` (Resolves `[F-3]` & Clears `v4` Archive Fields)
- **Command:** `habitId`, `bool idempotent = false`.
- **Adopted Contract (Verified Against `HabitRepository` & `HabitsTable` CHECKs):**
  1. Read `habit = await _habitRepository.getHabitById(habitId)`. If `null`, throw `ResolutionNotFoundException`.
  2. Keep `UnarchiveHabit` strictly gated on `habit.status == HabitStatus.archived` via `HabitLifecyclePolicy.assertTransitionAllowed(from: habit.status, to: HabitStatus.paused)` (so a normally paused habit is never mistaken for an idempotent unarchive no-op).
  3. Create `restored = habit.copyWith(status: HabitStatus.paused, preArchiveStatus: null, archivedAtUtcMillis: null, archivedLocalDate: null, updatedAtUtcMillis: nowUtcMillis)`.
  4. **Do NOT fabricate a new `HabitPauseRecord`**. Persist via `_habitRepository.updateStatus(habit: restored, closedPause: null)` — atomically clearing `preArchiveStatus`, `archivedAtUtcMillis`, and `archivedLocalDate` inside the transaction.
  5. Cancel any stray unfinished tasks `>= today` cleanly inside the transaction (`generatedTaskCount = 0`). Tasks stay suspended until user explicitly invokes `ResumeHabit` (`§5.2` Case B).

---

## 6. Schedule Reconciliation & Window Interaction

- **Immediate Sync:** `PauseHabit`, `ArchiveHabit`, and `UnarchiveHabit` soft-delete (`deleted_at = nowUtcMillis`) unfinished `DailyTask`s (`not_started`, `in_progress`) with `localDate >= today` atomically inside their transaction. `ResumeHabit` regenerates `[today, today + horizonDays - 1]` atomically, preserving completed tasks on `today`.
- **Rolling Sync (`TaskGenerationCoordinator.synchronizeWindow()`):**
  - `active` Habits evaluate via `HabitTaskGenerator` (skipping dates before `startDate` or inside `HabitPauseRecord` windows).
  - `paused` and `archived` Habits emit `SourceFullCancellationScope(fromDate: today)`.
- **Phase 5.2 Finding `P2-3` Decision (`[F-6]`):** Do **NOT** modify `HabitPauseRecord.containsDate(date, today: today)` semantics (`[pausedLocalDate, today]`). It matches `ResolutionPauseRecord.containsDate` (`docs/03` §2.1), `HabitRecurrenceEvaluator` already rejects non-`active` habits first, and `RolloverMissedTasks` only queries `localDate < today`. Mutating `containsDate` is unnecessary and risks semantic divergence.

---

## 7. Rollover Integration (`P2-2` Resolution — Schema `v4` Exact Eligibility & `F-2` / `F-4`)

### Inspected Constraints & `v4` Foundation
- Existing `pubspec.yaml` / `AppClock` / `AppTimezoneCoordinator` expose no historical IANA tzdb converter; therefore schema **`v4`** adds `habits.archived_local_date TEXT NULL` to store the exact `YYYY-MM-DD` calendar date captured at `ArchiveHabit` time rather than inferring it from `archived_at` UTC millis.
- Existing Phase 5.3.1 test `rollover_missed_tasks_test.dart:57-63, 110-113` inserts `past-habit-overdue` (`sourceId: 'hab-1'`) with no row in `habits` and expects `DailyTaskStatus.missed`.

### Exact Two-Layer Design
1. **Layer 1 (Exact Primary Guard at Archive & Pause Time):**
   - `ArchiveHabit` & `PauseHabit` read `today = _clock.todayLocal()` inside the transaction, persist `archivedLocalDate = today` (on Archive) / `pausedLocalDate = today` (on Pause), and atomically soft-cancel unfinished tasks `>= today` in the same Drift transaction.
2. **Layer 2 (`RolloverSourceEligibilityPort` Batch Guard inside `RolloverMissedTasks` Transaction):**
   - Executed strictly **inside** `_dailyRepository.runInTransaction` for both `rolloverOverdueTasks()` (`<= 200`-row batches) and `markTaskMissed(taskId)` (`F-4`).
   - Batch-loads `HabitRepository.getRolloverSnapshotsByIds` (querying `habits` **without** `deletedAt.isNull()`) and `getPauseHistoryForHabits` once per batch (**zero N+1 queries**).
   - **Exact Classification Rules for an Overdue Unfinished Habit Task (`task.localDate < today`):**
     1. **Absent row (`snapshot == null`, e.g. orphan fixture):** Return **`markMissed`** (`rollover_missed_tasks_test.dart` preserved untouched).
     2. **Soft-deleted Habit row (`snapshot.isDeleted`, `deletedAt != null`):** Return **`softCancel`**.
     3. **Paused window (`task.localDate` inside ANY `HabitPauseRecord.containsDate(task.localDate, today: today)`):** Return **`softCancel`** (`YYYY-MM-DD` accuracy from `habit_pause_history`).
     4. **Archived Habit row (`snapshot.status == HabitStatus.archived`):**
        - **If `snapshot.archivedLocalDate != null`:**
          - `task.localDate >= snapshot.archivedLocalDate!` -> **`softCancel`** (exact post-archive cancellation).
          - `task.localDate < snapshot.archivedLocalDate!` (outside pause windows) -> **`markMissed`** (exact historical pre-archive miss preserved cleanly across all timezones, DST changes, and midnight crossings!).
        - **If `snapshot.archivedLocalDate == null` (legacy pre-`v4` `v3` row):** Return **`softCancel`** safely so ambiguous legacy rows are never inferred from `archivedAtUtcMillis` or wrongly marked `missed`.
     5. **Active or currently Paused Habit outside pause windows (`< pausedLocalDate`):** Return **`markMissed`**.
   - **Batch Loop Fix (`F-4`):** Count `handledInBatch = missedInBatch + softCancelledInBatch`; exit early only when `handledInBatch == 0 || overdueBatch.length < _batchLimit`.
   - **`markTaskMissed(taskId)` Parity:** Evaluates `RolloverSourceEligibilityPort` inside `_dailyRepository.runInTransaction` before mutating the row.
   - **History Preservation:** Completed, partial, skipped, prior-missed `DailyTask`s and all `ActivityLog`s remain untouched.

---

## 8. Flexible Weekly Progress Interaction

Habits do not define `DailyScheduleMode.flexibleWeekly` or `TargetProgressLogs`. `TaskGenerationCoordinator.syncHabit` returns `flexibleWeeklyItems: const []`. Habit lifecycle transitions have **zero impact** on Resolution `FlexibleWeeklyProgress` calculations.

---

## 9. Transaction, Lock-Ordering & Concurrency Model (Resolves `[F-1]`)

### Guaranteed Single-Entry Call Flow & Strict Lock Order

Look at `TaskGenerationCoordinator._serialized` (`task_generation_coordinator.dart:64-76`): `_serialQueue` is a **non-reentrant** FIFO `Completer` chain (`_serialQueue = _serialQueue.then(...)`). Re-entering `_serialized` from inside `_serialized` deadlocks permanently.

Therefore, Phase 5.4 mandates this exact non-reentrant call flow and strict outer-to-inner lock order:

```text
HabitUseCase.call(...)
  └─[1. Acquire ONCE] _habitScheduleSyncPort.runSerializedMutation(...)
        └─ TaskGenerationCoordinator._serialized (queues behind synchronizeWindow / other syncs)
              └─[2. Acquire DB Tx] _habitRepository.runInTransaction(...)
                    └─ AppDatabase._db.transaction(...)  <-- Zone holds single Drift Transaction
                          ├─ Read Habit & OpenPause inside SQLite lock
                          ├─ Validate HabitLifecyclePolicy + monotonic TZ clamp
                          ├─ Mutate Habits & HabitPauseHistory (reuses active Zone Transaction / SAVEPOINT)
                          └─[3. Un-serialized ONLY] _habitScheduleSyncPort.cancelFutureTasks / syncHabitFromDate
                                └─ TaskGenerationCoordinator.*Unserialized(...) [NO _serialized call!]
                                      └─ DailyAccountabilityRepository.* (reuses active Zone Transaction / SAVEPOINT)
```

### Lock Invariants, Rollback & Concurrency
1. **Strict Lock Order:** `TaskGenerationCoordinator._serialized` -> `AppDatabase._db.transaction` -> un-serialized DailyTask sync/cancel. Never reversed (`_db.transaction -> _serialized` is forbidden) and `_serialized` is **never** re-entered.
2. **Cross-Feature Single-Transaction Atomicity (Verified in `drift-2.34.4` `connection_user.dart:98-106, 488-520`):** Both `HabitLocalDataSource` and `DailyAccountabilityLocalDataSource` bind to singleton `appDatabaseProvider`. Inside Step 2's transaction zone, `resolvedEngine` runs all inner SQLite queries and `SAVEPOINT`s on the same outer SQLite transaction. Any failure in Step 3 throws out of Step 2, rolling back `habits`, `habit_pause_history`, and `daily_tasks` completely, then propagates cleanly out of Step 1 without wedging `_serialQueue`.
3. **Concurrency Serialization:** Concurrent `[PauseHabit, PauseHabit]`, `[ResumeHabit, synchronizeWindow()]`, or `[PauseHabit, ArchiveHabit]` queue in `_serialQueue`; the second operation reads committed post-winner DB state inside Step 2 and cleanly rejects invalid transitions (`InvalidLifecycleTransitionException`) or handles explicit `idempotent: true` no-ops without duplicate `HabitPauseRecord` inserts (`uq_habit_open_pause`).

---

## 10. Timezone & Date Behavior (`LocalDate`, Midnight, TZ Shifts, DST)

- All lifecycle transitions compute dates via injected `AppClock.todayLocal()`, `AppClock.nowUtc()`, and pure UTC-midnight `LocalDate` arithmetic (`addDays`, `<`, `>=`), immune to 23h/25h DST length shifts and midnight UTC splits (`20:30Z` vs `Asia/Kolkata` next day).
- **Backward Timezone Travel (`today < pausedLocalDate`):** Both `ResumeHabit` and `ArchiveHabit` share `HabitLifecycleTxHelper.closePauseClamped(...)`:
  - `safeResumedAtUtc = max(nowUtcMillis, openPause.pausedAtUtcMillis)`
  - `safeResumedLocalDate = today < openPause.pausedLocalDate ? openPause.pausedLocalDate : today`
  - Satisfies `HabitValidator` and SQLite `CHECK (resumed_at >= paused_at)` / `CHECK (resumed_local_date >= paused_local_date)`.
- **Resume Habit Timezone Refresh:** Match `ResumeResolution` (`resume_resolution.dart:117`): refresh `habit.timezone = _clock.currentTimezoneName()` on `ResumeHabit`.

---

## 11. Database & Schema v4 Migration Plan (Inspected Repo Conventions)

### 11.1 Exact `v4` Schema Design
- **`lib/core/database/tables/habits_table.dart` (`Habits`):**
  - Add column directly below `archivedAt`:
    ```dart
    TextColumn get archivedLocalDate => text().nullable()();
    ```
  - Add table `customConstraints` entry:
    ```dart
    "CHECK (archived_local_date IS NULL OR archived_local_date LIKE '____-__-__')"
    ```
  - *(Note: `archived_at` and `archived_local_date` are NOT forced paired-non-null by a strict DB `CHECK` so pre-existing `v3` rows with `archived_at != NULL` keep `archived_local_date = NULL` validly on upgrade; non-archived clearing is validated in `HabitValidator` when `status != archived && archivedLocalDate != null`.)*
- **`lib/core/database/app_database.dart` & `app_database.g.dart`:**
  - Bump `int get schemaVersion => 4;`.
  - Run `dart run build_runner build --delete-conflicting-outputs` to regenerate `HabitRow`, `HabitsCompanion`, and `$HabitsTable` in `app_database.g.dart` with `archivedLocalDate`.

### 11.2 Migration Strategy (`v3 -> v4` and Multi-Step Paths)
- Follows existing `AppDatabase.migration` (`onUpgrade` executes all steps inside `await transaction(() async { ... })`, matching `_migrateV1ToV2` and `_migrateV2ToV3`):
  ```dart
  if (from < 2 && to >= 2) await _migrateV1ToV2(m);
  if (from < 3 && to >= 3) await _migrateV2ToV3();
  if (from < 4 && to >= 4) await _migrateV3ToV4();
  ```
- **Exact `_migrateV3ToV4()` SQL Statement:**
  ```dart
  Future<void> _migrateV3ToV4() async {
    await customStatement(
      'ALTER TABLE "habits" ADD COLUMN "archived_local_date" TEXT NULL '
      "CHECK (archived_local_date IS NULL OR archived_local_date LIKE '____-__-__');",
    );
  }
  ```
  - *(Using `customStatement` with `ADD COLUMN ... CHECK (...)` rather than `m.addColumn` alone guarantees upgraded `v3` databases enforce the exact same date-format `CHECK` constraint as freshly created `v4` databases, without dropping `habits` or triggering `habit_pause_history`'s `ON DELETE CASCADE`!)*
- **Multi-Step Path Verification (`v1 -> v4`, `v2 -> v4`, `v3 -> v4`, fresh `v4`):**
  - Fresh `v4` (`onCreate`): `m.createAll()` creates `habits` with `archived_local_date` and its `CHECK` directly.
  - `v3 -> v4`: `_migrateV3ToV4()` adds `archived_local_date` (`NULL` default on all existing `v3` rows).
  - `v1 -> v4` / `v2 -> v4`: `_migrateV1ToV2(m)` creates `v4` `habits` (via current table def), `_migrateV2ToV3()` recreates `habits_v3` explicitly copying `v2/v3` columns (`id..deleted_at`), and `_migrateV3ToV4()` immediately adds `archived_local_date` cleanly. All paths terminate with identical schema (`user_version == 4`, zero duplicate column errors).

### 11.3 Existing Rows, Indexes, Rollback & Compatibility
- **Existing-Row Defaults:** Existing `v3` rows (`active`, `paused`, `archived`, deleted) receive `archived_local_date = NULL`. We never backfill `archived_local_date` from `archived_at` UTC millis.
- **Indexes & Constraints:** Existing `idx_habits_status` and `uq_habit_open_pause` require zero rebuild or change. Existing `HabitPauseHistory` cascade FK remains intact untouched.
- **Rollback Safety:** `onUpgrade` wraps step transitions in SQLite's `transaction(...)`; any DDL/constraint failure rolls back completely leaving `user_version == 3` intact.
- **Repository & Mapper Compatibility:**
  - Add `final LocalDate? archivedLocalDate;` (`null` default in constructor + `_habitSentinel` in `copyWith`) to `Habit` (`lib/features/habits/domain/entities/habit.dart`) -> preserves source compatibility for every existing caller/test constructing `Habit(...)`.
  - Update `HabitRowMapper` / `HabitDomainMapper` (`lib/features/habits/data/mappers/habit_mappers.dart`) to parse/serialize `archivedLocalDate`.
  - Update `HabitValidator.validateHabit` to reject `status != HabitStatus.archived && archivedLocalDate != null`, while permitting `status == archived && archivedLocalDate == null` (legacy `v3` rows).

### 11.4 Schema Verification Requirements
- As noted in prior phases (`docs/19`), `drift_dev 2.34.0` vs `drift 2.34.4` blocks `dart run drift_dev schema dump` / `SchemaVerifier`, while `build_runner` codegen runs cleanly. Therefore Phase 5.4 follows the established project pattern in `test/core/database/`:
  1. Add `test/core/database/v3_schema_snapshot.dart` capturing genuine `v3` DDL (`habits`, `habit_pause_history`, `daily_tasks`, `activity_logs`, all indexes & CHECKs) matching `_migrateV2ToV3` + `v1` tables.
  2. Extend `test/core/database/app_database_migration_test.dart` (`NativeDatabase` temp-file `onUpgrade` tests) verifying:
     - `v3 -> v4` (populated active, paused, legacy-archived habits + `daily_tasks` + `activity_logs` + `habit_pause_history`) upgrades cleanly (`PRAGMA user_version == 4`, `PRAGMA foreign_keys == 1`), preserves 100% of rows with `archived_local_date == NULL`, and enforces invalid-date `CHECK` rejection (`'invalid-date'`).
     - Multi-step `v1 -> v4` and `v2 -> v4` upgrade paths complete cleanly.
     - Forced `v3 -> v4` failure mid-migration rolls back cleanly leaving `user_version == 3` intact.

---

## 12. Feature Boundaries & P2 Findings Decisions

### Feature Module Boundaries
- **`features/habits/`** owns `PauseHabit`, `ResumeHabit`, `ArchiveHabit`, `UnarchiveHabit`, `HabitLifecycleResult`, `HabitLifecycleTxHelper`, `HabitScheduleSyncPort`, `HabitRolloverSnapshot`. Never imports `daily_accountability` data/tables or `TaskGenerationCoordinator`.
- **`features/daily_accountability/`** owns `DriftHabitScheduleSyncAdapter`, `RolloverSourceEligibilityPort`, `TaskGenerationCoordinator` (+ extracted `CoordinatorSourceLoader`), `RolloverMissedTasks`. Never imports `HabitLocalDataSource` or `habits` tables directly.
- **`lib/app/sync/`** hosts composition-root wiring (`habit_lifecycle_providers.dart`, `rollover_source_eligibility_adapter.dart`, `accountability_execution_providers.dart`).

### Audit P2 Findings Disposition Summary (`F-4` through `F-8`)

| Finding | Topic | Audit Disposition | Blueprint Treatment |
| --- | --- | --- | --- |
| **`F-4`** | Rollover loop exits early if batch 1 is all `softCancelled` + `markTaskMissed` guard | **1. Required in Phase 5.4** | Count `markedMissed + softCancelled` in `RolloverMissedTasks` batch exit check and enforce `RolloverSourceEligibilityPort` inside `markTaskMissed`. |
| **`F-5`** | `HabitScheduleSyncPort` method contracts & return counts | **1. Required in Phase 5.4** | Unified signatures with explicit `nowUtcMillis` and returned `int` / `HabitTaskSyncCounts`. |
| **`F-6`** | `HabitPauseRecord.containsDate` / Phase 5.2 `P2-3` open pause past `today` | **4. Not required, with evidence** | Do **not** alter `HabitPauseRecord.containsDate` (`[pausedLocalDate, today]` parity with `ResolutionPauseRecord`; guarded already by `status == active` & `localDate < today`). |
| **`F-7`** | `TaskGenerationCoordinator` (`406` lines) file-size ceiling | **1. Required in Phase 5.4** *(minimal extraction)* | Extract source-loading helper (`CoordinatorSourceLoader`) so `TaskGenerationCoordinator` drops to `~335` lines (`< 400`, target `< 350`). |
| **`F-8`** | `HabitLocalDataSource` `deletedAt.isNull()` guard on `applyPause`/`applyResume`/`updateStatus` | **3. Optional improvement** | Already protected by in-tx `getHabitById` under `_serialized -> _db.transaction`; optionally harden touched writes to `WHERE id = :id AND deleted_at IS NULL` + `updatedRows == 1` (`~10` lines). |

---

## 13. Corrected File-Level Implementation Plan (`<= 400` Lines / File, Target `< 300`)

### Batch 0 — Schema `v4` (`archived_local_date`) & Habit Domain/Mapper Prep
| File | Action | Responsibility | Est. Lines |
| --- | --- | --- | ---: |
| `lib/core/database/tables/habits_table.dart` | **Modified** | Add `archivedLocalDate` nullable column + `LIKE '____-__-__'` `CHECK` constraint | ~55 |
| `lib/core/database/app_database.dart` & `.g.dart` | **Modified + Generated** | `schemaVersion => 4`, `_migrateV3ToV4()`, regenerate `app_database.g.dart` via `build_runner` | ~365 |
| `lib/features/habits/domain/entities/habit.dart` | **Modified** | Add `LocalDate? archivedLocalDate` (default `null`) + `_habitSentinel` `copyWith` support | ~205 |
| `lib/features/habits/data/mappers/habit_mappers.dart` | **Modified** | Parse/serialize `archivedLocalDate` cleanly | ~96 |
| `lib/features/habits/domain/validators/habit_validator.dart` | **Modified** | Reject non-null `archivedLocalDate` when `status != HabitStatus.archived` | ~98 |

### Batch 1 — Ports, Models & Transaction Support
| File | Action | Responsibility | Est. Lines |
| --- | --- | --- | ---: |
| `lib/features/habits/domain/entities/habit_lifecycle_result.dart` | **New** | Immutable `HabitLifecycleResult` & `HabitTaskSyncCounts` | ~50 |
| `lib/features/habits/domain/entities/habit_rollover_snapshot.dart` | **New** | Immutable `HabitRolloverSnapshot` (`status`, `isDeleted`, `archivedAtUtcMillis`, `archivedLocalDate`, `pauseHistory`) | ~38 |
| `lib/features/habits/domain/ports/habit_schedule_sync_port.dart` | **New** | `runSerializedMutation<T>`, `cancelFutureTasks` -> `Future<int>`, `syncHabitFromDate` -> `Future<HabitTaskSyncCounts>` | ~45 |
| `lib/features/habits/domain/repositories/habit_repository.dart` | **Modified** | Add `runInTransaction<T>` and `getRolloverSnapshotsByIds(Set<String>)` | ~55 |
| `lib/features/habits/data/datasources/habit_local_datasource.dart` | **Modified** | Add `runInTransaction`, `getHabitsIncludingDeletedByIds`, optional `deletedAt.isNull()` update guard (`F-8`) | ~125 |
| `lib/features/habits/data/repositories/drift_habit_repository.dart` | **Modified** | Implement `runInTransaction` and `getRolloverSnapshotsByIds` (including `archivedLocalDate`) | ~180 |

### Batch 2 — Habit Lifecycle UseCases (`lib/features/habits/domain/usecases/`)
| File | Action | Responsibility | Est. Lines |
| --- | --- | --- | ---: |
| `lib/features/habits/domain/usecases/habit_lifecycle_tx_helper.dart` | **New** | Shared `_scheduleSyncPort.runSerializedMutation` -> `_habitRepository.runInTransaction`, `closePauseClamped`, empty-safe `normalizeReason` | ~90 |
| `lib/features/habits/domain/usecases/pause_habit.dart` | **New** | `active -> paused`, open pause insert, atomic `cancelFutureTasks` | ~90 |
| `lib/features/habits/domain/usecases/resume_habit.dart` | **New** | `paused -> active`, handles BOTH `openPause != null` (`applyResume` clamped) and `openPause == null` (`updateStatus`, `[F-3]`), forward sync | ~100 |
| `lib/features/habits/domain/usecases/archive_habit.dart` | **New** | `active\|paused -> archived`, persists exact `archivedLocalDate = today` + `archivedAtUtcMillis` + `preArchiveStatus`, closes open pause if any (`closePauseClamped`), atomic `cancelFutureTasks`, idempotent date preservation | ~100 |
| `lib/features/habits/domain/usecases/unarchive_habit.dart` | **New** | `archived -> paused` without synthetic pause (`[F-3]`), clears `preArchiveStatus`, `archivedAtUtcMillis`, & `archivedLocalDate` atomically, `cancelFutureTasks` | ~85 |

### Batch 3 — Daily Accountability Coordination & `P2-2` Safeguard
| File | Action | Responsibility | Est. Lines |
| --- | --- | --- | ---: |
| `lib/features/daily_accountability/domain/services/coordinator_source_loader.dart` | **New** | Extracted `_loadActiveResolutionSources` & `_loadHabitSyncInputs` (`F-7`) | ~85 |
| `lib/features/daily_accountability/domain/services/task_generation_coordinator.dart` | **Modified** | Expose `runSerialized<T>` + un-serialized internal `cancelHabitFutureTasksUnserialized` & `syncHabitFromDateUnserialized` (`F-1`), stays `< 350` lines (`F-7`) | ~335 |
| `lib/features/daily_accountability/data/adapters/drift_habit_schedule_sync_adapter.dart` | **New** | Concrete `HabitScheduleSyncPort` invoking `runSerialized` once at outer boundary and un-serialized methods inside TX (`F-1`, `F-5`) | ~75 |
| `lib/features/daily_accountability/domain/ports/rollover_source_eligibility_port.dart` | **New** | Batch `classifyOverdueTasks(List<DailyTask>, {required LocalDate today})` (`markMissed` vs `softCancel`) | ~55 |
| `lib/features/daily_accountability/domain/repositories/daily_accountability_repository.dart` | **Modified** | Add `softCancelTasksInTx({required List<String> taskIds, required int nowUtcMillis})` | ~240 |
| `lib/features/daily_accountability/data/datasources/activity_execution_local_datasource.dart` & `drift_daily_accountability_repository.dart` | **Modified** | Implement `softCancelTasksInTx` | ~250 / ~275 |
| `lib/features/daily_accountability/domain/usecases/rollover_missed_tasks.dart` & `activity_execution_result.dart` | **Modified** | Apply `RolloverSourceEligibilityPort` in batch + `markTaskMissed`, fix batch loop termination (`markedMissed + softCancelled`, `F-4`), expose `softCancelledCount` | ~140 / ~55 |
| `lib/app/sync/rollover_source_eligibility_adapter.dart` | **New** | Exact `< archivedLocalDate` (`markMissed`) vs `>= archivedLocalDate` (`softCancel`), `NULL` legacy fallback (`softCancel`), `deletedAt` (`softCancel`), pause windows (`softCancel`), missing fixture (`markMissed`) (`F-2`) | ~110 |

### Batch 4 — Composition Root Providers
| File | Action | Responsibility | Est. Lines |
| --- | --- | --- | ---: |
| `lib/app/sync/habit_lifecycle_providers.dart` | **New** | `habitScheduleSyncPortProvider`, `pauseHabitProvider`, `resumeHabitProvider`, `archiveHabitProvider`, `unarchiveHabitProvider` | ~65 |
| `lib/app/sync/accountability_execution_providers.dart` | **Modified** | Wire `rolloverSourceEligibilityPortProvider` into `rolloverMissedTasksProvider` | ~75 |

### Batch 5 — Focused Test Suites & `v3 -> v4` Migration Verification
| File | Scope | Est. Lines |
| --- | --- | ---: |
| `test/core/database/v3_schema_snapshot.dart` | **New** — Genuine `v3` SQLite DDL snapshot matching `_migrateV2ToV3` + `v1` | ~180 |
| `test/core/database/v4_migration_test.dart` *(new dedicated migration suite avoiding >660 line bloat in `app_database_migration_test.dart`)* | **New** — Populated `v3 -> v4` (`archived_local_date == NULL` default, invalid date `CHECK` rejection), `v1 -> v4` / `v2 -> v4` upgrades, & forced mid-migration rollback leaving `v3` intact *(plus update 2 existing assertions in `app_database_migration_test.dart` from `user_version == 3` to `4`)* | ~240 |
| `test/features/habits/domain/usecases/habit_pause_resume_test.dart` | Pause, Resume, task cancel/recreate, no backfill, interval continuity, backward TZ clamp, same-day pause/resume, `idempotent` mode | ~300 |
| `test/features/habits/domain/usecases/habit_archive_unarchive_test.dart` | Archive active & paused (`archivedLocalDate` set + clamped pause close), idempotent archive preserves original `archivedLocalDate`, TZ changes post-archive never rewrite `archivedLocalDate`, `UnarchiveHabit` clears `archivedLocalDate` atomically without synthetic pause (`[F-3]`), `archived -> active` blocked, `unarchive -> resume`, completed history preserved | ~285 |
| `test/features/habits/domain/usecases/habit_lifecycle_concurrency_rollback_test.dart` | Cross-feature tx rollback on failed Archive/Pause sync, `Future.wait` concurrent `[synchronizeWindow(), pauseHabit, resumeHabit, archiveHabit, rollover]` zero deadlock (`[F-1]`), concurrent double-pause / conflict races | ~280 |
| `test/features/daily_accountability/domain/usecases/rollover_pause_archive_exclusion_test.dart` | `P2-2` (`F-2`/`F-4`): `< archivedLocalDate => missed`, `>= archivedLocalDate => softCancel` across UTC-12/UTC+14/DST, `archivedLocalDate == null => softCancel`, paused & deleted `softCancel`, pre-pause misses kept `missed`, `>200` soft-cancelled batch 1 + genuine batch 2, `markTaskMissed` in-tx guard, `AppSyncController` | ~290 |

---

## 14. Required Verification Tests Mapped to Audit Findings

| Audit ID | Required Verification Scenarios |
| --- | --- |
| **`F-1`** | `Future.wait([coordinator.synchronizeWindow(), pauseHabit(...), resumeHabit(...), rolloverMissed.rolloverOverdueTasks()])` on `NativeDatabase.memory()` finishes without deadlock/timeout; failing sync inside tx rolls back `habits` (`status`, `archivedLocalDate`) + `habit_pause_history`. |
| **`F-2` (`v4`)** | Genuine `v3 -> v4` upgrade preserves rows with `archivedLocalDate == null`, `v1 -> v4` & `v2 -> v4` pass, rollback leaves `v3` clean; existing `rollover_missed_tasks_test.dart` orphan fixture (`'hab-1'`) passes unchanged; `< archivedLocalDate` marks `missed`, `>= archivedLocalDate` & `archivedLocalDate == null` soft-cancel; TZ changes after archive do not alter `archivedLocalDate`; repeated idempotent archive keeps original `archivedLocalDate`. |
| **`F-3`** | `active -> archive -> unarchive (paused, 0 synthetic pause rows) -> resume (active)` succeeds; `paused -> archive -> unarchive -> archive -> unarchive -> resume` succeeds. |
| **`F-4`** | `205` paused-window overdue Habit tasks in batch 1 + `5` active-day overdue tasks in batch 2 complete in **one** `rolloverOverdueTasks()` pass (`softCancelledCount == 205`, `markedMissedCount == 5`); `markTaskMissed` refuses to mark paused-window task `missed`. |
| **`F-5`** | Verify returned `HabitLifecycleResult` accurately counts `cancelledTaskCount` on Pause/Archive/Unarchive and `generatedTaskCount` on Resume. |
| **`F-6`** | Verify existing `habit_recurrence_evaluator_test.dart` continues passing untouched (`containsDate` parity preserved). |

---

## 15. Risks, Dependencies, Exclusions & Acceptance Criteria

- **Explicit Exclusions:** No Flutter UI (`Phase 5.5+`), no Habit CRUD UI (`CreateHabit`/`EditHabit`/`DeleteHabit`), no Notification Engine (`HabitReminderPort` deferred), no AI/cloud sync, no changes to `HabitPauseRecord.containsDate` (`P2-3`) or `HistoricalCorrectionPolicy` (`P2-1`). *(Database schema bumps cleanly once to `v4` strictly for `habits.archived_local_date`; no unrelated table changes.)*
- **Acceptance Criteria:**
  1. `AppDatabase.schemaVersion == 4`, `habits.archived_local_date` added cleanly (`_migrateV3ToV4`), `v3 -> v4`, `v1 -> v4`, `v2 -> v4`, and rollback migration tests pass on genuine SQLite snapshots.
  2. `PauseHabit`, `ResumeHabit`, `ArchiveHabit`, and `UnarchiveHabit` pass all lifecycle, `archivedLocalDate` persistence/clearing/preservation, TZ/DST, rollback, and concurrency tests against `NativeDatabase.memory()`.
  3. Single-entry outer `_serialized -> _db.transaction -> unserialized sync` lock ordering enforced with zero deadlocks.
  4. Exact `v4` rollover discrimination (`< archivedLocalDate => missed`, `>= archivedLocalDate => softCancel`, `archivedLocalDate == null => softCancel`) + all `F-1`..`F-5` & `F-7` verification tests pass without regressing existing `rollover_missed_tasks_test.dart` or `habit_recurrence_evaluator_test.dart`.
  5. Every modified and new production/test file (excluding Drift generated `.g.dart` files and pre-existing `app_database_migration_test.dart`) stays `<= 400` lines (target `< 350`).
  6. Zero new package dependencies, `dart format --output=none --set-exit-if-changed .`, `flutter analyze --no-pub`, and `flutter test --timeout 30s --no-pub` pass cleanly (`> 115` tests, `0` skipped/failed).

---

## 16. Revision History & Independent Audit Mapping (`docs/21`, `docs/22`)

| Revision | Date | Source Audit | Summary of Changes Applied |
| --- | --- | --- | --- |
| **Rev 1** | Phase 5.4 Discovery | — | Initial architecture blueprint (`docs/20-phase5-4-habit-lifecycle-architecture-blueprint.md`). |
| **Rev 2** | Phase 5.4.1 Correction | `docs/21-phase5-4-architecture-independent-review.md` (`APPROVED WITH CONDITIONS`) | Resolved `F-1` (`_serialized -> _db.transaction -> unserialized sync`), `F-3` (`UnarchiveHabit` + `ResumeHabit` contract), `F-4` (`markedMissed + softCancelled` loop check), `F-5` (`HabitScheduleSyncPort` contracts), `F-6` (`containsDate` parity kept unchanged), `F-7` (`CoordinatorSourceLoader` extraction), and `F-8` (optional `deletedAt.isNull()` guard). |
| **Rev 3** | Phase 5.4.2 F-2 Evaluation | `docs/22-phase5-4-final-architecture-signoff.md` (`APPROVED WITH CONDITIONS` on `F-2`) | Removed `utcArchiveDate.addDays(1)`, locked `ArchiveHabit` atomic cancellation, evaluated `v3` safe-soft-cancel trade-off vs. `v4` `archived_local_date`. |
| **Rev 4** | Phase 5.4.3 Schema `v4` Approval | Product/Architecture Decision (`v4` Approved) | **Adopted exact schema `v4` (`habits.archived_local_date TEXT NULL`):** Added Batch 0 (`habits_table.dart`, `app_database.dart` `schemaVersion => 4`, `_migrateV3ToV4`, `Habit.archivedLocalDate`, mapper/validator updates), updated `ArchiveHabit` (`archivedLocalDate = today`, idempotent preservation) & `UnarchiveHabit` (atomic clear + strict `status == archived` guard), updated `RolloverSourceEligibilityPort` (`< archivedLocalDate => missed`, `>= archivedLocalDate => softCancel`, `NULL => softCancel`), and added `v3_schema_snapshot.dart` + `v4_migration_test.dart` (`§5`, `§7`, `§11`, `§13`, `§14`, `§15`). |
