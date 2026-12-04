# Phase 5.4 — Independent Architecture Validation
## Habit Lifecycle Management (`docs/20-phase5-4-habit-lifecycle-architecture-blueprint.md`)

**Audit Role:** Senior Flutter/Dart Architect & Independent Code Auditor  
**Audit Mode:** Strictly read-only inspection (zero edits to production code, tests, dependencies, schemas, or existing docs)  
**Primary Subject:** `docs/20-phase5-4-habit-lifecycle-architecture-blueprint.md`  
**Verified Prerequisites:** `docs/19-phase5-3-formal-closure.md` (`CLOSED WITH CONDITIONS`, `115/115` tests, `0` analyzer issues, `schemaVersion => 3`), `docs/03-technical-and-domain-spec.md`, `docs/08-daily-accountability-architecture.md`, `docs/13`–`docs/18`  
**Final Verdict:** **`APPROVED WITH CONDITIONS`**

---

## 1. Executive Summary

Independent source-level validation confirms that Phase 5.4 (**Habit Lifecycle Management**) can execute cleanly on **database schema `v3` with zero migrations**, reusing the existing `habits` and `habit_pause_history` tables, `uq_habit_open_pause` partial unique index, `HabitLifecyclePolicy`, `HabitValidator`, `HabitTaskGenerator`, and Drift's single-database transaction zone (`AppDatabase`). The blueprint's core architectural direction — feature isolation via `HabitScheduleSyncPort` and `RolloverSourceEligibilityPort`, atomic single-transaction Habit + `DailyTask` commits, backward-timezone pause clamping, and two-layer defense-in-depth for Phase 5.3 Finding **`P2-2`** — is fundamentally sound.

However, cross-checking every claim against the actual source code revealed **3 P1 Confirmed Defects / Design Gaps**, **5 P2 Design Gaps / Scope Issues**, and **2 Assumptions / Optional Improvements** that would cause deterministic runtime failure, silent data misclassifications, or existing-test regressions if implemented literally from `docs/20`:

1. **P1 Confirmed Defect — Deterministic `_serialized` Self-Deadlock:** `TaskGenerationCoordinator._serialized` (`task_generation_coordinator.dart:64-76`) is a non-reentrant FIFO `Completer` chain. `docs/20` puts both `runSerializedMutation` and `syncHabitFromDate` / `cancelFutureTasks` on `HabitScheduleSyncPort` and delegates both to serialized coordinator methods, creating a guaranteed self-deadlock when called nested.
2. **P1 Confirmed Defect — Impossible Historical IANA Timestamp Conversion & Orphan Fixture Regression (`P2-2`):** `docs/20` §7 assumes `AppTimezoneCoordinator` / UTC conversion can project `habit.archivedAtUtcMillis` into `habit.timezone` to compute `archivedLocalDate(habit)`, but no `timezone`/tzdb package or historical zone-conversion helper exists in `pubspec.yaml` or `core/utils/`. In addition, `docs/20` §7 rules *"missing/deleted habit => softCancel"*, which breaks existing Phase 5.3.1 test `rollover_missed_tasks_test.dart:57-63, 110-113` (where `past-habit-overdue` has `sourceId: 'hab-1'` with no row in `habits`).
3. **P1 Design Gap — Self-Contradictory `UnarchiveHabit` / `ResumeHabit` Pause-Record Spec:** `docs/20` §5.4 simultaneously states `UnarchiveHabit` creates no open pause record (`line 134`) and also recommends creating one (`line 140`), while existing `DriftHabitRepository.applyResume` requires a non-null `closedPause`. Left unresolved, `UnarchiveHabit -> ResumeHabit` would either fail identically to the latent `UnarchiveResolution -> ResumeResolution` bug (`resume_resolution.dart:64-69`) or inject inconsistent pause records.

Implementing Phase 5.4 is **approved subject to resolving all P1 conditions and P2 contracts listed below prior to or as the first step of implementation**.

---

## 2. Verified Architecture Facts

Checked directly against actual code (not inferred from earlier reports):

