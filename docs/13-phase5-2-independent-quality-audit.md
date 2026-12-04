# Phase 5.2 — Independent Quality Audit
## Daily Task Generation & Scheduling Engine

**Audit Role:** Independent Senior Flutter/Dart Architect & QA Auditor  
**Audit Mode:** Strictly read-only (zero source, schema, dependency, or test files modified)  
**Target Documents Verified:** `README.md`, `docs/08`–`docs/12`, plus actual `lib/` and `test/` implementations  

---

## 1. Executive Verdict

**Verdict: APPROVED WITH CONDITIONS**

Phase 5.2 delivers a well-modularized, schema-safe (`v3`), deterministic scheduling and task generation engine that passes `dart format .`, `flutter analyze --no-pub` (`0` issues), and `flutter test --timeout 30s --no-pub` (`98/98` tests). Resolution and Habit domains remain decoupled, flexible weekly targets do not fabricate daily tasks, `DailyScheduleSyncPort` replaces `_NoopDailyScheduleSyncPort` cleanly without circular provider imports, and no **P0** data-loss or security issues were found.

However, independent source inspection identified **three P1 issues** (split SQLite transactions between cancellation and batch upsert, two mid-week / date-filtering edge-case bugs in `FlexibleWeeklyProgressGenerator`, and unguarded async exceptions on app startup/resume) alongside **P2** query/write-churn inefficiencies and missing test scenarios. These P1 conditions should be resolved before Phase 5.3 builds live `ActivityLog` execution workflows on top of generated tasks.

---

## 2. Verified Implementation Claims

Confirmed directly against repository source and test outputs:
- **Database Schema (`v3`) Unchanged:** No schema migration was introduced (`AppDatabase.schemaVersion == 3`); existing `uq_daily_task_source_slot`, `idx_daily_tasks_date_status`, `idx_daily_tasks_source_date`, and `uq_activity_log_current_task` indexes support Phase 5.2 cleanly.
- **Resolution Recurrence & Effective Dates (`resolution_task_generator.dart`):** Correctly handles `daily`, `selectedWeekdays`, fixed `weekly` (`weeklyTargetCount == null`), `customInterval`, `max(startDate, firstActivatedLocalDate)`, `endDate`, closed/open `ResolutionPauseRecord` exclusions (`[pausedLocalDate, resumedLocalDate)`), multi-slot `slotIndex`, and `FlexibleWeekly` exclusion from `daily_tasks`.
- **Habit Separation (`habit_task_generator.dart`):** Completely independent inside `lib/features/habits/`, zero imports from `features/resolutions/`, respecting `HabitStatus.active`, `startDate`, `HabitRecurrenceEvaluator`, and `HabitPauseRecord`.
- **`DailyScheduleSyncPort` Integration (`drift_daily_schedule_sync_adapter.dart`, `resolution_providers.dart`):** `_NoopDailyScheduleSyncPort` was removed cleanly and replaced with `DriftDailyScheduleSyncAdapter` backed by `TaskGenerationCoordinator` and `DailyAccountabilityRepository`.
- **Verification Commands (Observed Directly):**
  - `dart format .` -> `Formatted 132 files (0 changed) in 1.66 seconds.` (exit `0`)
  - `flutter analyze --no-pub` -> `No issues found! (ran in 5.4s)` (exit `0`)
  - `flutter test --timeout 30s --no-pub` -> `00:32 +98: All tests passed!` (`98` passed, `0` failed, `0` skipped; exit `0`)

---

## 3. Critical Bugs (`P0`)

None identified. Soft-deletion (`deleted_at = nowUtcMillis`) preserves `ActivityLog` audit history during reconciliation, resolved tasks (`completed`, `partiallyCompleted`, `intentionallySkipped`, `missed`) are never reset or deleted by `ensureTasksIdempotently` or `FutureTaskReconciler`, and SQLite partial unique indexes enforce task slot uniqueness.

---

## 4. High-Priority Issues (`P1 — Must Fix Before Phase 5.3`)

### [P1-1] Non-atomic split transactions across reconciliation and replacement generation
- **Affected Files & Methods:**
  - `lib/features/daily_accountability/domain/services/task_generation_coordinator.dart`: `synchronizeWindow` (lines 129, 171), `syncResolution` (lines 222–234), `syncHabit` (lines 285–296)
  - `lib/features/daily_accountability/domain/services/future_task_reconciler.dart`: `reconcileSource`
  - `lib/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart`
