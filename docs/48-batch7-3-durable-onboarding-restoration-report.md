# Batch 7.3 — Durable Onboarding Draft Restoration Report

**Date:** 2026-12-05  
**Scope:** Batch 7.3 — Reliable cross-restart restoration of onboarding-created Resolution and Habit drafts using the two owner-approved `SharedPreferences` keys (`app.onboarding_draft_resolution_id` and `app.onboarding_draft_habit_id`), without new dependencies or Drift schema changes.  
**Verdict:** **`COMPLETE WITH CONDITIONS`** (durable draft persistence, independent startup restoration, post-commit sync recovery across restart, safe completion cleanup, `dart format`, `flutter analyze`, and `181/181` tests pass; physical Android cold-start/force-close verification remains **UNVERIFIED** on this Windows host).

---

## 1. Root Cause & Persistence Design
- **Root Cause:** Committed onboarding Resolutions/Habits persisted in SQLite (`v4`), while their IDs existed solely in volatile `OnboardingState`. A force-close before onboarding completion discarded those references, preventing Step 7 summary restoration and allowing duplicate creation if steps were repeated.
- **Approved Keys Added to [`AppPreferencesStore`](../lib/core/preferences/app_preferences.dart):**
  - `app.onboarding_draft_resolution_id` (`getOnboardingDraftResolutionId`, `setOnboardingDraftResolutionId`)
  - `app.onboarding_draft_habit_id` (`getOnboardingDraftHabitId`, `setOnboardingDraftHabitId`)
  - `clearOnboardingDraftIds()` clears both keys independently and surfaces errors if either removal fails.
  - `setOnboardingCompleted(false)` clears stale draft IDs so future sessions remain isolated.
- **Resolution Draft Safeguards ([`onboarding_providers.dart`](../lib/features/onboarding/presentation/providers/onboarding_providers.dart), [`onboarding_save_helpers.dart`](../lib/features/onboarding/presentation/providers/onboarding_save_helpers.dart)):**
  - Generates `pendingResolutionId` once, writes `app.onboarding_draft_resolution_id`, and **verifies the preference write succeeded before calling `CreateOrSaveDraft`**.
  - On preference write failure: aborts DB write, stays on Step 3, displays an actionable error, and retries with the same candidate ID.
  - Queries `resolutionRepositoryProvider.getById(targetResolutionId)` before creation; never infers ownership from generic queries.
- **Habit Draft Safeguards ([`habit_action_controller.dart`](../lib/features/habits/presentation/providers/habit_action_controller.dart), [`onboarding_providers.dart`](../lib/features/onboarding/presentation/providers/onboarding_providers.dart)):**
  - Extended `HabitActionController.saveHabit` with optional `habitId` parameter (`id: existing?.id ?? habitId ?? uuid.v7()`), preserving all existing callers.
  - Persists `app.onboarding_draft_habit_id` before DB creation and verifies via `getHabitById(targetHabitId)`, preserving only approved recurrences (`Daily`, `Selected Weekdays`, `Custom Interval`).

---

## 2. Startup Restoration & Completion Cleanup Flow
- **Zero-Flash Startup Restoration ([`onboarding_draft_restoration.dart`](../lib/features/onboarding/presentation/providers/onboarding_draft_restoration.dart), [`onboarding_screen.dart`](../lib/features/onboarding/presentation/screens/onboarding_screen.dart)):**
  - `OnboardingFlowController.build()` reads preloaded draft IDs synchronously; when both are null, `isRestoringDrafts == false` immediately (zero spinner on fresh installs).
  - When any draft ID exists, `isRestoringDrafts: true` triggers single-flight `restoreSavedDrafts()`, showing a loading card until exact `getById()` and `getHabitById()` lookups complete independently.
  - Post-commit Resolution sync failures followed by restart detect zero active tasks for `restoredRes.id` (`getTasksForSourceInRange`) and set `resolutionNeedsSyncRetry = true`, allowing retry synchronization on the identical ID without inserting a duplicate row.
  - Stale IDs pointing to deleted/missing records are safely cleared without crashing or touching unrelated user data, enabling controlled retry with newly persisted IDs.
- **Completion & Safe Cleanup ([`onboarding_gate_provider.dart`](../lib/features/onboarding/presentation/providers/onboarding_gate_provider.dart)):**
  - `completeOnboarding()` awaits `setOnboardingCompleted(true)` and updates `state = true` **before** calling `clearOnboardingDraftIds()` (for both `Go to Today` and `Skip`).
  - Cleanup failures after completion never block or revert `/today`, never delete actual Resolution/Habit records, and expose `retryDraftCleanup()` safely.

---

