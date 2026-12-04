# Phase 5.3 — Independent Quality Audit
## Resolution Assistant | Senior Engineering Review

**Audit Type:** Independent Quality, Data Integrity, Concurrency & Architecture Audit (Audit-Only)  
**Target Phase:** Phase 5.3 — Activity Logging & Task Execution Workflows  
**Auditor Role:** Senior Flutter/Dart Architect, SQLite/Drift Specialist & Reliability Auditor  
**Verification Baseline:** `dart format --output=none --set-exit-if-changed .` (0 changes across 152 files), `flutter analyze --no-pub` (0 issues), `flutter test --timeout 30s --no-pub` (`114/114` passing)  
**Final Verdict:** `APPROVED WITH CONDITIONS`

---

## 1. Executive Summary

Independent code-level inspection of Phase 5.3 confirms that its core persistence and concurrency architecture is fundamentally sound: `DailyTask` state transitions, `ActivityLog` creation/supersession, and Resolution `TargetProgressLogs` / `resolutions.achieved_value` attribution all execute inside **one SQLite/Drift transaction zone** on a shared singleton `AppDatabase` instance (`appDatabaseProvider`). SQLite partial unique indexes (`uq_activity_log_current_task`, `uq_progress_activity_source`, `uq_daily_task_source_slot`), self-referential foreign keys, and `CHECK` constraints enforce key invariants at the database layer rather than relying solely on application checks.

At the same time, adversarial inspection identified **1 confirmed `P1` implementation defect** (`P1-1`: raw unvalidated `actualDurationMinutes` forwarded on `intentionallySkipped` corrections in `CorrectHistoricalActivity`), **4 `P2` findings** (the 30-day vs. 31-day inclusive historical window discrepancy inherited from Phase 5.1 Decision 3, Habit-pause gap during missed-task rollover, optional concurrency lock tokens allowing silent overwrite when omitted by callers, and oversized test files with missing mixed-state rollover/UI-resume assertions), and **1 `P3` cleanup item**.

No existing source files, tests, dependencies, schemas, or earlier reports (`docs/15` or prior audits) were altered during this audit.

---

## 2. Scope and Inspected Files

- **Documentation Inspected:**
  - `docs/01-prd-resolution-management.md`
  - `docs/03-technical-and-domain-spec.md`
  - `docs/08-daily-accountability-architecture.md`
  - `docs/09-phase5-1-implementation-report.md`
  - `docs/11-phase5-1-1-foundation-hardening-report.md`
  - `docs/12-phase5-2-implementation-report.md`
  - `docs/13-phase5-2-independent-quality-audit.md`
  - `docs/14-phase5-2-p1-remediation-report.md`
  - `docs/15-phase5-3-implementation-report.md`
- **Production Code & Schema Inspected:**
  - `lib/core/database/app_database.dart`, `database_provider.dart`, `tables/daily_tasks_table.dart`, `tables/activity_logs_table.dart`, `tables/target_progress_logs_table.dart`
  - `lib/core/utils/local_date.dart`, `clock.dart`, `app_error_mapper.dart`
  - `lib/app/sync/app_sync_controller.dart`, `accountability_execution_providers.dart`
  - `lib/features/daily_accountability/data/datasources/activity_execution_local_datasource.dart`, `daily_accountability_local_datasource.dart`, `data/repositories/drift_daily_accountability_repository.dart`, `data/adapters/drift_daily_schedule_sync_adapter.dart`
  - `lib/features/daily_accountability/domain/entities/activity_log.dart`, `daily_task.dart`, `activity_execution_result.dart`
  - `lib/features/daily_accountability/domain/policies/daily_task_lifecycle_policy.dart`, `historical_correction_policy.dart`, `missed_task_policy.dart`, `activity_execution_validator.dart`
  - `lib/features/daily_accountability/domain/ports/target_attribution_port.dart`
  - `lib/features/daily_accountability/domain/repositories/daily_accountability_repository.dart`
  - `lib/features/daily_accountability/domain/usecases/` (`task_transition_executor.dart`, `complete_daily_task.dart`, `log_partial_daily_task.dart`, `skip_daily_task.dart`, `reverse_daily_task_activity.dart`, `correct_historical_activity.dart`, `rollover_missed_tasks.dart`, `get_task_activity_history.dart`)
  - `lib/features/resolutions/data/adapters/drift_target_attribution_adapter.dart`, `data/datasources/resolution_local_datasource.dart`, `data/repositories/drift_resolution_repository.dart`, `domain/repositories/resolution_repository.dart`, `domain/usecases/record_target_progress.dart`, `presentation/providers/resolution_providers.dart`, `domain/calculators/activity_consistency_calculator.dart`