- **Reproduction Scenario:** Trigger `synchronizeWindow()` or `syncResolution()` when a schedule changes from `daily` to `selectedWeekdays` (or edits metadata) and a subsequent row in `expectedTasks` fails a SQLite constraint or disk write inside `ensureTasksIdempotently`. Because `reconcileSource` committed `cancelUnfinishedTasksByIds` in its own transaction before `ensureTasksIdempotently` starts its separate transaction, the old tasks remain soft-cancelled while replacement tasks are missing.
- **Recommended Correction:** Expose a single transactional repository method (e.g., `reconcileAndEnsureTasks(...)` or `runInTransaction(...)`) so obsolete future cancellations and replacement upserts commit or roll back atomically inside one SQLite transaction.

### [P1-2] `FlexibleWeeklyProgressGenerator` counts non-flexible / pre-activation logs and keeps stale flexible buckets on mid-week switch
- **Affected File & Methods:**
  - `lib/features/daily_accountability/domain/services/flexible_weekly_progress_generator.dart`: `buildForResolutions` (lines 68–85) and `_resolveFlexibleScheduleForWeek` (lines 99–125)
- **Reproduction Scenarios:**
  1. *Pre-activation / pre-switch log leakage:* A Resolution runs `daily` on Monday (`2026-06-15`), logs a `completed` `ActivityLog` on Monday, and is edited on Thursday (`2026-06-18`) to `flexible weekly (3/week)` (`effectiveFrom: 2026-06-18`). `buildForResolutions` queries `[weekMonday, weekSunday]` unconditionally (lines 71–74) instead of unpaused dates covered by the flexible schedule, counting Monday's `daily` completion toward Thursday's flexible weekly target (`1/3`).
  2. *Duplicate mode on mid-week switch from flexible -> daily:* A Resolution is flexible `3/week` on Monday–Wednesday and edited to fixed `daily` on Thursday (`effectiveFrom: 2026-06-18`). In `_resolveFlexibleScheduleForWeek` (lines 115–120), `resolved` is set for Monday–Wednesday and never cleared when Thursday–Sunday's latest effective schedule is `daily`, causing `TaskGenerationCoordinator` to emit BOTH daily tasks for Thu–Sun AND a `0/3` flexible weekly bucket for that exact week.
- **Recommended Correction:** Only emit a flexible bucket for a week when the Resolution's latest effective unpaused schedule in that week slice is still flexible (`weeklyTargetCount != null`)—or track distinct flexible-eligible dates—and filter counted `ActivityLog`s exclusively to non-paused dates within that flexible effective range `[max(effectiveStart, schedule.effectiveFrom), min(effectiveEnd, schedule.effectiveTo ?? effectiveEnd)]`.

### [P1-3] Unguarded async errors on app startup and lifecycle resume synchronization
- **Affected Files & Methods:**
  - `lib/app/app.dart`: `_ResolutionAssistantAppState._handleResume` (lines 24–27) and `build` (`ref.watch(dailyScheduleSyncStartupProvider)`, line 41)
  - `lib/features/resolutions/presentation/providers/resolution_providers.dart`: `dailyScheduleSyncStartupProvider` (lines 150–155)
- **Reproduction Scenario:** If `synchronizeWindow()` throws inside `_handleResume` (an `AppLifecycleListener.onResume` callback that is neither `await`ed nor wrapped in `try/catch`), Flutter raises an unhandled asynchronous zone exception; similarly, if `dailyScheduleSyncStartupProvider` errors once at launch, `FutureProvider` caches `AsyncError` permanently for the session without recovery on resume or error handling.
- **Recommended Correction:** Guard `_handleResume()` and startup sync cleanly with explicit `try/catch` + privacy-safe failure handling (`AsyncError` or safe state reporting without logging user data), and avoid running full DB write cycles on rapid resumes unless date, timezone, or source dirty-state actually changed.

---

## 5. Medium / Low-Priority Issues (`P2` / `P3`)

### [P2-1] N+1 query bottleneck in `DriftDailyScheduleSyncAdapter.getActivityHistory`
- **Affected File & Method:** `lib/features/daily_accountability/data/adapters/drift_daily_schedule_sync_adapter.dart` (`getActivityHistory`, lines 80–88)
- **Reproduction Scenario:** Opening `ResolutionDetailScreen` (`resolutionDetailProvider`) for a resolution with up to `500` historical logs executes up to `500` sequential `SELECT` queries (`_dailyRepository.getTaskById(log.dailyTaskId)` inside a `for` loop).
- **Recommended Correction:** Batch-load tasks once with `_dailyRepository.getTasksForSourceInRange(...)` for `[boundedStart, boundedEnd]` and index by `task.id` in memory.

