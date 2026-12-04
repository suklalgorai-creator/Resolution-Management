# Phase 5.1.1 — Foundation Hardening
## Implementation & Verification Report

**Project:** Resolution Assistant (Android-first Flutter + Riverpod + GoRouter + Drift/SQLite)  
**Trigger:** Confirmed findings from [10-phase5-1-independent-quality-audit.md](10-phase5-1-independent-quality-audit.md)  
**Database Schema Version:** `3` (`v1 -> v2 -> v3` and `v2 -> v3` verified; `v1 -> v2` preserved)  
**New Dependencies:** None (`0` added/upgraded/removed)

---

## 1. Executive Summary

Phase 5.1.1 resolves all confirmed actionable high- and medium-priority architectural, repository, lifecycle, timezone, schema, and test-coverage findings identified in the independent Phase 5.1 audit without starting Phase 5.2 task generation, ActivityLog workflows, Today UI, notifications, AI, or cloud sync.

The hardening pass adds logical source-key upsert, batch deduplication, log-safe future cancellation, and bounded overdue queries; closes a reversal logging loophole in `DailyTaskLifecyclePolicy`; eliminates the startup timezone race while refreshing on app resume; hardens SQLite schema constraints in `v3` with a genuine rollback-tested `v2 -> v3` migration; decouples `Habit` from `ResolutionSchedule`; preserves multi-slot logs in `ActivityConsistencyCalculator`; and raises verified test coverage from `73` to **`87` passing tests (`0` failures, `0` skipped, `0` analyzer issues)**.

---

## 2. Audit Findings Addressed

| Audit Finding | Severity | Resolution in Phase 5.1.1 |
|---|---|---|
| Missing source-key upsert, batch idempotency, future cancellation & overdue queries | High | Added `upsertTaskBySourceKey`, `ensureTasksIdempotently`, `cancelUnfinishedFutureTasks`, `getOverdueUnfinishedTasks` |
| `completed`/`partial` -> `inProgress` allowed without `isReversal` / log check | Medium | Required `isReversal: true`, updated `requiresActivityLog` with `from` status, added `assertValidReversalWithHistory` |
| Startup timezone race (`UTC` default mixed with OS local date) + no resume refresh | Medium | Added pre-`runApp` IANA bootstrap in `main.dart`, UTC/local alignment in `SystemAppClock`, `AppTimezoneCoordinator`, and `AppLifecycleListener` in `app.dart` |
| Missing SQLite `CHECK` constraints, self-FK on `supersedes_log_id`, and Habit validation | Medium | Upgraded schema to `v3` (`_migrateV2ToV3`), added `HabitValidator`, repo cycle/chain checks, and `getPauseHistoryForHabits` |
| Migration failure rollback (Scenario G) untested; `SchemaVerifier` blocked | Medium | Added `v2_schema_snapshot.dart`, `v2 -> v3` test, and genuine Scenario G mid-migration failure rollback test (`SchemaVerifier` documented `NOT VERIFIED`) |
| `Habit` cross-feature import of `ResolutionSchedule` | Low | Extracted shared `WeekdayMask` into `lib/core/utils/weekday_mask.dart` |
| `ActivityConsistencyCalculator` collapsing same-day slots & unbounded `getActivityHistory` | Medium | Preserved distinct `(localDate, slotIndex)` entries in `ActivityConsistencyCalculator`; added optional date/limit bounds to `DailyScheduleSyncPort.getActivityHistory` |

---

## 3. Files Modified and Added (Responsibilities)

### Core Utilities & App Bootstrap
- **`lib/core/utils/weekday_mask.dart`** *(new)*: Pure ISO weekday bitmask helpers (`WeekdayMask`) shared across features.
- **`lib/core/utils/timezone_service.dart`**: Added `TimezoneResolutionResult` (`ianaTimezone`, `isFallback`) and `resolveLocalIanaTimezone()`.
- **`lib/core/utils/clock.dart`**: Added `hasResolvedTimezone`, `isUsingFallbackTimezone`, `applyResolution`, and injectable clock builders; keeps `todayLocal()` consistent with UTC while unresolved or using `'UTC'` fallback.
- **`lib/main.dart`**: Pre-resolves device IANA timezone cleanly before `runApp` via `ProviderScope` override (`systemAppClockProvider`), avoiding startup UI races.
- **`lib/app/app.dart`**: Converted to `ConsumerStatefulWidget` registering `AppLifecycleListener(onResume: ...)` to trigger `appTimezoneCoordinatorProvider.refresh()`.