- **Tests Inspected:**
  - `test/features/daily_accountability/domain/usecases/activity_execution_workflows_test.dart` (`662` lines)
  - `test/features/daily_accountability/domain/usecases/activity_execution_transactions_concurrency_test.dart` (`522` lines)
  - `test/features/daily_accountability/domain/policies/daily_task_lifecycle_policy_test.dart` (`595` lines)
- **Drift Runtime Internals Verified:**
  - `drift-2.34.4/lib/src/runtime/api/connection_user.dart` (`resolvedEngine`, `transaction<T>`)

---

## 3. Transaction Integrity Findings

Traced directly through `TaskTransitionExecutor` -> `DriftDailyAccountabilityRepository.executeTaskTransition` -> `ActivityExecutionLocalDataSource.executeTaskTransition` -> `DriftTargetAttributionAdapter.syncTaskActivityProgress` -> `RecordTargetProgress.syncFromActivity` -> `ResolutionLocalDataSource.syncActivityTargetProgress`:

1. **Transaction Starts Before Reads:** `ActivityExecutionLocalDataSource.executeTaskTransition` opens `_db.transaction(() async { ... })` before reading `dailyTasks` (line 33) or `activityLogs` (line 41). Under Drift/SQLite `NativeDatabase`, concurrent callers serialize on the transaction lock before reading.
2. **Read -> Validate -> Persist Consistency:** `planTransition(snapshot)` runs inside the transaction against the freshly read committed snapshot, rejecting deleted/nonexistent tasks (`deleted_at IS NULL`) and updating `dailyTasks` via `WHERE id = :taskId AND deleted_at IS NULL` with `updatedRows == 1` verification.
3. **Target Attribution Uses the Same Transaction-Bound Executor:** Both `DailyAccountabilityLocalDataSource` and `ResolutionLocalDataSource` depend on the singleton `appDatabaseProvider` (`AppDatabase`). Inspection of `drift-2.34.4/lib/src/runtime/api/connection_user.dart` (`resolvedEngine`, lines 98–106) confirms that inside `_db.transaction(...)`, `Zone.current[_zoneRootUserKey]` binds all statements whose `attachedDatabase == attachedDatabase` to the active `Transaction` (`SAVEPOINT` when `supportsNestedTransactions` is true, or the outer zone otherwise) rather than a separate root connection.
4. **Full Rollback Verified:** Throwing inside `onCommittedInTx` (e.g., failing target attribution), on `activityLogs` insert (`CHECK` violation), or on `dailyTasks` update validation rolls back every related write (`daily_tasks`, `activity_logs`, `target_progress_logs`, and `resolutions.achieved_value`).

---

## 4. Activity History Findings

- **Append-Only Preservation:** Ordinary workflows never delete or rewrite historical log values (`actualQuantity`, `actualDurationMinutes`, `note`, `eventType`, `occurredAt`); only `is_current` transitions from `1` to `0` when superseded.
- **Database + Application Invariants:**
  - Database enforces single current log per task via `CREATE UNIQUE INDEX uq_activity_log_current_task ON activity_logs(daily_task_id) WHERE is_current = 1;` (`app_database.dart:333-335`), self-FK (`FOREIGN KEY (supersedes_log_id) REFERENCES activity_logs (id)`), `CHECK (supersedes_log_id IS NULL OR supersedes_log_id != id)`, and non-negative value `CHECK`s.
  - Application (`ActivityExecutionLocalDataSource.assertValidSupersedesChain` and `ActivityExecutionValidator.resolveAndValidateSupersessionParent`) verifies parent existence, matching `dailyTaskId`, absence of multiple `isCurrent` rows, self-reference rejection, and DFS cycle detection across the full per-task chain.