1. **Schema `v3` Tables & Constraints (`lib/core/database/app_database.dart`, `habits_table.dart`, `habit_pause_history_table.dart`):**
   - `AppDatabase.schemaVersion` is `3` with `PRAGMA foreign_keys = ON;` enabled in `beforeOpen`.
   - `habits` checks `status IN ('active', 'paused', 'archived')` and `pre_archive_status IS NULL OR pre_archive_status IN ('active', 'paused')`, plus soft-delete column `deleted_at` and partial index `idx_habits_status ON habits(status, created_at) WHERE deleted_at IS NULL`.
   - `habit_pause_history` enforces `FOREIGN KEY (habit_id) REFERENCES habits(id) ON DELETE CASCADE`, paired nullability of `resumed_at` & `resumed_local_date`, `resumed_at >= paused_at`, `resumed_local_date >= paused_local_date`, and unique open-pause partial index `uq_habit_open_pause ON habit_pause_history(habit_id) WHERE resumed_at IS NULL`.
2. **`Habit.copyWith` Null-Clearing Support (`lib/features/habits/domain/entities/habit.dart:123-195`):**
   - Uses `_habitSentinel` for nullable fields including `preArchiveStatus` and `archivedAtUtcMillis`, allowing `UnarchiveHabit` to clear both cleanly to `null`.
3. **Existing Habits Domain Policies & Data Layer (`lib/features/habits/`):**
   - `HabitLifecyclePolicy` (`habit_lifecycle_policy.dart:6-30`) already allows `active -> paused | archived`, `paused -> active | archived`, `archived -> paused` and rejects self-transitions and `archived -> active`.
   - `HabitValidator` (`habit_validator.dart:6-91`) validates `preArchiveStatus != archived`, paired resume nullability, and `resumed >= paused` timestamps/dates.
   - `HabitRepository` (`habit_repository.dart`) & `DriftHabitRepository` (`drift_habit_repository.dart`) already implement `applyPause`, `applyResume`, `updateStatus`, `getOpenPause`, `getPauseHistory`, `getPauseHistoryForHabits`, `getByStatuses`, `getActiveHabits`, and `getHabitById`. **No `runInTransaction` exists on `HabitRepository` yet**, and **`lib/features/habits/domain/usecases/` does not exist yet**.
4. **Drift Transaction Zone Propagation (`drift-2.34.4/.../connection_user.dart:98-106, 488-520`):**
   - Verified directly in `connection_user.dart`: inside `_db.transaction(...)`, `resolvedEngine` resolves `Zone.current[_zoneRootUserKey]` when `fromZone.attachedDatabase == attachedDatabase`. Calling inner `_db.transaction(...)` across repositories backed by singleton `appDatabaseProvider` enters nested SQLite `SAVEPOINT`s (when `supportsNestedTransactions` holds, e.g. `NativeDatabase`) or reuses the outer transaction zone — rolling back all cross-feature writes if any step throws.
5. **Existing Coordinator State (`task_generation_coordinator.dart`):**
   - `TaskGenerationCoordinator` is **`406` lines** (already slightly over the 400-line guideline).
   - `syncHabit` (`lines 268-337`) already handles `habit.status != HabitStatus.active` by cancelling unfinished tasks `>= window.fromDate` (`today`) and handles `active` habits by generating `[today, today + horizonDays - 1]` while excluding closed/open `HabitPauseRecord` windows via `HabitTaskGenerator`.
   - Habits have zero `FlexibleWeeklyProgress` involvement (`syncHabit` returns `weeklyItems: const []`).
6. **Existing Rollover Implementation (`rollover_missed_tasks.dart`, `rollover_missed_tasks_test.dart`):**
   - `RolloverMissedTasks.rolloverOverdueTasks()` runs in `AppSyncController._executeSync` strictly *before* `TaskGenerationCoordinator.synchronizeWindow()`.
   - Loop pagination exits when `transitionedInBatch == 0 || overdueBatch.length < _batchLimit` (`rollover_missed_tasks.dart:63`).
   - `rollover_missed_tasks_test.dart:57-63, 110-113` asserts that an overdue task (`sourceType: habit, sourceId: 'hab-1'`) **without** a row in `habits` table transitions to `DailyTaskStatus.missed`.

---

## 3. Detailed Findings (Classified by Type & Risk Severity)