### Database Schema (`v3`)
- **`lib/core/database/tables/daily_tasks_table.dart`**: Added `status` enum `CHECK`, `local_date LIKE '____-__-__'`, and non-empty `timezone` `CHECK`.
- **`lib/core/database/tables/activity_logs_table.dart`**: Added `event_type` enum `CHECK`, `logged_local_date LIKE '____-__-__'`, non-empty `timezone`, `CHECK (supersedes_log_id IS NULL OR supersedes_log_id != id)`, and `FOREIGN KEY (supersedes_log_id) REFERENCES activity_logs (id)`.
- **`lib/core/database/tables/habits_table.dart`**: Added `category` / `recurrence_type` / `pre_archive_status` enum `CHECK`s, ISO date checks, `custom_interval` non-null `interval_days >= 1` rule, and non-empty `timezone`.
- **`lib/core/database/tables/habit_pause_history_table.dart`**: Added ISO date checks, paired resume nullability rule, `resumed_at >= paused_at`, and `resumed_local_date >= paused_local_date`.
- **`lib/core/database/app_database.dart`**: Bumped `schemaVersion => 3`, preserved `_migrateV1ToV2`, and added transactional `_migrateV2ToV3()`.

### Daily Accountability, Habits & Resolutions
- **`lib/features/daily_accountability/domain/entities/daily_task.dart`** & **`daily_accountability_mappers.dart`**: Added `deletedAtUtcMillis` / `isDeleted` mapping for safe soft-cancellation.
- **`lib/features/daily_accountability/domain/repositories/daily_accountability_repository.dart`**: Added `DailyTaskUpsertOutcome`, `DailyTaskBatchSyncResult`, `upsertTaskBySourceKey`, `ensureTasksIdempotently`, `cancelUnfinishedFutureTasks`, and `getOverdueUnfinishedTasks`.
- **`lib/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart`** & **`drift_daily_accountability_repository.dart`**: Transactional key-safe upsert/batch operations preserving existing IDs/resolved tasks/`activity_logs`, soft-delete cancellation, overdue bounded query, async validation guards, and `supersedes_log_id` cycle/existence checks.
- **`lib/features/daily_accountability/domain/policies/daily_task_lifecycle_policy.dart`**: Required `isReversal: true` for resolved -> `inProgress`, aligned `requiresActivityLog`, and added `assertValidReversalWithHistory`.
- **`lib/features/habits/domain/validators/habit_validator.dart`** *(new)*: Pure domain validation for `Habit` and `HabitPauseRecord`.
- **`lib/features/habits/domain/entities/habit.dart`**, **`habit_repository.dart`**, **`habit_local_datasource.dart`**, **`drift_habit_repository.dart`**: Replaced `ResolutionSchedule` dependency with `WeekdayMask`, enforced `HabitValidator` at repository boundaries, and added bulk `getPauseHistoryForHabits`.
- **`lib/features/resolutions/domain/entities/resolution_schedule.dart`**, **`daily_schedule_sync_port.dart`**, **`activity_consistency_calculator.dart`**, **`resolution_providers.dart`**, **`resolution_detail_provider.dart`**: Shared `WeekdayMask`, bounded `getActivityHistory`, added `AppTimezoneCoordinator`, and preserved multi-slot entries in `ActivityConsistencyCalculator`.

### Tests
- **`test/core/database/v2_schema_snapshot.dart`** *(new)*, **`test/core/database/app_database_migration_test.dart`**
- **`test/core/utils/timezone_service_test.dart`**
- **`test/features/daily_accountability/domain/policies/daily_task_lifecycle_policy_test.dart`**, **`drift_daily_accountability_repository_test.dart`**
- **`test/features/habits/domain/services/habit_recurrence_evaluator_test.dart`**, **`drift_habit_repository_test.dart`**
- **`test/features/resolutions/domain/calculators/progress_calculators_test.dart`**, **`resolution_usecases_test.dart`**

---

## 4. Repository Contract Changes