### [P2-2] No-op syncs perform redundant SQLite `UPDATE`s and report inaccurate `updatedCount`/`unchangedCount`
- **Affected File & Method:** `lib/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart` (`_upsertTaskBySourceKeyInTx`, lines 80–97), plus `lib/app/app.dart` (`_handleResume`)
- **Reproduction Scenario:** Calling `coordinator.synchronizeWindow()` twice in a row with unchanged `not_started` Habit tasks executes SQLite `UPDATE` writes on every unfinished row and reports `updatedCount == N, unchangedCount == 0` instead of `updatedCount == 0, unchangedCount == N`. Combined with `_handleResume` invoking `synchronizeWindow()` on every resume, every background/foreground toggle rewrites all future unfinished rows.
- **Recommended Correction:** Compare snapshot/schedule fields (`scheduleVersionId`, `titleSnapshot`, `categorySnapshot`, `preferredTimeMinutes`, `expectedDurationMinutes`, `plannedQuantity`, `quantityUnit`, `timezone`) in `_upsertTaskBySourceKeyInTx` and skip the SQLite `UPDATE` (`unchanged` / `updated: false`) when all fields match, and gate resume syncs on date/timezone/change checks.

### [P2-3] `HabitPauseRecord.containsDate` returns `false` for open pauses past `today`
- **Affected File & Method:** `lib/features/habits/domain/entities/habit_pause_record.dart` (`containsDate`, lines 27–33)
- **Reproduction Scenario:** Currently harmless because `HabitRecurrenceEvaluator` exits early when `habit.status != HabitStatus.active`. However, if an open pause record (`resumedLocalDate == null`) ever exists alongside an inconsistent `HabitStatus.active`, `HabitTaskGenerator` would skip `today` (`date <= today` returns `true`) but still generate `today + 1 .. today + 13`.
- **Recommended Correction:** Document this precondition explicitly or consider open pauses (`resumedLocalDate == null`) paused for any `date >= pausedLocalDate` when evaluating future recurrence horizons.

### [P3-1] Sequential `2N` queries in `_loadActiveResolutionSources`
- **Affected File & Method:** `lib/features/daily_accountability/domain/services/task_generation_coordinator.dart` (`_loadActiveResolutionSources`, lines 364–379)
- **Reproduction Scenario:** Each active Resolution executes separate `getSchedules` and `getPauseHistory` queries instead of bulk `WHERE resolution_id IN (...)` queries (unlike `HabitRepository.getPauseHistoryForHabits`).
- **Recommended Correction:** Defer safely unless active Resolution counts per user exceed typical personal usage (~20+ active resolutions), then add batch `getSchedulesForResolutions` / `getPauseHistoryForResolutions`.

### [P3-2] `TaskGenerationCoordinator` near 400-line modularity threshold (`399` lines)
- **Affected File:** `lib/features/daily_accountability/domain/services/task_generation_coordinator.dart` (`399` lines)
- **Reproduction Scenario:** File sits 1 line below the 400-line review threshold; Phase 5.3 additions would push it over 400.
- **Recommended Correction:** Keep Phase 5.3 ActivityLog workflows in separate UseCase classes (`CompleteTask`, `SkipTask`, `LogPartialTask`, `UndoOrCorrectTask`) rather than expanding `TaskGenerationCoordinator`.

---

## 6. Missing Test Scenarios

1. **Mid-week switch between `daily` and `flexible weekly`** (specifically `flexible -> daily` exposing `P1-2` dual-emission and `daily -> flexible` exposing Monday completion leakage).
2. **`EditResolution` with future-dated `scheduleEffectiveFrom > today`** verified end-to-end through `EditResolution` -> `DriftDailyScheduleSyncAdapter` -> `TaskGenerationCoordinator`.
3. **Mid-generation failure rollback (`P1-1`)** verifying reconciliation + upsert atomicity when batch persistence throws.
4. **`ResolutionAssistantApp` resume lifecycle test** verifying `AppLifecycleState.resumed` safely handles refresh & sync errors without uncaught async exceptions.
5. **No-op idempotency metric check (`P2-2`)**: verifying `unchangedCount > 0` and `updatedCount == 0` on repeated no-op synchronization of `not_started` tasks.
6. **Direct coordinator tests** for `TaskGenerationCoordinator.syncResolution` / `syncHabit` standalone calls, month/leap-day horizons (`2024-02-20..2024-03-04`), and multi-slot persistence end-to-end through `TaskGenerationCoordinator`.