### `[F-1]` Self-Deadlock in `_serialized` Lock Re-Entry Design
- **Classification:** `Confirmed defect`
- **Risk Severity:** **`P1` — High (Runtime Deadlock Blocker)**
- **Blueprint Location:** `docs/20` §9 (`lines 211-214`), §12 (`lines 255-258`), §13 (`lines 296-297`)
- **Verified Code Location:** `lib/features/daily_accountability/domain/services/task_generation_coordinator.dart:64-76, 268-272`
- **Evidence:** `TaskGenerationCoordinator._serialized` chains futures sequentially on `_serialQueue = _serialQueue.then(...)`. `docs/20` §12 defines `HabitScheduleSyncPort.runSerializedMutation` (acquiring `_serialized` outer) **and** `HabitScheduleSyncPort.cancelFutureTasks` / `syncHabitFromDate`, while §13 routes both through `TaskGenerationCoordinator`. Because `TaskGenerationCoordinator.syncHabit` and `cancelResolutionFutureTasks` wrap their bodies in `_serialized(...)`, calling them from inside `runSerializedMutation` queues an inner future behind the outer future -> **100% deterministic self-deadlock**.
- **Required Fix Before Implementation:** Keep `_serialized` strictly non-reentrant and **single-entry**:
  - `HabitScheduleSyncAdapter` (implementing `HabitScheduleSyncPort`) runs `_coordinator.runSerialized((txContext) => ...)` **once** at the outer mutation boundary, passing or calling **internal un-serialized** coordinator methods (`cancelHabitFutureTasksInCurrentZone`, `syncHabitFromDateInCurrentZone`) that do NOT call `_serialized(...)`.
  - Document an explicit assertion or package-private naming convention (`syncHabitUnserialized`) so no caller inside `runSerializedMutation` can ever re-enter `_serialized`.

---

### `[F-2]` Non-Existent Historical IANA Conversion Assumed for `archivedLocalDate` & Missing-Habit Rollover Regression
- **Classification:** `Confirmed defect`
- **Risk Severity:** **`P1` — High (Incorrect Data Reclassification & Test Failure)**
- **Blueprint Location:** `docs/20` §7 (`lines 180-182`)
- **Verified Code Location:** `pubspec.yaml` (`lines 30-43`), `lib/core/utils/clock.dart`, `lib/core/utils/timezone_service.dart`, `test/features/daily_accountability/domain/usecases/rollover_missed_tasks_test.dart:57-63, 110-113`
- **Evidence (Two Parts):**
  1. **Timezone Conversion Gap:** `docs/20` asserts `archivedLocalDate(habit)` is *"derived in `habit.timezone` using `AppTimezoneCoordinator` or UTC archive conversion"*. Neither `AppTimezoneCoordinator` nor `SystemAppClock` nor `flutter_timezone` (nor any dependency in `pubspec.yaml`, which has no `timezone`/tzdb library) can convert an arbitrary historical UTC millis `archivedAtUtcMillis` into `habit.timezone`. Using `DateTime.fromMillisecondsSinceEpoch(...).toLocal()` evaluates the **host OS timezone**, silently shifting dates by ±1 day when `hostOS != habit.timezone` or after travel.
  2. **Orphan Test Fixture Regression:** `docs/20` (`line 180`) specifies soft-cancelling overdue tasks whenever *"Source habit is missing/deleted"*. However, `rollover_missed_tasks_test.dart:57-63, 110-113` inserts `past-habit-overdue` (`sourceId: 'hab-1'`) **with empty `habits` table** and expects `DailyTaskStatus.missed`. Treating row-not-found identically to deleted/archived breaks existing verified Phase 5.3.1 tests!
- **Required Fix Before Implementation:**
  - **Missing vs. Soft-Deleted Distinction:** Add `getHabitByIdIncludingDeleted` / batch query returning `(habitRowExists, isDeleted, status, archivedAt, pauseHistory)` cleanly. Only treat a task as cancelled-by-deletion when the source row **exists with `deletedAt != null`** (or explicitly update `rollover_missed_tasks_test.dart` ONLY if the product rule is intentionally changed and approved — safest is preserving backward compatibility for unlinked test fixtures while catching real deleted/paused/archived sources!).
  - **Archived Habits Without `v4` Migration:** Because `habits` table in `schemaVersion => 3` does **not** store `archived_local_date` (unlike `habit_pause_history.paused_local_date`):
    - **Primary Rule (Exact):** `ArchiveHabit` atomically soft-cancels all unfinished tasks `>= today` inside its transaction (Layer 1) and closes any open pause on `today` (so if paused prior to archive, `habit_pause_history` already records `[pausedLocalDate, archivedLocalDate)`). Therefore, active pre-archive missed days (`< archivedLocalDate`) remain genuinely unpaused and correctly roll over to `missed`!
    - **Secondary Guard in `RolloverSourceEligibilityPort` for Archived Habits:** Do **not** invent a fake `habit.timezone` UTC conversion! Instead: (a) soft-cancel any overdue task inside any `HabitPauseRecord`, and (b) for an archived habit's unpaused overdue row (`task.localDate < today`), compare against a conservative bound (`archivedUtcDate` shifted cleanly or rely on Layer 1 `ArchiveHabit` cancellation + only treat `task.localDate >= pausedOrArchivedToday` when no pre-archive uncertainty exists — OR explicitly document that on `v3` without `archived_local_date`, pre-archive active-day tasks rely on `ArchiveHabit`'s atomic Layer 1 cancellation, and only add `archived_local_date` if a `v4` schema migration were approved). Wait — even better: what if `habit.status == HabitStatus.archived` and `habit.archivedAtUtcMillis != null`, and `task.localDate > utcArchiveDate.addDays(1)`? Any task `>= utcDate(archivedAt).addDays(1)` (strictly outside max UTC+14 timezone offset!) is *provably* after archive in EVERY timezone on Earth without misclassifying a pre-archive day (`-1` day)! Documenting that exact UTC+14 math (or relying on Layer 1 + closed pauses without risking false erasure of genuine pre-archive misses) prevents silent ±1 day corruption!