1. **`upsertTaskBySourceKey(DailyTask)` -> `Future<DailyTaskUpsertOutcome>`:** Queries active (`deleted_at IS NULL`) rows by `(sourceType, sourceId, localDate, slotIndex)` inside a transaction; inserts missing rows, updates plan metadata on unfinished rows while preserving original `id` and `createdAtUtcMillis`, and skips overwriting resolved (`completed`, `partiallyCompleted`, `intentionallySkipped`, `missed`) tasks or `activity_logs`. (`saveOrUpdateTask` remains intact for explicit PK callers/existing tests.)
2. **`ensureTasksIdempotently(List<DailyTask>)` -> `Future<DailyTaskBatchSyncResult>`:** Deterministically deduplicates in-batch keys (`putIfAbsent`), runs atomically in `_db.transaction`, and returns `insertedCount`, `updatedCount`, `preservedCount`, and persisted `tasks`.
3. **`cancelUnfinishedFutureTasks({sourceType, sourceId, fromDate, nowUtcMillis})` -> `Future<int>`:** Soft-deletes (`deleted_at = nowUtcMillis`) only `not_started` / `in_progress` rows on `>= fromDate`, preserving completed/historical tasks and **preserving all `activity_logs`** (avoiding destructive `ON DELETE CASCADE` on reverted future tasks).
4. **`getOverdueUnfinishedTasks({beforeDate, limit, offset})` -> `Future<List<DailyTask>>`:** Bounded, read-only query hitting `idx_daily_tasks_date_status` (`local_date < beforeDate AND status IN ('not_started', 'in_progress')`).
5. **`HabitRepository.getPauseHistoryForHabits(Set<String>)`:** Single SQL `IN` lookup grouping pause windows per habit ID for Phase 5.2 task generation.

---

## 5. Lifecycle Policy Corrections

- `_canTransitionFromResolved` in `DailyTaskLifecyclePolicy` now requires `isReversal == true` (in addition to `taskDate == today`) when transitioning `completed` or `partiallyCompleted` back to `inProgress`, and rejects direct `intentionallySkipped` / `missed` -> `inProgress`.
- `requiresActivityLog({DailyTaskStatus? from, required DailyTaskStatus to, bool isReversal = false})` returns `true` whenever `isReversal` is set OR `from != null && from.isResolved && to.isUnfinished`, keeping `canTransition` and `requiresActivityLog` consistent.
- `assertValidReversalWithHistory` ensures reversals require a single `isCurrent` non-`reverted` `ActivityLog` for that task.

---

## 6. Timezone Architecture Changes

- **Single Source of Truth:** `SystemAppClock` distinguishes explicit/device IANA resolution (`hasResolvedTimezone == true && !isUsingFallbackTimezone`) from `'UTC'` fallback/uninitialized state (`todayLocal()` uses UTC instant dates when running under `'UTC'` fallback rather than mixing `'UTC'` with local OS dates).
- **Startup & Resume:** `main()` resolves initial IANA timezone prior to `runApp` (catching platform errors safely -> `'UTC'`), while `ResolutionAssistantApp` retains `appTimezoneInitProvider` (for widget tests & deferred callers) and attaches an `AppLifecycleListener` calling `AppTimezoneCoordinator.refresh()` on `onResume` with in-flight deduplication and zero polling timers.
- **Limitation:** Android runtime behavior depends on `AppLifecycleState.resumed` firing when switching back to the app after OS timezone changes; background-service timezone broadcast hooks are out of scope before Notifications (Phase 6).

---

## 7. Database Constraints and Migration Details (`v3`)

- Incremented `AppDatabase.schemaVersion` from `2` to `3` without altering `v1` tables or modifying `_migrateV1ToV2`.
- `_migrateV2ToV3()` recreates `daily_tasks`, `activity_logs`, `habits`, and `habit_pause_history` cleanly inside the `onUpgrade` transaction while `PRAGMA foreign_keys = ON` remains enabled (staging child tables into temporary backup tables during table replacement, inserting `activity_logs` in chronological `occurred_at, created_at` order for `supersedes_log_id` self-FK validity, dropping temporary backups, and recreating all 7 `v2` indexes).
- Verified upgrades: `v1 -> v3` (empty and populated) and `v2 -> v3` (populated `v1` + `v2` rows + `supersedes_log_id` links + `v3` constraint enforcement + close/reopen persistence).

---

## 8. Habit Boundary Corrections

- Extracted weekday bitmask constants and helpers (`monday..sunday`, `allDays`, `maskForWeekday`, `matchesDate`) to `lib/core/utils/weekday_mask.dart`.
- `Habit` now uses `WeekdayMask.matchesDate(...)` with zero imports from `lib/features/resolutions/`.
- `ResolutionSchedule` delegates `maskForWeekday` and constants to `WeekdayMask`, maintaining 100% API compatibility.

