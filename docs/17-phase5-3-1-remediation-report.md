# Phase 5.3.1 — Targeted Remediation & Regression Hardening Report

**Project:** Resolution Assistant  
**Phase:** Phase 5.3.1 — Targeted Remediation & Regression Hardening  
**Audit Reference:** `docs/16-phase5-3-independent-quality-audit.md`  
**Database Schema Version:** `3` (unchanged)  
**Final Verdict:** `COMPLETE WITH LIMITATIONS` *(all P1-1 and P2-4 remediation work and `115/115` host tests pass; Android runtime and Drift `SchemaVerifier` remain `NOT VERIFIED` on this environment)*

---

## 1. Original Audit Findings & Root Causes

### `P1-1` — Unvalidated Skip Duration & Bypass of `ValidatedActivityPayload` in `CorrectHistoricalActivity` (`Fixed`)
- **Audit Finding:** In `lib/features/daily_accountability/domain/usecases/correct_historical_activity.dart`, `CorrectHistoricalActivity.call()` stripped `actualQuantity` and `actualDurationMinutes` inside `resolveFields(task)` for `DailyTaskStatus.intentionallySkipped`, yet passed the raw caller `actualDurationMinutes` argument directly into `TaskTransitionExecutor.transition()`.
- **Root Cause:** `TaskTransitionExecutor.transition()` accepted separate quantity/unit lambdas alongside unvalidated scalar `actualDurationMinutes` and `note` parameters, allowing `intentionallySkipped` corrections to persist positive durations or fail with a raw SQLite `CHECK` `SqliteException` on negative durations instead of catching them via domain validation.

### `P2-4` — Oversized Test Files & Hygiene/Coverage Gaps (`Fixed`)
- **Audit Finding:** `activity_execution_workflows_test.dart` (`662` lines) and `activity_execution_transactions_concurrency_test.dart` (`522` lines) exceeded the project's 400-line ceiling, contained an unused `partialUseCase` variable, and missed direct assertions for mixed-status/Habit rollover, `markTaskMissed`, `AppSyncController.triggerResumeSync()`, and `P1-1` skip-duration validation.

---

## 2. Exact `P1-1` Fix Explanation

Reused and extended the existing domain validation architecture without adding special-case persistence workarounds:

1. **Unified `ValidatedActivityPayload` (`lib/features/daily_accountability/domain/policies/activity_execution_validator.dart`):**
   - Added `ValidatedActivityPayload` record type returned consistently by `validateCompletionInput`, `validatePartialInput`, and a new `validateSkipInput`.
   - `ActivityExecutionValidator.validateSkipInput` rejects negative durations (`'Activity duration cannot be negative.'`), positive skip durations (`'Intentional skip cannot include actual duration.'`), any `actualQuantity` (`'Intentional skip cannot retain actual quantity.'` / finite non-negative check), and any non-empty `quantityUnit` (`'Intentional skip cannot include a quantity unit.'`) using `DomainValidationException` before database writes occur.
2. **Single-Payload Resolution in `TaskTransitionExecutor` (`lib/features/daily_accountability/domain/usecases/task_transition_executor.dart`):**
   - Replaced separate `resolveActualQuantity`, `resolveQuantityUnit`, raw `actualDurationMinutes`, and raw `note` parameters on `transition()` with a single `resolvePayload` callback (invoked once inside the transaction after verifying task existence and ownership) plus defense-in-depth guards rejecting negative/non-finite quantities or negative durations before writes or `hasEquivalentOutcome` checks.
3. **Consistent UseCase Callers (`CorrectHistoricalActivity`, `CompleteDailyTask`, `LogPartialDailyTask`, `SkipDailyTask`, `ReverseDailyTaskActivity`):**
   - `CorrectHistoricalActivity.call()` routes `completed` -> `validateCompletionInput`, `partiallyCompleted` -> `validatePartialInput`, and `intentionallySkipped` -> `validateSkipInput`, eliminating the unvalidated raw `actualDurationMinutes` forwarding path and eliminating double validation (`P3-1` payload duplication).