---

### `[F-3]` Self-Contradictory Specification for `UnarchiveHabit` Open-Pause State & Latent `ResumeHabit` Failure
- **Classification:** `Design gap`
- **Risk Severity:** **`P1` — High (Contract Ambiguity / Transition Failure)**
- **Blueprint Location:** `docs/20` §5.4 (`lines 134-140`) & §15 (`line 343`)
- **Verified Code Location:** `lib/features/habits/data/repositories/drift_habit_repository.dart:74-114`, `lib/features/habits/data/datasources/habit_local_datasource.dart:52-74`, `lib/features/resolutions/domain/usecases/unarchive_resolution.dart:36-78`, `lib/features/resolutions/domain/usecases/resume_resolution.dart:64-69`
- **Evidence:** §5.4 bullet 3 specifies restoring `archived -> paused` *"without creating a new open pause record"*, whereas bullet 4 immediately switches to proposing creating an open `HabitPauseRecord`. Inspection of existing Resolution code exposes why this matters: `UnarchiveResolution` restores to `paused` with no pause row, causing `ResumeResolution` to throw `DomainValidationException('Paused resolution has no open pause record to close.')` when subsequently resumed! In Habits, `DriftHabitRepository.applyResume` requires a non-null `closedPause`, whereas `DriftHabitRepository.updateStatus` accepts `closedPause: null`.
- **Required Fix Before Implementation:** Commit to ONE deterministic contract in Phase 5.4:
  - **Recommended Contract:**
    1. `UnarchiveHabit` restores `status = HabitStatus.paused`, clears `preArchiveStatus: null` & `archivedAtUtcMillis: null` via `updateStatus(habit: restored)` **without** creating a fabricated pause row (`archived -> paused` is a restore state, not a new user-initiated pause event, matching `UnarchiveResolution` and `habit_pause_history` factual semantics).
    2. `ResumeHabit` handles **both** cases cleanly: if `openPause = await _repository.getOpenPause(habit.id)` is non-null (standard `PauseHabit -> ResumeHabit` flow), clamp dates and call `_repository.applyResume(habit: updated, closedPause: closedPause)`; if `openPause == null` (standard `ArchiveHabit -> UnarchiveHabit -> ResumeHabit` flow), transition atomically via `_repository.updateStatus(habit: updated)`! Re-archiving (`paused -> archived`) already handles `closedPause: null` cleanly via `updateStatus`.
    3. Both paths verify `unarchive -> resume`, `unarchive -> archive -> unarchive -> resume`, and `pause -> archive -> unarchive -> resume` end-to-end.

---

### `[F-4]` `RolloverMissedTasks` Pagination Loop Exits Early When an Entire 200-Row Batch Is Soft-Cancelled
- **Classification:** `Design gap`
- **Risk Severity:** **`P2` — Medium (Incomplete Rollover Cleanup at >200 Tasks)**
- **Blueprint Location:** `docs/20` §7 (`lines 176-186`)
- **Verified Code Location:** `lib/features/daily_accountability/domain/usecases/rollover_missed_tasks.dart:44-65`
- **Evidence:** `rolloverOverdueTasks()` runs bounded `200`-row batches with `offset: 0` and checks `if (transitionedInBatch == 0 || overdueBatch.length < _batchLimit) break;`. If batch 1 holds `200` paused-window Habit tasks and all `200` are soft-cancelled (so `markedMissed == 0`), incrementing only `missed` leaves `transitionedInBatch == 0`, breaking the loop and leaving tasks `201..N` unprocessed until the next startup/resume sync.
- **Required Fix:** Count `handledInBatch = missedCount + softCancelledCount` (or track whether any rows in the batch were mutated — `markedMissed` OR `softCancelled`) before evaluating the early-exit guard. Ensure `markTaskMissed(taskId)` also consults `RolloverSourceEligibilityPort` so paused/archived overdue tasks cannot be forced into `missed` manually.