- **Same-Millisecond Ordering:** `ActivityExecutionLocalDataSource.getActivityLogsForTask` orders by `(isCurrent DESC, occurredAt DESC, createdAt DESC)`, ensuring `currentLog` sits at the head even when multiple transitions occur within the same millisecond. (`isCurrent == true` guarantees deterministic head resolution; ordering among older `isCurrent == false` same-millisecond rows falls back to insertion `rowid`, which is benign for summary/display but relies on chronological insert sequence.)

---

## 5. Historical Correction Boundary Assessment

- **What Phase 5.1 Approved:** `docs/09-phase5-1-implementation-report.md` (§3 `Decision 3`) explicitly documented: `"[today - 30 days, today] editable; older read-only; future (> today) blocked | Enforced via HistoricalCorrectionPolicy (correctionWindowDays = 30)"`.
- **What Code & Tests Actually Permit:** `HistoricalCorrectionPolicy` (`historical_correction_policy.dart:10-22`) sets `correctionWindowDays = 30`, `oldestPermittedDate(today) => today.addDays(-30)`, and `daysAgo >= 0 && daysAgo <= 30`. Because **both endpoints are inclusive**, **31** local calendar dates are editable (`today` plus 30 prior calendar days).
- **Phase 5.3 Consistency:** Phase 5.3 did **not** introduce an inconsistency; it preserved `HistoricalCorrectionPolicy` and Phase 5.1/5.1.1 tests (`daily_task_lifecycle_policy_test.dart`) without silently shifting boundaries.
- **Discrepancy Classification (`P2-1`):** If the strict product intent for "last 30 local calendar days" ending on `today` is **30 total dates** (`[today - 29 days, today]`), `HistoricalCorrectionPolicy` permits 1 extra day (`today - 30`). Do **not** change this without explicit product confirmation, since changing `-30` to `-29` breaks existing Phase 5.1 Decision 3 tests.

---

## 6. Missed-Task Rollover Assessment

- **Eligibility:** `MissedTaskPolicy.isEligibleForRollover` and `getOverdueUnfinishedTasks` strictly require `!isDeleted && (status == notStarted || status == inProgress) && localDate < today`. Future dates (`> today`), active `today` (`== today`), `completed`, `partiallyCompleted`, and `intentionallySkipped` tasks are untouched.
- **Atomicity & History:** `RolloverMissedTasks.rolloverOverdueTasks` executes inside `runInTransaction`, updating each overdue task (`status = missed`) and creating `ActivityLog(eventType: missed, isCurrent: true, supersedesLogId: currentLog?.id)` atomically — cleanly chaining even if an overdue `inProgress` task previously held an active `reverted` log.
- **Idempotency & AppSync Wiring:** Re-running rollover is a no-op once past tasks transition to `missed`. Wiring `rolloverMissedTasksProvider.rolloverOverdueTasks()` inside single-flight `AppSyncController._executeSync` immediately after timezone resolution ensures safe startup/resume behavior without duplicate rollovers or arbitrary clock-hour cutoffs.
- **Pause/Archive Caveat (`P2-2`):** See Finding `P2-2` regarding Habits paused before future Habit UseCases exist.

---

## 7. Target Attribution Assessment