---

## 3. Exact Files Changed and Created

### Modified Production Files (`lib/`)
| File | Change Summary | Line Count |
| --- | --- | ---: |
| `lib/features/daily_accountability/domain/policies/activity_execution_validator.dart` | Added `ValidatedActivityPayload` and `validateSkipInput` | 268 |
| `lib/features/daily_accountability/domain/usecases/task_transition_executor.dart` | Unified `resolvePayload` & added pre-write numeric/duration guards | 253 |
| `lib/features/daily_accountability/domain/usecases/complete_daily_task.dart` | Passed single `resolvePayload` closure | 60 |
| `lib/features/daily_accountability/domain/usecases/log_partial_daily_task.dart` | Passed single `resolvePayload` closure | 40 |
| `lib/features/daily_accountability/domain/usecases/skip_daily_task.dart` | Validated skip payload through `validateSkipInput` | 31 |
| `lib/features/daily_accountability/domain/usecases/reverse_daily_task_activity.dart` | Passed normalized zero-quantity `resolvePayload` | 92 |
| `lib/features/daily_accountability/domain/usecases/correct_historical_activity.dart` | Removed raw `actualDurationMinutes` bypass; wired `validateSkipInput` | 84 |

### Test Files Restructured & Created (`P2-4` + `P1-1` Regression)
| File | Responsibility | Line Count |
| --- | --- | ---: |
| `test/features/daily_accountability/domain/usecases/activity_execution_fixture.dart` *(new)* | Shared local test clock, fault-injecting port, DB/repository harness | 232 |
| `test/features/daily_accountability/domain/usecases/activity_execution_workflows_test.dart` *(rewritten/trimmed)* | Core complete, partial, skip, start, input & invalid transition tests | 199 |
| `test/features/daily_accountability/domain/usecases/activity_reversal_and_history_test.dart` *(new)* | Reversals, missing history, self-ref/parent/cycle chain checks, audit history | 204 |
| `test/features/daily_accountability/domain/usecases/historical_correction_and_timezone_test.dart` *(new)* | 30-day window `[today - 30, today]`, chained edits, TZ/DST, `P1-1` regressions | 296 |
| `test/features/daily_accountability/domain/usecases/activity_transactions_concurrency_test.dart` *(new)* | Rollbacks, retry recovery, concurrent double-taps & stale races | 224 |
| `test/features/daily_accountability/domain/usecases/rollover_missed_tasks_test.dart` *(new)* | `>200` batch & mixed-status/Habit rollover, `markTaskMissed`, startup & resume sync | 212 |
| `test/features/daily_accountability/domain/usecases/activity_execution_transactions_concurrency_test.dart` *(removed)* | Split into `activity_transactions_concurrency_test.dart` and `rollover_missed_tasks_test.dart` | — |

*(Every production and test file sits between `31` and `296` lines — all well below 300/400 lines. Original reports `docs/15-phase5-3-implementation-report.md` and `docs/16-phase5-3-independent-quality-audit.md` remain completely untouched.)*

---

## 4. Regression Tests Added & Existing Coverage Preserved

- **New `P1-1` Regression Suite** (`historical_correction_and_timezone_test.dart`):
  - Rejects `intentionallySkipped` correction with positive `actualDurationMinutes` (`25`) -> throws `DomainValidationException` (`'actual duration'`).
  - Rejects `intentionallySkipped` correction with negative `actualDurationMinutes` (`-5`) -> throws `DomainValidationException` (`'negative'`), never raw `SqliteException`.
  - Rejects `intentionallySkipped` correction with `actualQuantity` (`3.0`) -> throws `DomainValidationException` (`'actual quantity'`).
  - Asserts invalid skip corrections do **not** modify `DailyTask.status`, do **not** alter `ActivityLogs` count/values or `isCurrent`, do **not** insert any supersession record, and do **not** alter `resolutions.achieved_value` (`5.0` preserved).
  - Verifies valid `intentionallySkipped` correction (no quantity/duration) cleanly zeroes credit (`0.0`) and chains `supersedesLogId`.
  - Verifies valid `partiallyCompleted` (`2.5 km`, `14 min`) and `completed` (`7.0 km`, `42 min`) corrections preserve values, update target attribution (`2.5 -> 7.0`), and preserve supersession chains (`2` logs total, `1` current).