---

## 9. Consistency Calculator Corrections

- `ActivityConsistencyCalculator` now deduplicates `(localDate, slotIndex)` entries into per-date ordered lists (`Map<LocalDate, List<ActivityLogSummary>>`) instead of overwriting earlier same-day slots.
- Multi-slot scheduled days count each resolved slot independently in `eligibleCount` and `completedCount` (while `BR-08` still excludes unresolved `today` slots and `partiallyCompleted` never receives fractional credit).
- `DailyScheduleSyncPort.getActivityHistory` now accepts `{LocalDate? fromDate, LocalDate? toDateInclusive, int limit = 500}` bounded defaults (`resolution_detail_provider.dart` passes `resolution.startDate..today`).

---

## 10. Migration Rollback Verification

- Added **Scenario G** in `test/core/database/app_database_migration_test.dart`: initializes a genuine `v2` SQLite file with pre-existing `resolutions`, `daily_tasks`, `habits`, and a `v2`-legal `habit_pause_history` row whose inverted `resumed_local_date < paused_local_date` violates the new `v3` `CHECK` constraint near step 14 of `_migrateV2ToV3` (after `daily_tasks` and `activity_logs` have already been rebuilt inside the transaction).
- Opening `AppDatabase` (`v3`) throws `SqliteException`; probing via raw `NativeDatabase.setup` confirms `PRAGMA user_version == 2`, zero leftover `_v3` or `_migration_*_backup` tables, and 100% original `v2` rows intact; repairing that row allows subsequent clean migration to `v3`.

---

## 11. File Size & Modularity Report (Phase 5.1.1 Changed/Added Dart Files)

| File | Lines | Notes |
|---|---:|---|
| `lib/core/database/app_database.dart` | 356 | 301–400: includes `v2 -> v3` DDL migration strings |
| `lib/features/resolutions/presentation/providers/resolution_providers.dart` | 309 | 301–400: feature provider registry + timezone coordinator |
| `lib/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart` | 303 | 301–400: CRUD + transactional upsert/cancel/chain queries |
| `lib/features/resolutions/domain/calculators/activity_consistency_calculator.dart` | 216 | 200–300: healthy |
| `lib/features/daily_accountability/data/repositories/drift_daily_accountability_repository.dart` | 195 | < 200 |
| `lib/features/habits/domain/entities/habit.dart` | 195 | < 200 |
| `lib/features/daily_accountability/domain/policies/daily_task_lifecycle_policy.dart` | 173 | < 200 |
| `lib/features/habits/data/repositories/drift_habit_repository.dart` | 139 | < 200 |
| `lib/features/resolutions/domain/entities/resolution_schedule.dart` | 128 | < 200 |
| `lib/features/daily_accountability/domain/entities/daily_task.dart` | 111 | < 200 |
| `lib/core/utils/clock.dart` | 107 | < 200 |
| `lib/features/daily_accountability/domain/repositories/daily_accountability_repository.dart` | 101 | < 200 |
| `lib/features/daily_accountability/data/mappers/daily_accountability_mappers.dart` | 95 | < 200 |
| `lib/features/habits/domain/validators/habit_validator.dart` | 91 | < 200 |
| `lib/features/habits/data/datasources/habit_local_datasource.dart` | 89 | < 200 |
| `lib/features/resolutions/presentation/providers/resolution_detail_provider.dart` | 89 | < 200 |
| `lib/core/utils/timezone_service.dart` | 78 | < 200 |
| `lib/core/database/tables/habits_table.dart` | 51 | < 200 |
| `lib/features/resolutions/domain/ports/daily_schedule_sync_port.dart` | 51 | < 200 |
| `lib/app/app.dart` | 51 | < 200 |
| `lib/core/database/tables/activity_logs_table.dart` | 42 | < 200 |
| `lib/core/database/tables/daily_tasks_table.dart` | 40 | < 200 |
| `lib/features/habits/domain/repositories/habit_repository.dart` | 37 | < 200 |
| `lib/core/database/tables/habit_pause_history_table.dart` | 28 | < 200 |
| `lib/main.dart` | 24 | < 200 |
| `lib/core/utils/weekday_mask.dart` | 21 | < 200 |

*(Generated `lib/core/database/app_database.g.dart` remains `14,119` lines.)*

