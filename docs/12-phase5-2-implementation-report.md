# Phase 5.2 — Daily Task Generation & Scheduling Engine
## Implementation Report

**Project:** Resolution Assistant (Android-first Flutter + Riverpod + GoRouter + Drift/SQLite)  
**Phase:** 5.2 — Daily Task Generation, Reconciliation & `DailyScheduleSyncPort` Integration  
**Database Schema Version:** `3` (zero schema changes required)  
**Previous Phase:** [11-phase5-1-1-foundation-hardening-report.md](11-phase5-1-1-foundation-hardening-report.md)

---

## 1. Phase Objective

Implement the deterministic, idempotent Daily Task Generation & Scheduling Engine across a bounded 14-day rolling local-calendar horizon, covering effective-dated Resolution schedules, independent Habit recurrence, pause intervals, dynamic flexible weekly targets, safe future reconciliation, and live `DailyScheduleSyncPort` integration—without implementing Today UI, ActivityLog workflows, automated missed rollover mutations, notifications, AI, or cloud sync.

---

## 2. Initial Architecture Discovery

Repository inspection prior to implementation confirmed:
- Drift `v3` (`DailyTasks`, `ActivityLogs`, `Habits`, `HabitPauseHistory`) already provides `(source_type, source_id, local_date, slot_index)` uniqueness (`uq_daily_task_source_slot`) and soft-deletion (`deleted_at`) without requiring a schema migration.
- Resolution UseCases (`CreateOrSaveDraft`, `ActivateResolution`, `EditResolution`, `PauseResolution`, `ResumeResolution`, `ExtendDeadline`, `CompleteResolution`, `CloseNotAchieved`, `ArchiveResolution`) already call `DailyScheduleSyncPort`, which was still stubbed via `_NoopDailyScheduleSyncPort`.
- `EditResolution` only invoked `cancelFutureTasks` when `endDate` shortened, leaving schedule-recurrence changes (`daily -> selectedWeekdays`, or `daily -> flexible weekly`) dependent on `syncTasksForResolution` to reconcile obsolete unfinished future tasks.
- Missing pre-5.2 read/reconciliation hooks were limited to `ResolutionRepository.getByStatuses` and `DailyAccountabilityRepository.getTasksForSourceInRange` + `cancelUnfinishedTasksByIds`.

---

## 3. Existing Components Reused

- `DailyAccountabilityRepository`: `ensureTasksIdempotently`, `upsertTaskBySourceKey`, `cancelUnfinishedFutureTasks`, `getActivityHistoryForSource`
- `HabitRepository` & `HabitRecurrenceEvaluator`: `getActiveHabits`, `getByStatuses`, `getPauseHistoryForHabits`, `isEligibleOn`
- `ResolutionSchedule`: `isEffectiveOn`, `isScheduledOn`
- `ResolutionPauseRecord` & `HabitPauseRecord`: `containsDate` (`[pausedLocalDate, resumedLocalDate)` / `[pausedLocalDate, today]`)
- `SystemAppClock`, `AppTimezoneCoordinator`, `LocalDate`, `WeekdayMask`, and `FlexibleWeeklyProgress`

---

## 4. New Files and Responsibilities