- Traced end-to-end across `DriftTargetAttributionAdapter`, `RecordTargetProgress`, `ResolutionLocalDataSource.syncActivityTargetProgress`, and `uq_progress_activity_source`.
- **Completion & Partial:** Attributes compatible `actualQuantity` (or `plannedQuantity` on completion when quantity omitted) when `resolution.targetValue > 0` and units match (`targetUnit` vs `log.quantityUnit ?? task.quantityUnit`).
- **Skip, Missed, Reversal & Mismatched-Unit Corrections:** Explicitly attributes `0.0` (updating prior task rows via `priorTaskActivityLogIds`) without inserting clutter `0.0` rows if no prior attribution existed.
- **Superseding Logs Never Double-Count:** Updating `existing.sourceActivityLogId = activityLogId` and recomputing `MAX(0, SUM(delta_value))` keeps `resolutions.achieved_value` exact across chained edits (`2 -> 6 -> 0 -> 3.5`) while respecting `uq_progress_activity_source`.
- **Module Boundary Integrity:** `features/daily_accountability/` never imports or writes `resolutions` / `target_progress_logs` tables directly.

---

## 8. Lifecycle and Validation Assessment

- Prior `DailyTaskLifecyclePolicy` rules remain intact (no weakening of `isReversal` checks or `assertValidReversalWithHistory`).
- `CompleteDailyTask`, `LogPartialDailyTask`, `SkipDailyTask`, `ReverseDailyTaskActivity`, `RolloverMissedTasks`, and `GetTaskActivityHistory` properly distinguish `ResolutionNotFoundException`, `InvalidLifecycleTransitionException`, and `DomainValidationException`, preserving `AppErrorMapper` privacy guarantees — **except for confirmed defect `P1-1` in `CorrectHistoricalActivity.call`**.

---

## 9. Timezone and Date Integrity

- All date checks (`HistoricalCorrectionPolicy`, `MissedTaskPolicy`, `DailyTaskLifecyclePolicy`, `TaskTransitionExecutor`, `RolloverMissedTasks`) use `AppClock.todayLocal()` and `LocalDate` UTC-midnight calendar arithmetic (`addDays`, `differenceInDays`, `<`, `<=`, `>`) rather than fixed 24-hour `Duration` math or UTC date truncation.
- `AppSyncController` initializes/refreshes `AppTimezoneCoordinator` strictly before `RolloverMissedTasks` and `TaskGenerationCoordinator`.
- Verified across UTC/local-date splits (`20:30Z` vs `Asia/Kolkata` `next day`) and `America/New_York` 23-hour spring-forward DST boundaries.

---

## 10. Concurrency and Idempotency Assessment

- **Protected at DB Transaction Level:** All transitions execute inside `_db.transaction(...)`, serializing concurrent requests on the same SQLite database, ensuring `uq_activity_log_current_task` and `uq_progress_activity_source` uniqueness, and supporting safe retries after rollback.
- **Double Taps:** Concurrent identical `CompleteDailyTask` calls serialize inside SQLite: one commits (`log-1`), and the second detects `hasEquivalentOutcome == true` and returns `wasIdempotentNoOp: true`.
- **Conflicting Races Caveat (`P2-3`):** When `expectedCurrentStatus` and `expectedCurrentLogId` are supplied, conflicting races raise `InvalidLifecycleTransitionException`; when omitted (default `null`), SQLite serializes cleanly without torn state, but the second request treats the first's committed outcome as its `from` state and may apply a valid superseding transition rather than rejecting as stale.

---

## 11. Test Coverage Assessment

- **Verified Real Persistence Behavior:** Both test files execute against real in-memory SQLite (`NativeDatabase.memory()`) via `AppDatabase.forTesting`, exercising real foreign keys, SQLite `CHECK` constraints, partial unique indexes, Drift transaction rollbacks, multi-future `Future.wait` concurrency with injected async transaction latency, and Riverpod `ProviderContainer` integration.
- **Identified Test Gaps (`P2-4`):**
  1. Missing explicit `RolloverMissedTasks` test containing mixed past states (`completed`, `partiallyCompleted`, `intentionallySkipped`, `missed`, `notStarted`) + Habit overdue tasks + direct `RolloverMissedTasks.markTaskMissed` test.
  2. `AppSyncController` rollover test (`activity_execution_transactions_concurrency_test.dart:484-520`) exercises `triggerStartupSync()` rather than `triggerResumeSync()` despite its test title referencing resume.
  3. Missing regression test exercising `CorrectHistoricalActivity` with `intentionallySkipped` + `actualDurationMinutes` (`P1-1`).
  4. Unused local variable `partialUseCase` on lines 375–376 of `activity_execution_transactions_concurrency_test.dart`.
  5. Direct test checking multi-`isCurrent` rejection relies on DB `uq_activity_log_current_task` preventing that state in SQLite; validator unit test for multi-`isCurrent` could cover `ActivityExecutionValidator` directly.