---

### `[F-5]` `HabitScheduleSyncPort` & `HabitLifecycleResult` Contract Inconsistencies
- **Classification:** `Design gap`
- **Risk Severity:** **`P2` — Medium (Implementation Interface Mismatch)**
- **Blueprint Location:** `docs/20` §5.1 (`line 99`), §5.2 (`line 115`), §12 (`lines 255-258`), §13 (`line 277`)
- **Evidence:** §5 uses `cancelFutureTasksInTx(..., nowUtcMillis)` and `syncHabitFromTodayInTx(..., nowUtcMillis)`; §12 declares `cancelFutureTasks` and `syncHabitFromDate` returning `Future<void>` without `nowUtcMillis`; §13 defines `HabitLifecycleResult` carrying `cancelledTaskCount` and `generatedTaskCount` (which `Future<void>` cannot return).
- **Required Fix:** Unify the port signature before coding:
  - Require `Future<T> runSerializedMutation<T>(Future<T> Function() action)` returning the UseCase result.
  - Have `cancelFutureTasks` return `Future<int>` (accepting `habitId`, `fromDate`, `nowUtcMillis`).
  - Have `syncHabitFromDate` return `Future<({int cancelledCount, int generatedCount})>` (or `TaskGenerationResult`), ensuring single-clock `nowUtcMillis` consistency across Habit and `DailyTask` rows inside the transaction.

---

### `[F-6]` Unnecessary / Out-of-Scope Mutation of `HabitPauseRecord.containsDate` (`Phase 5.2 P2-3`)
- **Classification:** `Design gap` *(Scope & Parity Risk)*
- **Risk Severity:** **`P2` — Medium (Unneeded Behavioral Divergence)**
- **Blueprint Location:** `docs/20` §6 item 3 (`lines 155-157`) & §13 Batch 1 (`line 282`)
- **Verified Code Location:** `lib/features/habits/domain/entities/habit_pause_record.dart:25-33`, `lib/features/resolutions/domain/entities/resolution_pause_record.dart:44-52`, `lib/features/habits/domain/services/habit_recurrence_evaluator.dart:15-18`, `docs/03-technical-and-domain-spec.md:155`
- **Evidence:** Both `ResolutionPauseRecord` and `HabitPauseRecord` explicitly implement `docs/03` §2.1: open pauses span `[pausedLocalDate, today]` (`date <= today`). Every existing runtime caller is already protected (`HabitRecurrenceEvaluator` exits immediately when `habit.status != active`; `RolloverMissedTasks` only evaluates `localDate < today`). Changing `HabitPauseRecord.containsDate` directly breaks spec parity with `ResolutionPauseRecord` without solving any runtime defect in Phase 5.4.
- **Recommendation (Audit Area 6 Assessment):** **Do NOT alter `HabitPauseRecord.containsDate(date, today: today)` semantics in Phase 5.4.** If defense against corrupt `status == active` + open-pause rows in `HabitTaskGenerator` is desired, check `pause.isCurrentlyPaused && date >= pause.pausedLocalDate` inside a dedicated helper (e.g., `blocksScheduleGenerationOn(LocalDate date)`) or invariant validator without mutating `[pausedLocalDate, today]` semantics.

---

### `[F-7]` `TaskGenerationCoordinator` Over 400 Lines (`406` Lines) & File-Size Discipline
- **Classification:** `Design gap` *(Maintainability)*
- **Risk Severity:** **`P2` — Medium**
- **Blueprint Location:** `docs/20` §13 Batch 3 (`lines 297, 304`)
- **Verified Code Location:** `lib/features/daily_accountability/domain/services/task_generation_coordinator.dart` (`406` lines)
- **Evidence:** Adding `runSerialized` and un-serialized Habit sync methods directly to `task_generation_coordinator.dart` would push an already `406`-line file to `~420+` lines, violating the project's `<= 400` line ceiling (and ideal `< 300` line target).
- **Required Fix:** Extract source loading / Habit coordination helpers (`_loadActiveResolutionSources`, `_buildResult`, or a sibling coordinator delegate) so every modified and new file stays comfortably under `350` lines.

---