| File | Lines | Responsibility |
|---|---:|---|
| `lib/features/daily_accountability/domain/entities/task_generation_result.dart` | 45 | `GenerationWindow` and structured `TaskGenerationResult` metrics |
| `lib/features/daily_accountability/domain/policies/generation_window_policy.dart` | 47 | Rolling 14-day local horizon (`today .. today + 13`) and ISO Monday week helpers |
| `lib/features/daily_accountability/domain/services/resolution_task_generator.dart` | 140 | Effective-dated Resolution schedule expansion, activation anchor, pauses, multi-slot |
| `lib/features/daily_accountability/domain/services/flexible_weekly_progress_generator.dart` | 143 | Dynamic deduplicated `(resolutionId, weekStartMonday)` weekly progress computation |
| `lib/features/daily_accountability/domain/services/future_task_reconciler.dart` | 46 | Surgical soft-cancellation of obsolete unfinished future slots |
| `lib/features/daily_accountability/domain/services/task_generation_coordinator.dart` | 399 | Single-flight serialized orchestrator across Resolutions, Habits, and weekly buckets |
| `lib/features/daily_accountability/data/adapters/drift_daily_schedule_sync_adapter.dart` | 117 | Concrete `DailyScheduleSyncPort` implementation + bounded `getActivityHistory` mapping |
| `lib/features/habits/domain/services/habit_task_generator.dart` | 99 | Feature-owned Habit task generation completely decoupled from Resolutions |
| `test/features/daily_accountability/domain/services/resolution_task_generator_test.dart` | 346 | Unit tests for all Resolution recurrence/effective-date/pause/multi-slot rules |
| `test/features/habits/domain/services/habit_task_generator_test.dart` | 177 | Unit tests for Habit daily/weekday/interval, paused/archived & pause-window rules |
| `test/features/daily_accountability/domain/services/task_generation_coordinator_test.dart` | 593 | End-to-end DB, concurrency, UseCase reconciliation, weekly target & timezone/DST tests |

---

## 5. Modified Files

- `lib/features/resolutions/domain/repositories/resolution_repository.dart`, `resolution_local_datasource.dart`, `drift_resolution_repository.dart`: Added `getByStatuses(Set<ResolutionStatus>)`.
- `lib/features/habits/domain/repositories/habit_repository.dart`, `habit_local_datasource.dart`, `drift_habit_repository.dart`: Added `getByStatuses(Set<HabitStatus>)`.
- `lib/features/daily_accountability/domain/repositories/daily_accountability_repository.dart`, `daily_accountability_local_datasource.dart`, `drift_daily_accountability_repository.dart`: Added `getTasksForSourceInRange` and transactional `cancelUnfinishedTasksByIds`.
- `lib/features/daily_accountability/presentation/providers/daily_accountability_providers.dart` & `lib/features/habits/presentation/providers/habit_providers.dart`: Registered generator, policy, reconciler, and weekly progress providers cleanly without circular imports.
- `lib/features/resolutions/presentation/providers/resolution_providers.dart`: Replaced `_NoopDailyScheduleSyncPort` with `DriftDailyScheduleSyncAdapter` via `taskGenerationCoordinatorProvider` and added `dailyScheduleSyncStartupProvider`.
- `lib/app/app.dart`: Wired startup `dailyScheduleSyncStartupProvider` and serialized resume refresh (`appTimezoneCoordinatorProvider.refresh()` -> `taskGenerationCoordinatorProvider.synchronizeWindow()`).

---

## 6. Task Generation Flow

1. Wait on serialized FIFO queue inside `TaskGenerationCoordinator` (preventing concurrent generation races).
2. Read `today = _clock.todayLocal()`, `nowUtcMillis = _clock.nowUtc().millisecondsSinceEpoch`, and resolved IANA `timezone = _clock.currentTimezoneName()`.
3. Compute bounded rolling window `[today, today.addDays(13)]` (`GenerationWindowPolicy`).
4. Load active Resolutions (`schedules` + `pauseHistory`) and active/paused/archived Habits (`getPauseHistoryForHabits`).
5. Run `ResolutionTaskGenerator` and `HabitTaskGenerator` to emit deterministic `DailyTask`s + `validSlots`.
6. Reconcile obsolete unfinished future slots via `FutureTaskReconciler` (and cancel lingering future unfinished tasks for paused/archived habits).
7. Persist all expected tasks atomically via `DailyAccountabilityRepository.ensureTasksIdempotently`.
8. Build deduplicated `FlexibleWeeklyProgress` buckets via `FlexibleWeeklyProgressGenerator`.

---

## 7. Recurrence Handling