## 3. Files Changed & Line Counts (< 400 lines)
- [`lib/core/preferences/app_preferences.dart`](../lib/core/preferences/app_preferences.dart) — **228 lines** (`app.onboarding_draft_resolution_id`, `app.onboarding_draft_habit_id`, safe cleanup).
- [`lib/features/habits/presentation/providers/habit_action_controller.dart`](../lib/features/habits/presentation/providers/habit_action_controller.dart) — **143 lines** (optional `habitId` override in `saveHabit`).
- [`lib/features/onboarding/presentation/providers/onboarding_state.dart`](../lib/features/onboarding/presentation/providers/onboarding_state.dart) — **156 lines** (`isRestoringDrafts`, `pendingHabitId`, clear helpers).
- [`lib/features/onboarding/presentation/providers/onboarding_gate_provider.dart`](../lib/features/onboarding/presentation/providers/onboarding_gate_provider.dart) — **64 lines** (`OnboardingGateNotifier` + retryable post-completion draft cleanup).
- [`lib/features/onboarding/presentation/providers/onboarding_draft_restoration.dart`](../lib/features/onboarding/presentation/providers/onboarding_draft_restoration.dart) — **149 lines** (independent exact-ID restoration + sync-retry detection).
- [`lib/features/onboarding/presentation/providers/onboarding_save_helpers.dart`](../lib/features/onboarding/presentation/providers/onboarding_save_helpers.dart) — **115 lines** (extracted Resolution save/retry/edit persistence logic).
- [`lib/features/onboarding/presentation/providers/onboarding_providers.dart`](../lib/features/onboarding/presentation/providers/onboarding_providers.dart) — **395 lines** (`OnboardingFlowController` orchestrating restoration and pre-DB ID persistence).
- [`lib/features/onboarding/presentation/screens/onboarding_screen.dart`](../lib/features/onboarding/presentation/screens/onboarding_screen.dart) — **278 lines** (`isRestoringDrafts` loading state preventing premature empty/wrong step flash).
- **Regression Tests Added / Updated:**
  - [`test/core/preferences/app_preferences_and_theme_test.dart`](../test/core/preferences/app_preferences_and_theme_test.dart) — **279 lines**
  - [`test/features/onboarding/presentation/providers/first_launch_gate_test.dart`](../test/features/onboarding/presentation/providers/first_launch_gate_test.dart) — **331 lines**
  - [`test/features/onboarding/presentation/providers/onboarding_cleanup_test.dart`](../test/features/onboarding/presentation/providers/onboarding_cleanup_test.dart) — **243 lines**
  - [`test/features/onboarding/presentation/providers/onboarding_idempotency_test.dart`](../test/features/onboarding/presentation/providers/onboarding_idempotency_test.dart) — **319 lines**
  - [`test/features/onboarding/presentation/providers/onboarding_restoration_test.dart`](../test/features/onboarding/presentation/providers/onboarding_restoration_test.dart) — **394 lines**

---

## 4. Verification Results (Observed After Final Edit)
- **Formatting:** `dart format --output=none --set-exit-if-changed .` → `Formatted 248 files (0 changed) in 3.25 seconds.` (`FORMAT_EXIT=0`).
- **Static Analysis:** `flutter analyze --no-pub` → `No issues found! (ran in 9.6s)` (`ANALYZE_EXIT=0`).
- **Focused Tests (`onboarding/`, `preferences/`, `resolutions/`, `habits/`, `habit_lifecycle_providers_test.dart`):** `01:00 +82: All tests passed!` (`FOCUSED_EXIT=0`).
- **Full Test Suite:** `flutter test --timeout 30s --no-pub` → `02:24 +181: All tests passed!` (`FULL_TEST_EXIT=0`, 0 failures, 0 skipped assertions).
- **Schema, Dependency & Key Audit:**
  - Preference keys verified in `lib/core/preferences/app_preferences.dart`: `app.theme_mode`, `app.onboarding_completed`, `app.onboarding_draft_resolution_id`, `app.onboarding_draft_habit_id` only.
  - `git diff -- lib/core/database/`: empty; `AppDatabase.schemaVersion => 4`.
  - `git diff pubspec.yaml`: zero new dependencies beyond Batch 6 (`shared_preferences: ^2.5.6`).
  - `/today` default landing route & 5-tab `StatefulShellRoute.indexedStack` intact (`widget_test.dart`).
- **Android Runtime:** **UNVERIFIED** (`flutter devices --no-version-check` reports Windows, Chrome, and Edge only).

---

## 5. Task Register & Stop Condition
- Updated `T-036` in [`docs/43-master-project-task-register.md`](43-master-project-task-register.md) referencing `docs/48` (remaining condition: physical Android device/emulator verification).
- **Stopped after Batch 7.3** awaiting owner review before starting any new batch.