---

## 12. Maintainability Assessment

| Metric / Observation | Status |
| --- | --- |
| New/modified production files (`lib/`) | **Healthy:** all 24 production files range from `29` to `390` lines (`daily_accountability_local_datasource.dart` reduced to `390`; `task_transition_executor.dart` `240`; `activity_execution_local_datasource.dart` `232`) — none exceed `400` lines. |
| `activity_execution_workflows_test.dart` | **Oversized (`662` lines):** exceeds 400-line review threshold; combines core workflows, reversals/chains, 30-day corrections, and TZ/DST tests. |
| `activity_execution_transactions_concurrency_test.dart` | **Oversized (`522` lines):** exceeds 400-line review threshold; combines transaction rollbacks, concurrency races, >200 batch rollover, and `AppSyncController` integration. |

**Recommended Test Split (without altering test behavior):**
1. `activity_execution_workflows_test.dart` -> split into:
   - `activity_execution_workflows_test.dart` (~250 lines: completion, partial, skip, start, validation)
   - `activity_reversal_and_history_test.dart` (~220 lines: reversals, missing/cycle chain checks, `GetTaskActivityHistory`)
   - `historical_correction_and_timezone_test.dart` (~210 lines: 30-day window, chained corrections, TZ/DST)
2. `activity_execution_transactions_concurrency_test.dart` -> split into:
   - `activity_transactions_concurrency_test.dart` (~300 lines: rollbacks, retry, double-taps, conflicting races)
   - `rollover_missed_tasks_test.dart` (~260 lines: mixed-state & >200 batch rollover, `markTaskMissed`, `AppSyncController` startup & resume integration)

---

## 13. Previous Phase Dependencies

Review of unresolved Phase 5.2 `P2`/`P3` items from `docs/13-phase5-2-independent-quality-audit.md`:
- **`P2-1` (`DriftDailyScheduleSyncAdapter.getActivityHistory` N+1 `getTaskById` loop):** Still unresolved as expected (not part of Phase 5.3 scope). Functionally compatible with Phase 5.3 `ActivityLog` chains (`isCurrent = 1`), though latency grows linearly with resolution log count.
- **`P2-2` (`_upsertTaskBySourceKeyInTx` unconditionally updating unchanged `not_started` rows + unthrottled resume):** Still unresolved as expected. Because `AppSyncController` now calls `rolloverOverdueTasks()` before `synchronizeWindow()` on every resume, an extra indexed `SELECT ... LIMIT 200` runs on resume (negligible when caught up).
- **`P2-3` (`HabitPauseRecord.containsDate` open pause past `today`):** Still unresolved; relevant to Phase 5.4 Habit pause UseCases and Finding `P2-2` below.
- **`P3-1` (`_loadActiveResolutionSources` 2N queries):** Still unresolved, no impact on Phase 5.3.

---

## 14. Complete Severity-Classified Findings

### `[P1-1]` Raw `actualDurationMinutes` bypasses skip validation and leaks unmapped `SqliteException` on `intentionallySkipped` corrections

1. **Finding ID:** `P1-1`
2. **Severity:** `P1` — High
3. **Exact File & Method:** `lib/features/daily_accountability/domain/usecases/correct_historical_activity.dart` (`CorrectHistoricalActivity.call`, lines 65–95)
4. **Actual Observed Behavior:** `resolveFields(task)` strips quantity/duration to `(actualQuantity: null, quantityUnit: null, actualDurationMinutes: null, ...)` for `DailyTaskStatus.intentionallySkipped`, but line 93 passes raw caller `actualDurationMinutes: actualDurationMinutes` directly into `_executor.transition(...)` without validation or normalization.
5. **Reproduction Scenario:**
   - Call `correctHistoricalActivity(taskId: 't1', correctedStatus: DailyTaskStatus.intentionallySkipped, actualDurationMinutes: -5)`: neither `validateCompletionInput` nor `validatePartialInput` executes, so SQLite `CHECK (actual_duration_minutes IS NULL OR actual_duration_minutes >= 0)` throws raw `SqliteException` instead of `DomainValidationException`.
   - Call with `actualDurationMinutes: 25`: persists an `intentionally_skipped` `ActivityLog` carrying a 25-minute duration.