- **Additional `P2-4` Coverage Improvements (`rollover_missed_tasks_test.dart`):**
  - Preserved all `10` existing Phase 5.3 tests (`114` baseline tests retained intact), removed unused `partialUseCase`, added mixed resolved past-status (`completed`, `partiallyCompleted`, `intentionallySkipped`) + Habit overdue assertions, direct `markTaskMissed`, and explicit `AppSyncController.triggerResumeSync()` verification across a timezone + midnight transition (`115/115` passing total).

---

## 5. Verification Results

| Check | Command | Observed Result |
| --- | --- | --- |
| Code Formatting | `dart format .` | Exit `0` — `Formatted 156 files (0 changed) in 1.91 seconds.` |
| Static Analysis | `flutter analyze --no-pub` | Exit `0` — `No issues found! (ran in 5.9s)` |
| Focused Remediation Tests | `flutter test --no-pub --timeout 30s test/features/daily_accountability/domain/usecases/` | Exit `0` — `00:06 +11: All tests passed!` |
| Full Repository Suite | `flutter test --timeout 30s --no-pub` | Exit `0` — `00:43 +115: All tests passed!` (`114` retained + `1` new; `0` skipped, `0` failed) |
| Schema Version | `lib/core/database/app_database.dart:39` | `int get schemaVersion => 3;` (unchanged) |
| Prior Reports Integrity | `git status --short docs/` | `docs/15` and `docs/16` unmodified |

---

## 6. Classification of Remediation & Environment Status

- **Fixed in Phase 5.3.1:**
  - `P1-1`: Skip duration/quantity validation & unified `TaskTransitionExecutor` payload resolution.
  - `P2-4`: Test restructuring (`<= 296` lines per file), dead variable removal, and regression coverage additions.
  - `P3-1` *(partial)*: Eliminated duplicate `validatedFor`/`resolveFields` evaluation in UseCases via unified `resolvePayload`.
- **Not Fixed / Intentionally Deferred:**
  - `P2-1`: Historical correction window (`[today - 30, today]` = 31 inclusive days vs `[today - 29, today]`) intentionally preserved per Phase 5.1 Decision 3 pending explicit product decision.
  - `P2-2`: Habit pause/archive task cancellation integration deferred to Phase 5.4.
  - `P2-3`: Enforcing callers to supply `expectedCurrentStatus` / `expectedCurrentLogId` deferred to Phase 5.5 UI controllers.
  - `P3-1` *(remainder)*: Minor outer `getTaskById` pre-read in `ReverseDailyTaskActivity.undoOrReverse` / `RolloverMissedTasks.markTaskMissed` left untouched (benign).
  - Pre-existing Phase 5.2 `P2`/`P3` items in `docs/13-phase5-2-independent-quality-audit.md` remain intentionally untouched.
- **Not Verified on This Environment:**
  - **Android Runtime Verification:** `NOT VERIFIED` (Windows workstation without Android device/emulator).
  - **Drift `SchemaVerifier`:** `NOT VERIFIED` (`drift_dev 2.34.0` vs `drift 2.34.4` version mismatch; custom SQLite snapshot migration tests pass).
- **New Findings Discovered During Implementation:** None (`0`).

Phase 5.3.1 remediation is complete; awaiting explicit approval before beginning Phase 5.4.