---

## 12. Security & Reliability Considerations

- Soft-deletion (`deleted_at`) on `cancelUnfinishedFutureTasks` protects historical `activity_logs` from unintended `ON DELETE CASCADE` wipeouts on reverted future tasks.
- Self-referential FK (`FOREIGN KEY (supersedes_log_id) REFERENCES activity_logs (id)`), `CHECK (supersedes_log_id != id)`, and datasource cycle detection prevent broken or cyclic activity log chains.
- `android:allowBackup="false"` remains intact without falsely equating backup exclusion with SQLite encryption.

---

## 13. Exact Test Results

- Command: `flutter test --timeout 30s` (`TEST_EXIT=0`)
- Result: **`87` passed, `0` failed, `0` skipped** (`14` new Phase 5.1.1 tests added atop `73` existing tests; zero assertions weakened or skipped).
- Key scenarios verified: source-key idempotency, batch deduplication/rollback, multi-slot & cross-source tasks, log-preserving soft-cancellation, overdue bounded queries, cycle/self-ref rejection, `completed`/`partial` -> `inProgress` reversal alignment, missing/reverted history guard, leap-day & year boundaries, mocked `flutter_timezone` success/`PlatformException`/abbreviation fallback & `AppTimezoneCoordinator` refresh, `HabitValidator` & bulk pause lookup, multi-slot consistency math, `v1 -> v3` & `v2 -> v3` migrations, and Scenario G rollback.

---

## 14. Analyzer & Formatting Results

- `dart format .`: **`Formatted 121 files (1 changed) in 1.78 seconds.`** (exit `0`; verified clean afterward)
- `flutter analyze`: **`No issues found! (ran in 6.4s)`** (exit `0`)
- `dart run build_runner build --delete-conflicting-outputs`: **`Built with build_runner/aot in 19s; wrote 162 outputs.`** (exit `0`)

---

## 15. Known Limitations

- **Drift `SchemaVerifier`:** Remains **NOT VERIFIED** because locked `drift_dev 2.34.0` vs `drift 2.34.4` cannot compile `schema dump` / `SchemaVerifier` under `drift3_preview`. Genuine temp-file SQLite snapshot migration tests (`v1_schema_snapshot.dart` and `v2_schema_snapshot.dart`) remain the active verification path.
- **Android Runtime:** Physical Android device / emulator verification of `flutter_timezone` native Kotlin/Java integration was **NOT VERIFIED** (no local Android SDK/emulator on Windows host).
- **Exact ISO Calendar Validity in SQL `CHECK`:** `LIKE '____-__-__'` validates 10-character hyphenated shape at SQLite level while full calendar validity (`Feb 29` leap rules) lives in `LocalDate.parse` (`dart` domain).

---

## 16. Deferred Issues

- Full Phase 5.2 Task Generation Engine, automated overdue-to-`missed` rollover execution, `DriftDailyScheduleSyncAdapter` replacing `_NoopDailyScheduleSyncPort`, Today UI (`/today`), Notifications, Habit UI, and cloud auth/sync.
- Extracting shared Monday-week-start bucketing utility (`weekStartMonday`) when Phase 5.2 implements `FlexibleWeeklyProgress` aggregation alongside `ActivityConsistencyCalculator`.

---

## 17. Phase 5.2 Readiness Assessment

- **Repository ready for Phase 5.2?** **Yes.**
- **Idempotent task persistence contracts ready?** **Yes** (`upsertTaskBySourceKey`, `ensureTasksIdempotently`, `cancelUnfinishedFutureTasks`, `getOverdueUnfinishedTasks`).
- **Timezone handling sufficiently deterministic?** **Yes on host/mocked tests** (with pre-`runApp` resolution + UTC fallback isolation + `AppLifecycleListener` refresh; Android device runtime remains unverified until an Android target is available).
- **Task lifecycle policy internally consistent?** **Yes** (`canTransition`, `requiresActivityLog`, and `assertValidReversalWithHistory` agree).
- **Migration integrity sufficiently tested?** **Yes** (`v1 -> v3`, `v2 -> v3`, and Scenario G forced-failure rollback verified on real SQLite files).
- **Any high-priority blockers still open?** **None.**

---

## Final Verdict

**1. COMPLETE WITH LIMITATIONS — Main issues resolved, clearly documented environment/tooling limitations (`drift_dev SchemaVerifier` and physical Android emulator testing) remain.**