6. **Expected Behavior:** Either reject non-null/negative `actualDurationMinutes` on `intentionallySkipped` with `DomainValidationException`, or validate non-negativity and pass `resolveFields(task).actualDurationMinutes` (`null`) consistently with `SkipDailyTask`.
7. **Impact & Risk:** Breaks domain validation / error-mapping boundary (`AppErrorMapper` maps raw `SqliteException` to generic fallback instead of an actionable `DomainValidationException`) and allows inconsistent duration metadata on skip logs once Phase 5.5 UI integrates historical editing.
8. **Recommended Remediation:** Validate inputs once cleanly via a single resolved payload object passed to `TaskTransitionExecutor` (also removing duplicate `validatedFor`/`resolveFields` evaluation) and pass `payload.actualDurationMinutes` (`null` on skips, or throw `DomainValidationException` if caller supplies negative/unsupported duration).
9. **Implementation Changes Required:** **Yes** (required before Phase 5.5 UI wiring).

---

### `[P2-1]` `HistoricalCorrectionPolicy` permits 31 inclusive calendar dates (`[today - 30, today]`) vs. strict 30-day window (`[today - 29, today]`)

1. **Finding ID:** `P2-1`
2. **Severity:** `P2` — Medium (Product Decision Discrepancy)
3. **Exact File & Method:** `lib/features/daily_accountability/domain/policies/historical_correction_policy.dart` (`correctionWindowDays`, `oldestPermittedDate`, `isEditableDate`, lines 10–22)
4. **Actual Observed Behavior:** Inclusive range `[today - 30 days, today]` allows `31` local calendar days (`daysAgo` in `0..30`). Preserved unchanged from Phase 5.1 Decision 3 (`docs/09-phase5-1-implementation-report.md`).
5. **Reproduction Scenario:** For `today = 2026-06-15`, both `2026-06-15` and `2026-05-16` (`-30` days) return `isEditableDate == true` -> `31` total calendar dates.
6. **Expected Behavior:** Explicit product sign-off between `[today - 29 days, today]` (`30` inclusive dates) vs. `[today - 30 days, today]` (`today` + 30 lookback days).
7. **Impact & Risk:** Minor off-by-one policy mismatch depending on stakeholder reading of "last 30 local calendar days"; zero data corruption risk.
8. **Recommended Remediation:** Confirm with product owner before Phase 5.5 UI date picker renders the 30-day cutoff; if `[today - 29, today]` is chosen, update `HistoricalCorrectionPolicy` (`addDays(-29)` / `daysAgo <= 29`) alongside Phase 5.1/5.3 boundary tests in lockstep.
9. **Implementation Changes Required:** Conditional on product confirmation.

---

### `[P2-2]` `RolloverMissedTasks` does not exclude paused Habit windows if paused before Phase 5.4 cancellation hooks exist