- **Resolutions:** Supports `daily`, `selectedWeekdays` (ISO bitmask via `WeekdayMask`), fixed `weekly` (`weeklyTargetCount == null`), `customInterval` (`intervalAnchorDate ?? effectiveFrom`), flexible `weekly` (`weeklyTargetCount != null`, excluded from daily task slots), and multi-slot scheduling (`DailySlotCountResolver` emitting `slotIndex = 0 .. N - 1`).
- **Habits:** Handled independently inside `features/habits/` via `HabitTaskGenerator` + `HabitRecurrenceEvaluator` supporting `daily`, `selectedWeekdays`, and `customInterval`.

---

## 8. Effective-Date Handling

`ResolutionTaskGenerator` resolves the active schedule per individual calendar day `d` using `ResolutionSchedule.isEffectiveOn(d)`, preferring the latest `effectiveFrom` (`createdAtUtcMillis` tie-breaker). Future schedule versions (`effectiveFrom > today`) never apply before their `effectiveFrom` date. Generation never backfills prior to `max(startDate, firstActivatedLocalDate)` and clamps at `endDate` when bounded.

---

## 9. Pause Handling

- Resolutions and Habits both enforce `[pausedLocalDate, resumedLocalDate)` for closed pauses (`resumedLocalDate` is active again!) and exclude `[pausedLocalDate, today]` for open pauses (`status == paused` already prevents future generation while paused).
- Pausing a Resolution triggers `cancelFutureTasks` via `PauseResolution`; `synchronizeWindow()` also cancels lingering unfinished future tasks for paused/archived Habits.

---

## 10. Flexible Weekly Progress Implementation

- **Zero artificial daily tasks:** Flexible weekly schedules (`RecurrenceType.weekly && weeklyTargetCount != null`) emit zero rows into `daily_tasks`.
- **Dynamic `(resolutionId, weekStartMonday)` buckets:** `FlexibleWeeklyProgressGenerator` uses ISO Monday week boundaries matching `ActivityConsistencyCalculator`, deduplicates week buckets per resolution across the 14-day window, derives `completedCount` from `isCurrent` `ActivityLogEventType.completed` records within `[weekStartMonday, weekEndSunday]`, reflects edited `weeklyTargetCount` cleanly without losing completions, and lets `FutureTaskReconciler` cancel stale daily tasks if a Resolution switches from fixed daily to flexible weekly.

---

## 11. Idempotency Strategy

- Single logical key `(sourceType, sourceId, localDate, slotIndex)` enforced by SQLite `uq_daily_task_source_slot`.
- Batch persistence (`ensureTasksIdempotently`) deduplicates duplicate candidates deterministically inside one database transaction, preserves existing task UUID `id` and `createdAtUtcMillis`, updates plan snapshots only for `not_started` / `in_progress` rows, preserves all resolved tasks (`completed`, `partiallyCompleted`, `intentionallySkipped`, `missed`), and never touches `activity_logs`.
- All coordinator entry points share an async serialized queue (`Completer`-based FIFO `_serialized`).

---

## 12. Reconciliation Behavior

- `FutureTaskReconciler` fetches non-deleted tasks for one source inside `[fromDate, toDateInclusive]`, keeps any resolved task untouched, keeps any valid unfinished slot untouched (preserving its ID and `in_progress` status), and soft-cancels obsolete unfinished slots via `cancelUnfinishedTasksByIds` (`deleted_at = nowUtcMillis`), keeping all `activity_logs` intact with zero hard deletes.

---

## 13. Timezone Behavior

