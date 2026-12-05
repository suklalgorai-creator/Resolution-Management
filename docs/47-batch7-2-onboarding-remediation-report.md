# Batch 7.2 — Onboarding Remediation Report (Idempotency, Restart Safety & Regression Tests)

**Date:** 2026-12-05  
**Scope:** Remediation of Batch 7.1 Defects **A** and **B** within approved constraints (zero new dependencies, zero new Drift migrations/`schemaVersion => 4`, zero new preference keys).  
**Verdict:** **`COMPLETE WITH CONDITIONS`** (**Defect A** fixed and verified with regression tests; **Defect B** restart-restoration remains **UNRESOLVED / BLOCKED PENDING OWNER APPROVAL** under current no-key / no-schema constraints; physical Android cold-start verification remains **UNVERIFIED** on this Windows host).

---

## 1. Defects & Root Causes

### Defect A — Resolution Duplicate on Post-Commit Sync Failure (**FIXED**)
- **Root Cause:** In [`CreateOrSaveDraft`](../lib/features/resolutions/domain/usecases/create_or_save_draft.dart#L239-L256), `_repository.saveResolution(...)` committed the `Resolution`, initial `ResolutionSchedule`, milestones, and audit log before `ResolutionUseCaseHelpers.syncActiveTasksAndReminders(...)` ran outside that transaction. Meanwhile, [`OnboardingFlowController.saveResolutionAndContinue()`](../lib/features/onboarding/presentation/providers/onboarding_providers.dart) generated a new `uuid.v7()` inside each invocation and cleared/skipped setting `savedResolutionId` on catch. If DB commit succeeded and daily task sync threw, retrying generated a new ID and inserted a duplicate `Resolution`.
- **Contrast with Habits:** [`HabitActionController.saveHabit()`](../lib/features/habits/presentation/providers/habit_action_controller.dart#L89-L140) wraps both `repo.saveHabit(habit)` and `syncPort.syncHabitFromDate(...)` inside `repo.runInTransaction(...)` and preserves `existing?.id`.

### Defect B — Partial Onboarding Lost After Force-Close / App Restart (**UNRESOLVED — BLOCKED BY CONSTRAINTS**)
- **Root Cause:** `savedResolutionId`, `savedResolutionTitle`, and `savedHabit` are stored solely in volatile RAM (`OnboardingState`). When a user saves a Resolution on Step 3 (or Habit on Step 4) and force-closes before completing onboarding (`app.onboarding_completed` still `false`), Drift retains the committed records, onboarding restarts from Welcome (`currentStep == 0`), Setup Complete does not restore the prior items, and re-entering the same details creates new rows.
- **Why Current Infrastructure Cannot Safely Restore Partial Onboarding:**
  1. `Resolutions` ([`resolutions_table.dart`](../lib/core/database/tables/resolutions_table.dart)) and `Habits` ([`habits_table.dart`](../lib/core/database/tables/habits_table.dart)) contain no `origin` / `created_during_onboarding` column.
  2. [`AppPreferencesStore`](../lib/core/preferences/app_preferences.dart) exposes only two approved keys: `'app.theme_mode'` and `'app.onboarding_completed'`.
  3. Inferring ownership from titles, timestamps, creation order, or `active`/`draft` status would misidentify pre-existing user records from earlier builds as onboarding-created items.

---

## 2. Idempotency Design Implemented (Defect A)

Updated [`OnboardingState`](../lib/features/onboarding/presentation/providers/onboarding_state.dart) and [`OnboardingFlowController.saveResolutionAndContinue()`](../lib/features/onboarding/presentation/providers/onboarding_providers.dart) without altering `CreateOrSaveDraft` or non-onboarding resolution flows:
1. **Stable Candidate ID:** Generates `pendingResolutionId` once before saving and retains it in `OnboardingState` across pre-commit and post-commit failures.
2. **Pre-Call Existence Check:** Checks `resolutionRepositoryProvider.getById(targetResolutionId)` before invoking `CreateOrSaveDraft` so an already-committed row can never trigger a second `CreateResolutionCommand`.
3. **Three Distinct Outcomes:**
   - **Pre-commit DB failure (`persisted == null`):** Retains `pendingResolutionId`, leaves `savedResolutionId == null` and `resolutionNeedsSyncRetry == false`, stays on Step 3, surfaces `"Could not save your resolution before committing ... Please try again."` Retry reuses the identical ID.
   - **Post-commit sync failure (`persisted != null`, sync threw):** Retains `pendingResolutionId`, sets `savedResolutionId = persisted.id`, `savedResolutionTitle = persisted.title`, `resolutionNeedsSyncRetry = true`, stays on Step 3, keeps `onboardingCompleted == false`, and surfaces `"Resolution was saved, but scheduling daily tasks failed. Tap Save & Continue to retry syncing."` Unchanged retry runs `ResolutionUseCaseHelpers.syncActiveTasksAndReminders(...)` directly with zero duplicate rows/audit events; edited retry updates in-place via `EditResolution`.
   - **Full success:** Commits + syncs daily tasks, sets `resolutionNeedsSyncRetry = false`, and advances to Step 4.

---

## 3. Restart-Restoration Decision, Proposed Solution & Required Owner Approval (Defect B)

Per Batch 7.2 constraints, **no unauthorized preference keys or Drift schema changes were introduced**. Partial restart restoration remains **explicitly unresolved**.
1. **Why Current Infrastructure Blocks It:** No durable onboarding session identifier exists in SQLite (`v4`) or `AppPreferencesStore`.
2. **Smallest Proposed Durable Solution:** Store two optional nullable string IDs in `AppPreferencesStore` / `SharedPreferences`: e.g. `app.onboarding_draft_resolution_id` and `app.onboarding_draft_habit_id` (updated when Step 3/4 saves, cleared upon `setOnboardingCompleted(true)`, and read safely during `OnboardingFlowController.build()` via `getById` / `getHabitById` only while `!onboardingCompleted`).
3. **Change Required:** **Two new `SharedPreferences` keys** in `AppPreferencesStore` (**zero Drift schema migration**, **zero new packages**).
4. **Risks & Existing-User Migration Implications:** Minimal and reversible; pre-existing users upgrading to Batch 7 have `null` draft keys, so none of their pre-existing Resolutions or Habits are touched, altered, or misattributed. If an onboarding draft Resolution is paused/deleted externally before completing onboarding, `getById` safely ignores missing IDs.
5. **Exact Owner Decision Required:** **Approve adding two scoped `SharedPreferences` keys (`app.onboarding_draft_resolution_id` & `app.onboarding_draft_habit_id`) to `AppPreferencesStore` (no DB migration) so force-closed partial onboarding restores Step 3/4 records without duplicating rows or claiming pre-existing user data.**

---

## 4. Files Changed & Line Counts (< 400 lines)
- [`lib/core/preferences/app_preferences.dart`](../lib/core/preferences/app_preferences.dart) — **118 lines** (optional `instanceLoader` hook in `SharedPreferencesAppPreferencesStore.create()` for clean startup-failure testing).
- [`lib/features/onboarding/presentation/providers/onboarding_state.dart`](../lib/features/onboarding/presentation/providers/onboarding_state.dart) — **142 lines** (added `pendingResolutionId` and `resolutionNeedsSyncRetry`).
- [`lib/features/onboarding/presentation/providers/onboarding_providers.dart`](../lib/features/onboarding/presentation/providers/onboarding_providers.dart) — **377 lines** (retry-safe `saveResolutionAndContinue()` distinguishing pre-commit vs post-commit sync failure).
- [`test/features/onboarding/presentation/providers/onboarding_idempotency_test.dart`](../test/features/onboarding/presentation/providers/onboarding_idempotency_test.dart) — **317 lines** (Defect A pre-commit failure, post-commit sync failure + unchanged/edited retry, zero duplicate rows, restart isolation + zero misattribution of pre-existing user records).
- [`test/features/onboarding/presentation/providers/first_launch_gate_test.dart`](../test/features/onboarding/presentation/providers/first_launch_gate_test.dart) — **301 lines** (added all 8 protected-route redirects pre-completion + post-completion deep-link verification).
- [`test/core/preferences/app_preferences_and_theme_test.dart`](../test/core/preferences/app_preferences_and_theme_test.dart) — **170 lines** (added `create()` failure fallback, `getBool` exception recovery, `setBool` returning `false` throws `StateError`).

---

## 5. Verification Results (Observed After Final Edit)
- **Formatting:** `dart format --output=none --set-exit-if-changed .` → `Formatted 243 files (0 changed) in 3.66 seconds.` (`FORMAT_EXIT=0`).
- **Static Analysis:** `flutter analyze --no-pub` → `No issues found! (ran in 23.0s)` (`ANALYZE_EXIT=0`).
- **Focused Tests:** `flutter test --timeout 30s --no-pub test/features/onboarding/ test/core/preferences/ test/features/resolutions/domain/usecases/resolution_usecases_test.dart` → `00:22 +18: All tests passed!` (`FOCUSED_EXIT=0`).
- **Full Test Suite:** `flutter test --timeout 30s --no-pub` → `02:25 +176: All tests passed!` (`FULL_TEST_EXIT=0`, 0 failures, 0 skipped assertions).
- **Schema, Dependency & Preference-Key Audit:**
  - Preference keys in `lib/core/preferences/app_preferences.dart`: strictly `app.theme_mode` and `app.onboarding_completed` only.
  - `git diff -- lib/core/database/`: empty; `AppDatabase.schemaVersion => 4`.
  - `git diff pubspec.yaml`: zero new dependencies beyond Batch 6 (`shared_preferences: ^2.5.6`).
- **5-Tab Navigation & `/today`:** Preserved and verified passing (`widget_test.dart`).
- **Android Runtime Verification:** **UNVERIFIED / BLOCKED ON HOST** (`flutter devices --no-version-check` lists Windows, Chrome, and Edge only).

---

## 6. Updated Task Register Status
- Updated `T-036` in [`docs/43-master-project-task-register.md`](43-master-project-task-register.md) referencing `docs/47` and remaining Defect B + Android verification conditions; project counts remain unchanged (`COMPLETE: 23 | COMPLETE WITH CONDITIONS: 10 | PARTIALLY COMPLETE: 2 | NOT STARTED: 24 | BLOCKED: 5 | NEEDS REVIEW: 0`, `35.9%` verified / `49.2%` weighted).
- **Stopped after Batch 7.2 awaiting explicit owner review on Defect B.**