---

## 7. Architecture Assessment

- **Layering & Feature Boundaries:** Clean. Domain services (`ResolutionTaskGenerator`, `HabitTaskGenerator`, `FlexibleWeeklyProgressGenerator`, `FutureTaskReconciler`, `TaskGenerationCoordinator`) have zero Flutter UI or Drift table dependencies. `features/habits/` has zero imports from `features/resolutions/`. All database access stays behind repository contracts.
- **Provider Graph:** Clean one-way DAG (`daily_accountability_providers.dart` + `habit_providers.dart` -> `resolution_providers.dart`), zero circular file imports.
- **Modularity:** All 8 new `lib/` files from Phase 5.2 sit between `45` and `399` lines (`task_generation_coordinator.dart` at `399`, `resolution_providers.dart` at `313`, others `<= 143`).

---

## 8. Data Integrity Assessment

- Task uniqueness on `(source_type, source_id, local_date, slot_index)` holds via `uq_daily_task_source_slot`.
- Reconciled unfinished tasks use `deleted_at = nowUtcMillis` soft-deletion, preventing `ON DELETE CASCADE` destruction of historical `ActivityLog` rows.
- Completed/partial/skipped/missed tasks are protected from overwrite/cancellation.
- Main data-integrity condition remaining: unifying `reconcileSource` + `ensureTasksIdempotently` into a single SQLite transaction (**P1-1**) and tightening `FlexibleWeeklyProgressGenerator` week-slice scoping (**P1-2**).

---

## 9. Timezone Assessment

- IANA zone resolution (`FlutterTimezoneService` -> `TimezoneResolutionResult`), UTC fallback isolation in `SystemAppClock.todayLocal()`, pre-`runApp` resolution in `main.dart`, and `AppTimezoneCoordinator` single-flight deduplication are structurally sound.
- Rolling horizon date advancement uses pure UTC-midnight `LocalDate.addDays`, immune to 23h/25h DST duration skew.
- Cross-timezone travel limitation (preserving already-logged future local dates intact when traveling westward across midnight) is accurately documented in `docs/12`.

---

## 10. Android Runtime Verification Limitations

**NOT VERIFIED on physical Android device or Android emulator.** This Windows workstation has no local Android SDK/emulator installed. Native Kotlin/Java `MethodChannel('flutter_timezone')` execution, real Android OS timezone change broadcasts / resume timing, and on-device SQLite performance remain unverified outside mocked Windows tests.

---

## 11. Required Fixes Before Phase 5.3

1. **Fix P1-1:** Make reconciliation (`cancelUnfinishedTasksByIds`) + replacement persistence (`ensureTasksIdempotently`) execute inside a single atomic SQLite transaction (and add a rollback test).
2. **Fix P1-2:** Fix `FlexibleWeeklyProgressGenerator` so mid-week switches from flexible -> fixed daily do not retain stale weekly buckets alongside daily tasks, and filter counted `ActivityLog`s strictly to non-paused dates covered by the flexible schedule.
3. **Fix P1-3:** Catch/handle async exceptions safely in `AppLifecycleListener` (`_handleResume`) and startup sync initialization.

---

## 12. Optional Improvements That Can Wait

- **P2-1:** Eliminate the N+1 `getTaskById` loop in `DriftDailyScheduleSyncAdapter.getActivityHistory` using `getTasksForSourceInRange`.
- **P2-2:** Skip no-op SQLite `UPDATE`s in `_upsertTaskBySourceKeyInTx` when snapshot fields are unchanged so `unchangedCount` reports accurately, and add staleness throttling on `_handleResume`.
- **P2-3:** Guard `HabitPauseRecord.containsDate` for open pauses past `today` as defense-in-depth.
- **P3-1 / P3-2:** Batch-load Resolution schedules/pauses in `_loadActiveResolutionSources` and add missing edge-case tests listed in Section 6.

---

## 13. Final Readiness Verdict

**APPROVED WITH CONDITIONS**

Phase 5.2's core scheduling architecture, idempotent task identity, Habit/Resolution separation, and `DailyScheduleSyncPort` integration are sound (`98/98` tests passing, `0` analyzer issues). Proceed to Phase 5.3 **only after** resolving the three **P1** items (`P1-1` atomic reconcile+upsert transaction, `P1-2` flexible weekly mid-week scoping, and `P1-3` guarded resume/startup error handling) and ideally addressing **P2-1** / **P2-2** before live `ActivityLog` workflows begin writing high-frequency execution history.