- Local window bounds and daily dates derive exclusively from `AppClock.todayLocal()` and pure UTC-midnight `LocalDate.addDays` arithmetic (unaffected by 23h/25h DST transitions, month lengths, leap days, or year boundaries).
- `dailyScheduleSyncStartupProvider` waits for `appTimezoneInitProvider.future` before initial startup sync; `ResolutionAssistantApp` refreshes timezone then runs `synchronizeWindow()` on `AppLifecycleState.resumed`.
- Generated tasks stamp `clock.currentTimezoneName()` (validated IANA or deterministic `'UTC'` fallback).
- **Documented Limitation on Cross-Timezone Travel:** Because `DailyTask` keys on local calendar date (`local_date`), traveling westward across midnight preserves an already-logged future calendar date (e.g., `2026-06-16`) intact rather than overwriting or shifting historical local dates, and independently generates `2026-06-15` in the new timezone. `PauseRecord` and `ResolutionSchedule.effectiveFrom` remain immutable `LocalDate` strings.

---

## 14. Database / Schema Changes

None. Current database schema version remains **`v3`**.

---

## 15. Test Coverage & Exact Results

- **Total Tests Executed:** **`98` passed, `0` failed, `0` skipped** (`87` pre-existing Phase 1–5.1.1 tests + `11` new Phase 5.2 tests across 3 new test files).
- **Covered Categories:** Resolution recurrence/effective-date/activation/pause/multi-slot (`resolution_task_generator_test.dart`: `5` tests), Habit recurrence/pause/archived (`habit_task_generator_test.dart`: `2` tests), Flexible weekly targets + Idempotency/concurrency + UseCase & Habit reconciliation + Year/DST/Timezone shifts (`task_generation_coordinator_test.dart`: `4` integration tests).

---

## 16. Commands Executed & Observed Outputs

*(Post-final-edit results will be verified immediately below in final verification step; prior to this markdown doc write: `dart format .` formatted 132 files cleanly, `flutter analyze --no-pub` exited `0` with `No issues found!`, `flutter test --timeout 30s --no-pub` exited `0` with `98/98` passing.)*

---

## 17. Known Limitations

- Multiple daily slots (`slotIndex > 0`) are supported by `ResolutionTaskGenerator` (`DailySlotCountResolver`), `HabitTaskGenerator` (`HabitSlotCountResolver`), `DailyTasks`, and `ActivityConsistencyCalculator`, while current `ResolutionSchedule` / `Habit` persistence defaults to `1` slot per day (`slotCountResolver` defaults to `1`) until multi-slot UI scheduling is introduced.
- Reconciling unfinished future tasks for *inactive Resolutions* paused/archived strictly outside UseCases is not performed on `synchronizeWindow` unless `PauseResolution`/`CompleteResolution`/`CloseNotAchieved`/`ArchiveResolution` calls `cancelFutureTasks` (which all UseCases already do).
- Drift `SchemaVerifier` remains **NOT VERIFIED** (`drift_dev 2.34.0` vs `drift 2.34.4` mismatch); SQLite `v1`/`v2` snapshot migration tests verify schema safety.

---

## 18. Android Runtime Verification Status

**NOT VERIFIED on Android device/emulator** (Windows workstation without a local Android SDK/emulator). All `MethodChannel('flutter_timezone')` paths were verified via unit mocks and Windows test execution.

---

## 19. Remaining Risks

- Automated rollover transitioning overdue past unfinished tasks (`not_started` / `in_progress` where `local_date < today`) to `missed` with corresponding `ActivityLog`s is intentionally NOT executed in Phase 5.2 (belongs to Phase 5.3).
- Today Screen UI, user task completion/partial/skip/undo workflows, `TargetAttributionPort`, Notification Engine, and Habit management UI remain deferred to Phases 5.3–6+.

---

## 20. Phase 5.3 Readiness Assessment

**Ready for Phase 5.3 (Activity Logging & Task Execution Workflows):**
- Idempotent task plans (`not_started`) exist across the 14-day rolling window for both Resolutions and Habits.
- Single-flight coordinator synchronization and concrete `DailyScheduleSyncPort` wiring preserve `ActivityLog` chains (`isCurrent`, `supersedesLogId`) and resolved statuses without overwriting completed history.
- Overdue bounded query (`getOverdueUnfinishedTasks`) and strict `DailyTaskLifecyclePolicy` transitions are ready for Phase 5.3 rollover & completion UseCases.