1. **Finding ID:** `P2-2`
2. **Severity:** `P2` — Medium
3. **Exact File & Method:** `lib/features/daily_accountability/domain/usecases/rollover_missed_tasks.dart` (`rolloverOverdueTasks`, lines 28–74) & `lib/features/daily_accountability/domain/policies/missed_task_policy.dart`
4. **Actual Observed Behavior:** Overdue query marks every non-deleted unfinished row with `localDate < today` as `missed` without inspecting `HabitPauseHistory`/`HabitStatus` or `ResolutionPauseHistory`/`ResolutionStatus`. While Phase 5.2 Resolution UseCases proactively soft-cancel future tasks on pause/closure, `features/habits/` does not yet have `PauseHabit`/`ArchiveHabit` UseCases (`synchronizeWindow` only cancels Habit tasks `>= today`).
5. **Reproduction Scenario:** A Habit paused on June 10 with uncancelled tasks on June 11–14 hits `RolloverMissedTasks` on June 15 in `AppSyncController` (before `synchronizeWindow`), marking June 11–14 `missed`.
6. **Expected Behavior:** Tasks during an active/closed pause or post-archive window should be soft-cancelled rather than recorded as `missed` (`BR-04`).
7. **Impact & Risk:** Low while Habit UI/UseCases are deferred to Phase 5.4, medium once Habit pause controls ship.
8. **Recommended Remediation:** Implement `PauseHabit` / `ArchiveHabit` UseCases in Phase 5.4 with atomic `cancelUnfinishedFutureTasks(..., fromDate: today)` parity with `PauseResolution`, and optionally filter/cancel paused-window overdue rows in `RolloverMissedTasks`.
9. **Implementation Changes Required:** Deferred to Phase 5.4 (recommended).

---

### `[P2-3]` Optional concurrency guards (`expectedCurrentStatus`, `expectedCurrentLogId`) allow conflicting sequential overwrite when omitted

1. **Finding ID:** `P2-3`
2. **Severity:** `P2` — Medium
3. **Exact File & Method:** `lib/features/daily_accountability/domain/usecases/task_transition_executor.dart` (`transition`, lines 43–44, 108–125)
4. **Actual Observed Behavior:** Passing `expectedCurrentStatus` or `expectedCurrentLogId` reliably rejects concurrent conflicting writes inside the SQLite transaction, but omitting them (default `null`) allows a conflicting loser (e.g. parameterless `skipTask(taskId)` racing `completeTask(taskId)`) to see `from = completed` and legally transition `completed -> intentionallySkipped` silently.
5. **Reproduction Scenario:** Fire `Future.wait([completeTask(taskId: 't1'), skipTask(taskId: 't1')])` with default `expectedCurrentStatus: null`: no exception is raised; whichever finishes second silently supersedes the first.
6. **Expected Behavior:** Either require explicit expected status/log tokens for UI-driven actions or document mandatory token passing in Phase 5.5 viewmodels/controllers.
7. **Impact & Risk:** No duplicate `is_current` logs or torn DB state, but stale concurrent UI tabs/sheets could unintentionally override fresh actions if future callers omit the tokens.
8. **Recommended Remediation:** Require Phase 5.5 UI controllers to pass `expectedCurrentStatus: task.status` and `expectedCurrentLogId: currentLog?.id` (or enforce optimistic defaults in UI-facing command wrappers).
9. **Implementation Changes Required:** Advisory for Phase 5.3 / Mandatory contract for Phase 5.5.

---

### `[P2-4]` Oversized Phase 5.3 test files (`662` and `522` lines) & specific edge-case test gaps

1. **Finding ID:** `P2-4`
2. **Severity:** `P2` — Medium
3. **Exact Files:** `test/features/daily_accountability/domain/usecases/activity_execution_workflows_test.dart` (`662` lines) & `test/features/daily_accountability/domain/usecases/activity_execution_transactions_concurrency_test.dart` (`522` lines)
4. **Actual Observed Behavior:** Both test suites exceed the 400-line guideline; contain minor hygiene/coverage gaps (`partialUseCase` unused in `transactions_concurrency_test.dart:375-376`, `triggerStartupSync()` called in a test named `"runs rollover on resume"`, no mixed-status + Habit rollover test or `markTaskMissed` direct test, and no `P1-1` skip-duration test).
5. **Impact & Risk:** Harder long-term test navigation and missing explicit regression coverage on a few edge paths.
6. **Recommended Remediation:** Split into 4–5 cohesive ~200–300 line test suites and add the missing edge-case assertions alongside `P1-1` fix.
7. **Implementation Changes Required:** Recommended cleanup (tests only).

---

### `[P3-1]` Redundant double validation calls and pre-transaction `getTaskById` read in reversal/single-rollover wrappers