### `[F-8]` Soft-Delete Race Guard Missing in `HabitLocalDataSource` (`insertOnConflictUpdate`)
- **Classification:** `Design gap`
- **Risk Severity:** **`P2` — Medium**
- **Verified Code Location:** `lib/features/habits/data/datasources/habit_local_datasource.dart:42-74`
- **Evidence:** `applyPause`, `applyResume`, and `updateStatus` use `_db.into(_db.habits).insertOnConflictUpdate(habit)` rather than `(_db.update(_db.habits)..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(...)` with `updatedRows == 1` verification (unlike Phase 5.3's `ActivityExecutionLocalDataSource:85-93`). While executing inside `runSerializedMutation -> _db.transaction` serializes lifecycle operations after an in-transaction `getHabitById`, adding an explicit non-deleted `UPDATE` check prevents accidental resurrection of soft-deleted habits (`deleted_at IS NOT NULL`) if another path writes `deleted_at`.

---

### `[F-9]` `idempotent` Parameter Consistency & Timezone-Drift Assumptions Across Lifecycle Calls
- **Classification:** `Assumption requiring verification`
- **Risk Severity:** **`P3` — Low**
- **Blueprint Location:** `docs/20` §5.1–5.4 (`optional idempotent: false` default) & §10
- **Evidence:**
  1. Phase 5.2 Resolution UseCases (`PauseResolution`, `ResumeResolution`, `ArchiveResolution`, `UnarchiveResolution`) do not accept `idempotent: true`; self-transitions always throw `InvalidLifecycleTransitionException` per `HabitLifecyclePolicy`. Keeping `idempotent: false` as default preserves policy parity, while offering `idempotent: true` requires tests verifying what `HabitLifecycleResult` returns on no-op (specifically: on `PauseHabit(idempotent: true)` when already `paused`, ensure `cancelledTaskCount` cancels any stray unfinished tasks cleanly without violating `uq_habit_open_pause`, and clarify behavior if a second concurrent pause carries a *different* `reason`).
  2. §10 assumes `AppTimezoneCoordinator` resolved the timezone prior to standalone UseCase calls; in unit tests or direct UI calls prior to resume sync, Habit UseCases rely entirely on `AppClock.todayLocal()`. Also note: unlike `ResumeResolution` (`resume_resolution.dart:117`), `docs/20` does not state whether `ResumeHabit` refreshes `habit.timezone = _clock.currentTimezoneName()` — verify parity decision during implementation.

---

### `[F-10]` In-Transaction Clock Monotonicity Beyond Backward Timezone (`pausedAt` & `DailyTask.updatedAt`)
- **Classification:** `Optional improvement`
- **Risk Severity:** **`P3` — Low**
- **Blueprint Location:** `docs/20` §5.2 (`lines 110-112`)
- **Evidence:** `docs/20` clamps `resumedAtUtcMillis` and `resumedLocalDate` on `ResumeHabit` and `ArchiveHabit` (`closedPause`). Note that `ArchiveHabit` closing an open pause MUST share that exact clamp helper (`HabitLifecycleTxHelper`), and `habit.updatedAtUtcMillis` / `habit.archivedAtUtcMillis` should remain monotonic cleanly (`>= openPause.pausedAtUtcMillis`). Also double-check `DriftDailyScheduleSyncAdapter` and `AppSyncController` integration tests verify real `AppSyncController` + `PauseHabit` interaction cleanly.

---

## 4. Schema / Migration Assessment

**Verdict: Zero schema changes needed (`AppDatabase.schemaVersion` remains `3`)** — with one documented boundary caveat:
- Every table (`habits`, `habit_pause_history`, `daily_tasks`, `activity_logs`), `CHECK` constraint (`status`, `pre_archive_status`, paired resume nullability, monotonic timestamps/dates), cascade FK (`ON DELETE CASCADE`), and partial unique index (`uq_habit_open_pause`, `uq_daily_task_source_slot`, `idx_habits_status`) required for unlimited `Pause -> Resume -> Pause -> Archive -> Unarchive` cycles is already enforced in SQLite `v3`.
- **Limitation of Staying on `v3`:** `habits` does not have an `archived_local_date` column (`habits_table.dart` stores only `archived_at` UTC epoch millis). Combined with the absence of an IANA tzdb converter in `pubspec.yaml`, exact local calendar archive date cannot be reconstructed purely from historical `archivedAt` + `habit.timezone` across all timezones/DST shifts (Finding `[F-2]`). Layer 1 (`ArchiveHabit` atomically soft-cancelling `>= today` inside its transaction) eliminates future/today tasks immediately at archive time so `v3` remains sufficient without migration, provided Layer 2 (`RolloverSourceEligibilityPort`) uses `HabitPauseRecord` intervals and does not invent fragile OS-local conversions.

---

## 5. Transaction & Concurrency Assessment

1. **Cross-Feature Single-Transaction Atomicity:** **Feasible & Architecturally Sound.** Verified in `drift-2.34.4` (`connection_user.dart`) that all repositories sharing singleton `appDatabaseProvider` participate automatically in the active `Transaction` zone opened by `HabitRepository.runInTransaction`. Failures in `DailyTask` cancellation (`cancelUnfinishedFutureTasks`) or forward reconciliation (`reconcileAndPersistTasks`) roll back `habits` and `habit_pause_history` cleanly.
2. **Deadlock Hazard Requiring Correction (`[F-1]`):** `docs/20` MUST ensure `TaskGenerationCoordinator._serialized` is entered **at most once** at the outermost `HabitScheduleSyncPort.runSerializedMutation` boundary, delegating inside the transaction strictly to **un-serialized** internal sync/cancel helpers (`_serialized -> _db.transaction -> unserialized task sync`).
3. **Concurrent Double-Taps & Sync Contention:** With outer `_serialized` + inner `_db.transaction`, concurrent `[PauseHabit, PauseHabit]`, `[PauseHabit, ArchiveHabit]`, and `[ResumeHabit, synchronizeWindow()]` serialize deterministically:
   - `synchronizeWindow()` never reads a pre-commit stale Habit status mid-transition.
   - `uq_habit_open_pause` prevents duplicate open pause rows even under raw SQL contention.

---

## 6. File-by-File Implementation Recommendations

Review of `docs/20` §13 (`Batch 1`–`Batch 5`) against the `<= 400` line ceiling (target `< 300` lines/file):

- **Recommended Revisions to Batch 1–4:**
  1. `habit_pause_record.dart`: Keep existing `containsDate(date, today: today)` (`[pausedLocalDate, today]`) unchanged unless explicitly decoupled into a separate future-aware helper (`[F-6]`).
  2. `habit_local_datasource.dart` (`~120` lines): Implement `runInTransaction` AND replace raw `insertOnConflictUpdate` on `applyPause` / `applyResume` / `updateStatus` with explicit `deletedAt.isNull()` update + `updatedRows == 1` guard (`[F-8]`).
  3. `habit_lifecycle_tx_helper.dart` (`~95` lines), `pause_habit.dart` (`~90` lines), `resume_habit.dart` (`~105` lines), `archive_habit.dart` (`~95` lines), `unarchive_habit.dart` (`~85` lines): Implement unified `HabitScheduleSyncPort` (`Future<int>` / sync count return types, explicit `nowUtcMillis`) (`[F-5]`) and resolved `UnarchiveHabit` + `ResumeHabit(openPause == null)` contract (`[F-3]`).
  4. `task_generation_coordinator.dart`: **Do NOT grow above `406` lines (`[F-7]`)!** Extract source-loading/result helpers or a coordinator delegate so `task_generation_coordinator.dart` drops below `~340` lines, exposing un-serialized internal Habit sync/cancel helpers solely for `DriftHabitScheduleSyncAdapter` (`[F-1]`).
  5. `rollover_missed_tasks.dart` & `rollover_source_eligibility_adapter.dart`: Track total handled count (`missed + softCancelled`) in batch pagination (`[F-4]`), distinguish missing fixture rows from soft-deleted / paused / archived rows (`[F-2]`), and enforce the same eligibility guard inside `markTaskMissed(taskId)`.
  6. Keep `accountability_execution_providers.dart` + new `habit_lifecycle_providers.dart` cleanly inside `lib/app/sync/` (`<= 80` lines each).

- **Recommended Revisions to Batch 5 (Test Suites):**
  - Keep `rollover_missed_tasks_test.dart` below `350` lines (currently `212` lines); either add focused `P2-2` cases cleanly without crossing `350` lines, or split `P2-2` Habit/Resolution rollover exclusion tests into `rollover_pause_archive_exclusion_test.dart` (`~220` lines) alongside `habit_pause_resume_test.dart`, `habit_archive_unarchive_test.dart`, and `habit_lifecycle_concurrency_rollback_test.dart`.

---

## 7. Required Tests & Acceptance Criteria (Updated Post-Audit)

In addition to `docs/20` §14 & §18, Phase 5.4 **must** include and verify:

1. **No-Deadlock Verification (`[F-1]`):** Test executing `Future.wait([coordinator.synchronizeWindow(), pauseHabit(...), resumeHabit(...)])` against real `NativeDatabase.memory()` completes cleanly with deterministic final state and zero deadlock/timeout.
2. **Unarchive -> Archive & Unarchive -> Resume Cycles (`[F-3]`):** Verify `active -> archive -> unarchive (paused) -> resume (active)` AND `paused -> archive -> unarchive (paused) -> archive -> unarchive (paused)` succeed cleanly without missing-pause exceptions (`openPause == null` fallback or explicit agreed contract).
3. **`P2-2` Multi-Batch Soft-Cancellation + Pre-Pause Integrity (`[F-2]`, `[F-4]`):**
   - Existing `rollover_missed_tasks_test.dart` orphan-habit fixture (`'hab-1'`) still passes (`DailyTaskStatus.missed`).
   - `>200` paused-window overdue Habit tasks in batch 1 followed by genuine active-day overdue tasks in batch 2 both resolve completely in one `rolloverOverdueTasks()` call (paused batch soft-cancelled, batch 2 marked `missed`).
   - Genuine overdue task *before* `pausedLocalDate` remains marked `missed` while tasks *inside* `[pausedLocalDate, resumedLocalDate)` or `[pausedLocalDate, today]` are soft-cancelled (`deletedAt != null`, zero `missed` `ActivityLog` written).
   - Direct `markTaskMissed` rejects or avoids marking paused-window tasks `missed`.
   - Timezone-shifted `ArchiveHabit` closing an open pause with `today < pausedLocalDate` clamps monotonically without failing SQLite `CHECK`.
4. **File Size & Quality Gates:** All production and test files `<= 400` lines (targeting `< 350`), `schemaVersion => 3`, zero new dependencies, `dart format --output=none --set-exit-if-changed .`, `flutter analyze --no-pub`, and `flutter test --timeout 30s --no-pub` passing cleanly.

---

## 8. Explicit Exclusions & Scope Recommendations

Confirm retaining all `docs/20` §17 exclusions without scope creep:
- **Exclude** all Flutter UI screens/widgets/routes (Today Screen UI, Habit Forms/Lists — Phase 5.5+).
- **Exclude** Habit CRUD UI workflows unless separately scoped later (`CreateHabit` / `EditHabit` / `DeleteHabit`).
- **Exclude** database migrations (`schemaVersion` remains `3`).
- **Exclude** modifying `HabitPauseRecord.containsDate` (`Phase 5.2 P2-3` `[pausedLocalDate, today]` contract) unless an explicit regression bug is shown (`[F-6]`).
- **Exclude** Notification Engine, AI workflows, Supabase cloud sync, and Resolution `HistoricalCorrectionPolicy` (`P2-1` pending product owner sign-off ahead of Phase 5.5 UI).
- **Note on Android Runtime & Drift `SchemaVerifier`:** Same host limitations as prior phases remain (`NOT VERIFIED` on Windows host without Android emulator/device or aligned `drift_dev`).

---

## 9. Final Verdict

**Verdict:** **`APPROVED WITH CONDITIONS`**

**Reasoning:**
The Phase 5.4 blueprint establishes a schema-safe (`v3`), boundary-compliant, single-transaction Habit lifecycle architecture and directly resolves Phase 5.3 Finding `P2-2`. Implementation is **cleared to proceed ONLY on the condition that implementation resolves the 3 verified P1 blockers and P2 contract gaps** identified in this review:
1. Eliminate `_serialized` self-deadlock by enforcing single-entry outer serialization with un-serialized internal sync/cancel helpers (`[F-1]`).
2. Fix `RolloverSourceEligibilityPort` missing-row handling and remove the unbacked `archivedLocalDate(habit)` historical TZ-conversion claim (`[F-2]`), plus fix `RolloverMissedTasks` batch exit counting (`[F-4]`).
3. Finalize one unambiguous `UnarchiveHabit` / `ResumeHabit` open-pause contract (`[F-3]`) and align `HabitScheduleSyncPort` signatures/return counts (`[F-5]`).
4. Preserve `HabitPauseRecord.containsDate` `[pausedLocalDate, today]` parity unless isolated cleanly (`[F-6]`), keep `TaskGenerationCoordinator` under `400` lines (`[F-7]`), and enforce `deletedAt.isNull()` update checks in `HabitLocalDataSource` (`[F-8]`).

Awaiting explicit user approval before modifying any code for Phase 5.4 implementation.