1. **Finding ID:** `P3-1`
2. **Severity:** `P3` — Low
3. **Exact Files & Methods:** `complete_daily_task.dart`, `log_partial_daily_task.dart`, `correct_historical_activity.dart` (calling `validatedFor(task)` / `resolveFields(task)` in both `resolveActualQuantity` and `resolveQuantityUnit`); `reverse_daily_task_activity.dart:40` (`undoOrReverse`) and `rollover_missed_tasks.dart:78` (`markTaskMissed`) reading `getTaskById` prior to opening the transaction.
4. **Recommended Remediation:** Replace the separate quantity/unit lambdas in `TaskTransitionExecutor.transition` with one `payloadResolver` closure, and optionally resolve reversal `targetStatus` directly inside `planTransition` (`snapshot.task.localDate`).
5. **Implementation Changes Required:** Optional cleanup.

---

## 15. Recommended Remediation Plan

1. **Must Fix Before Phase 5.5 UI Integration (`P1`):**
   - Fix `P1-1` in `CorrectHistoricalActivity.call` / `TaskTransitionExecutor` (validate `actualDurationMinutes` consistently, strip/reject duration on `intentionallySkipped`, and add regression tests).
2. **Confirm Product Decision & Complete Cleanup (`P2`/`P3`):**
   - Resolve `P2-1` with product stakeholder (`[today - 29, today]` vs. Phase 5.1's `[today - 30, today]`).
   - Split oversized Phase 5.3 test files and add mixed-status rollover, `triggerResumeSync()`, and `markTaskMissed` tests (`P2-4`), removing the unused `partialUseCase` assertion.
   - Ensure Phase 5.4 Habit pause/archive UseCases cancel unfinished paused-window tasks (`P2-2`) and Phase 5.5 UI callers pass optimistic concurrency tokens (`P2-3`).
   - Optional: unify `TaskTransitionExecutor` payload resolution (`P3-1`).

---

## 16. Final Verdict

**Verdict:** `APPROVED WITH CONDITIONS`

Explicit verification summary:
- **Task and `ActivityLog` persistence atomic?** **Yes** (single SQLite transaction in `ActivityExecutionLocalDataSource.executeTaskTransition`, verified by code inspection and rollback tests).
- **Target attribution truly part of the same transaction?** **Yes** (`DriftTargetAttributionAdapter` / `ResolutionLocalDataSource.syncActivityTargetProgress` execute on the shared singleton `AppDatabase` inside Drift's active transaction zone).
- **Concurrent operations safe?** **Safe at DB/invariant level (`uq_activity_log_current_task`, `uq_progress_activity_source`, SQLite tx locking, idempotent double-tap handling); stale-race rejection requires callers to pass `expectedCurrentStatus` / `expectedCurrentLogId` (`P2-3`).**
- **Supersession chain reliable?** **Yes** (append-only ledger, partial unique index for `is_current = 1`, self-FK + `CHECK`, parent/task/cycle checks, `isCurrent DESC` ordering).
- **Historical correction window matches approved product decision?** **Matches Phase 5.1 Decision 3 (`[today - 30, today]`), which spans 31 inclusive dates (`P2-1` discrepancy documented for explicit sign-off).**
- **Missed-task rollover safe?** **Yes for Resolutions (`localDate < today`, atomic log + status, idempotent, chained); Habit pause cancellation dependency documented for Phase 5.4 (`P2-2`).**
- **Android runtime verification pending?** **Yes — `NOT VERIFIED`** (Windows host without attached Android device/emulator).
- **Drift `SchemaVerifier` verification pending?** **Yes — `NOT VERIFIED`** (`drift_dev 2.34.0` vs `drift 2.34.4` mismatch; genuine SQLite snapshot migration tests remain green).

*(Confirmed before closing: `docs/15-phase5-3-implementation-report.md` and all previous audit reports were not modified; `dart format --output=none --set-exit-if-changed .` passed with 0 changes, `flutter analyze --no-pub` passed with 0 issues, and `flutter test --timeout 30s --no-pub` passed `114/114`.)*
