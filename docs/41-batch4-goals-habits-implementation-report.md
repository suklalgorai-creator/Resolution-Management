# Batch 4 — Goals & Habits Stitch-Aligned Implementation Report

**Date:** 2026-12-04  
**Scope:** Batch 4 (`Goals` listing with `Resolutions | Habits` subsection, `Resolution Detail`, `Create/Edit Goal`, and scoped `Habits` management + lifecycle integration) from [`docs/36-stitch-to-flutter-implementation-blueprint.md`](36-stitch-to-flutter-implementation-blueprint.md).  
**Verdict:** **`COMPLETE WITH CONDITIONS`** (verified cleanly by `dart format`, `flutter analyze --no-pub`, and the full `159/159` `flutter test --timeout 30s --no-pub` suite on Flutter Windows desktop test harness; Android device/emulator runtime execution and pixel-level Stitch visual comparison remain unverified on this host).

---

## 1. Mandatory Pre-Implementation Discovery & Section 7 Open Decision Summary

### Section 7 Open Decision — Habit Creation & Edit Scope
- **Stitch References Inspected:**
  - `UI & UX Design/stitch_migrated_copy_of_resolution_assistant_app_design/resolutions_milestones_dark/code.html` & `resolutions_milestones_light/code.html`
  - `UI & UX Design/stitch_migrated_copy_of_resolution_assistant_app_design/resolution_detail_milestones_dark/code.html` & `resolution_detail_milestones_light/code.html`
  - `UI & UX Design/stitch_migrated_copy_of_resolution_assistant_app_design/create_edit_goal_habit_dark/code.html` & `create_edit_goal_habit_light/code.html`
  - `UI & UX Design/stitch_migrated_copy_of_resolution_assistant_app_design/5._first_habit_3/code.html`
- **Identified Stitch-vs-Domain Mismatches (`Habit` & `Resolution`):**
  1. **No Goal-Linking on Habits:** Stitch `resolutions_milestones_*` (`Linked to Read 12 books`), `create_edit_goal_habit_*`, and `5._first_habit_3` (`Link to Resolution`) suggest linking a `Habit` to a `Resolution`. The actual `Habit` domain entity (`lib/features/habits/domain/entities/habit.dart`) is intentionally decoupled and has **no `resolutionId` column or field**.
  2. **No `Flexible Weekly` Recurrence on Habits:** Stitch displays `"Flexible Weekly (3x/wk)"` for habits, whereas `HabitRecurrenceType` (`daily`, `selectedWeekdays`, `customInterval`) only supports Daily, Specific Weekdays (`selectedDaysMask`), and Every N Days (`intervalDays`). (Only `ResolutionSchedule` supports `RecurrenceType.weekly`.)
  3. **Unified Form vs. Separate Bounded Domains:** Stitch `create_edit_goal_habit_*` merges Resolution measurement (`Count | Duration | Milestone`), Habit frequency, and raw `Lifecycle State` (`Active | Paused | Archived`) into a single `"Configure Goal"` screen, whereas the domain enforces distinct lifecycles (`PauseResolution`/`ResumeResolution`/`ArchiveResolution`, `PauseHabit`/`ResumeHabit`/`ArchiveHabit`/`UnarchiveHabit`) with transactional pause records and `archivedLocalDate` semantics (`Phase 5.4`).
- **Recommendation & Implemented Scope:**
  - Preserved strict entity separation, Drift `schemaVersion => 4`, and existing domain rules without altering `Habit` or `Resolution` schemas to fit visual mockups.
  - Implemented `Create Habit` and `Edit Habit` strictly within approved `Habit` domain capabilities (`HabitValidator` + `HabitRepository.saveHabit` + `HabitScheduleSyncPort.syncHabitFromDate` inside `runSerializedMutation` + `runInTransaction`), covering `title`, `description`, `HabitCategory`, `daily` / `selectedWeekdays` / `customInterval`, `targetQuantity` + `quantityUnit`, `expectedDurationMinutes`, `remindersEnabled`, and `preferredTimeMinutes`.
  - Deferred Habit-to-Resolution cross-linking (`resolutionId`) and Flexible Weekly habits (`weeklyTargetCount` on `Habit`) pending explicit product-owner schema sign-off.
  - Preserved Focus Timer deferral (zero timer UI, providers, services, notifications, or routes).

---

## 2. Completed Work

### A. Pre-Implementation Modularity Refactors (< 400 lines per file)
- Split `lib/features/resolutions/presentation/widgets/wizard_steps_plan.dart` (472 lines -> **138 lines**) by extracting:
  - [`lib/features/resolutions/presentation/widgets/wizard_schedule_step.dart`](../lib/features/resolutions/presentation/widgets/wizard_schedule_step.dart) (**165 lines**)
  - [`lib/features/resolutions/presentation/widgets/wizard_review_steps.dart`](../lib/features/resolutions/presentation/widgets/wizard_review_steps.dart) (**179 lines**)
  - Updated imports in [`lib/features/resolutions/presentation/screens/create_resolution_wizard_screen.dart`](../lib/features/resolutions/presentation/screens/create_resolution_wizard_screen.dart) (**241 lines**)
- Refactored `lib/features/resolutions/presentation/screens/resolution_detail_screen.dart` (497 lines -> **302 lines**) by extracting:
  - [`lib/features/resolutions/presentation/widgets/resolution_detail_info_cards.dart`](../lib/features/resolutions/presentation/widgets/resolution_detail_info_cards.dart) (**186 lines**)
  - [`lib/features/resolutions/presentation/widgets/resolution_detail_progress_cards.dart`](../lib/features/resolutions/presentation/widgets/resolution_detail_progress_cards.dart) (**197 lines**) — also adding Stitch `Reached` / `Next` / `Pending` milestone state labels while preserving full checkbox toggle behavior.

### B. Goals Listing & Habits Management (`Goals` Tab)
- Updated [`lib/features/resolutions/presentation/screens/resolution_list_screen.dart`](../lib/features/resolutions/presentation/screens/resolution_list_screen.dart) (**388 lines**):
  - Stitch-aligned `'Goals'` header with live `+ New Goal` chooser (`New Resolution` / `New Habit`) while retaining Design Showcase, Dark/Light toggle, `'New Resolution'` / `'New Habit'` FAB, `'Resolutions'` tab label, filter chips, empty state, and `Retry` error recovery.
  - Added `allResolutionsCountProvider` for live count display in the segmented bar.
- Created [`lib/features/resolutions/presentation/widgets/goals_segmented_bar.dart`](../lib/features/resolutions/presentation/widgets/goals_segmented_bar.dart) (**207 lines**): `Resolutions (N) | Habits (M)` segmented glass control with `48dp` minimum touch targets and scale-safe `FittedBox` rows.
- Created [`lib/features/resolutions/presentation/widgets/resolutions_list_subsection.dart`](../lib/features/resolutions/presentation/widgets/resolutions_list_subsection.dart) (**85 lines**).
- Updated [`lib/features/resolutions/presentation/widgets/resolution_list_card.dart`](../lib/features/resolutions/presentation/widgets/resolution_list_card.dart) (**159 lines**): added `'Details & Milestones →'` footer row aligned with Stitch without breaking existing card content.
- Created modular Habits UI & state management:
  - [`lib/features/habits/presentation/providers/habits_list_provider.dart`](../lib/features/habits/presentation/providers/habits_list_provider.dart) (**60 lines**)
  - [`lib/features/habits/presentation/providers/habit_action_controller.dart`](../lib/features/habits/presentation/providers/habit_action_controller.dart) (**142 lines**) — wires `PauseHabit`, `ResumeHabit`, `ArchiveHabit`, `UnarchiveHabit`, and transactional validated Create/Edit + `HabitScheduleSyncPort.syncHabitFromDate`.
  - [`lib/features/habits/presentation/utils/habit_display_helpers.dart`](../lib/features/habits/presentation/utils/habit_display_helpers.dart) (**91 lines**)
  - [`lib/features/habits/presentation/widgets/habit_card.dart`](../lib/features/habits/presentation/widgets/habit_card.dart) (**169 lines**)
  - [`lib/features/habits/presentation/widgets/habits_subsection.dart`](../lib/features/habits/presentation/widgets/habits_subsection.dart) (**283 lines**) — filter chips, loading/empty/error+retry states, archive confirmation, per-habit busy lock.
  - [`lib/features/habits/presentation/widgets/habit_form_sheet.dart`](../lib/features/habits/presentation/widgets/habit_form_sheet.dart) (**343 lines**) & [`lib/features/habits/presentation/widgets/habit_recurrence_fields.dart`](../lib/features/habits/presentation/widgets/habit_recurrence_fields.dart) (**108 lines**).

### C. Goal Detail & Full Edit Flow
- Aligned [`lib/features/resolutions/presentation/screens/resolution_detail_screen.dart`](../lib/features/resolutions/presentation/screens/resolution_detail_screen.dart) (**302 lines**) with Stitch hero metrics (`Target Progress` / `Milestones`) and prominent `Edit` action button.
- Created [`lib/features/resolutions/presentation/widgets/edit_resolution_sheet.dart`](../lib/features/resolutions/presentation/widgets/edit_resolution_sheet.dart) (**375 lines**), [`lib/features/resolutions/presentation/widgets/edit_resolution_timeframe_target.dart`](../lib/features/resolutions/presentation/widgets/edit_resolution_timeframe_target.dart) (**170 lines**), and [`lib/features/resolutions/presentation/widgets/edit_resolution_schedule_section.dart`](../lib/features/resolutions/presentation/widgets/edit_resolution_schedule_section.dart) (**133 lines**) connected to `EditResolutionCommand` (title, description, motivation, priority, category, start/end dates & Ongoing toggle, measurable target & unit, and schedule cadence/duration/reminders) with inline validation and cancel preservation.

### D. New Focused Tests
- [`test/features/resolutions/presentation/screens/goals_states_and_edit_test.dart`](../test/features/resolutions/presentation/screens/goals_states_and_edit_test.dart) (**296 lines**): loading, error/retry, Dark & Light themes at `360x800`, and `EditResolution` validation, cancel, and persistence.
- [`test/features/habits/presentation/habits_management_test.dart`](../test/features/habits/presentation/habits_management_test.dart) (**195 lines**): Habits create/validation, `HabitScheduleSyncPort` Today task sync, edit recurrence, Pause (with soft-cancel verification), Resume, Archive (confirmation + `archivedLocalDate`), and Unarchive at `360x800` with `1.2x` text scaling.

---

## 3. Verified vs. Unverified Work

- **Verified Checks (Observed After Final Edit):**
  - `dart format`: `Formatted 34 files (0 changed) in 0.48 seconds.`
  - Line-count check: Every new and Batch 4-modified Dart file is strictly under the 400-line threshold (`edit_resolution_sheet.dart` 375L, `resolution_list_screen.dart` 388L, `habit_form_sheet.dart` 343L, `resolution_detail_screen.dart` 302L; untouched pre-existing `resolution_detail_actions.dart` remains 400L).
  - `flutter analyze --no-pub`: `No issues found! (ran in 8.9s)` (exit code `0`).
  - `flutter test --timeout 30s --no-pub`: `01:40 +159: All tests passed!` (exit code `0` — zero failures, zero skipped assertions; includes all 156 existing tests plus 3 new Batch 4 tests).
- **Unverified Work:**
  - Physical Android device or emulator runtime execution and visual pixel-by-pixel comparison against Stitch screenshots (`ui & ux design/`) remain unverified on this Windows host (no Android emulator/device connected during Batch 4).
- **Blocked / Deferred Work:**
  - **Deferred (Section 7 / Decision #3):** Habit-to-Resolution linking (`resolutionId`), `Flexible Weekly` habits on `Habit`, and Focus Timer remain out of scope pending owner sign-off.
  - **Deferred to Next Batches:** Progress analytics (Batch 5), Profile & Settings (Batch 6), and Onboarding (Batch 7).

---

## 4. Final Acceptance Audit (2026-12-04)

### A. Git Diff & Scope Audit Findings
- **Tracked Modifications (`git diff --stat`):** Only intended presentation files (`create_resolution_wizard_screen.dart`, `resolution_detail_screen.dart`, `resolution_list_screen.dart`, `resolution_list_card.dart`, `wizard_steps_plan.dart`) were changed in Batch 4 alongside earlier Batch 1–3 files (`app_router.dart`, `pubspec.yaml`, theme/core glass widgets, tests).
- **Schema & Domain Integrity:** `git diff -- lib/core/database/ lib/features/habits/domain/ lib/features/resolutions/domain/` returned empty (no edits). `lib/core/database/app_database.dart` confirms `int get schemaVersion => 4;`.
- **Dependencies & Architecture:** `pubspec.yaml` contains no new dependencies beyond Batch 1.1's `Manrope`/`Inter` font assets. `lib/app/router/app_router.dart` preserves the 5-tab `GlassBottomNavBar` (`Home`, `Goals`, `Today`, `Progress`, `Profile`) and `initialLocation: AppRoutes.today` (`/today`).
- **Deferred Scope Guard:** Repository-wide search confirmed zero Focus Timer, Habit-to-Resolution linking (`resolutionId` on `Habit`), `Flexible Weekly` recurrence on `Habit`, AI, or Supabase code in `lib/features/habits/presentation/` or `lib/features/resolutions/presentation/`.
- **Modularity Threshold (< 400 lines):** Every Batch 4 modified/added file is strictly below 400 lines (`resolution_list_screen.dart` 388, `edit_resolution_sheet.dart` 375, `habit_form_sheet.dart` 343, `resolution_detail_screen.dart` 302, `goals_states_and_edit_test.dart` 296, `habits_management_test.dart` 195).

### B. Runtime & Visual Screenshot Comparison Status
- **Android Runtime Verification:** **UNVERIFIED / BLOCKED ON HOST.** `flutter devices --no-version-check` detected only `Windows (desktop)`, `Chrome (web)`, and `Edge (web)`; `flutter emulators --no-version-check` reported `Unable to find any emulator sources. Please ensure you have some Android AVD images available.` Live interactive Android device/emulator testing (keyboard/IME, touch scrolling, modal sheets, dark/light visual inspection) could not run on this host.
- **Screenshot Comparison Status:** **UNVERIFIED.** No Android screenshots could be captured for pixel-level comparison against `UI & UX Design/` Stitch exports. Layout overflow/scaling behavior on `360x800` at `1.0x`–`1.3x` text scaling was verified solely through automated Flutter widget tests.

### C. Final Regression Check Results (Observed)
- `dart format --output=none --set-exit-if-changed .` → `Formatted 217 files (0 changed) in 2.47 seconds.` (exit `0`)
- `flutter analyze --no-pub` → `No issues found! (ran in 5.8s)` (exit `0`)
- `flutter test --timeout 30s --no-pub` → `01:29 +159: All tests passed!` (exit `0`, 0 failures, 0 skipped assertions)

### D. Remaining Limitations
1. Android physical/emulator runtime execution and pixel-by-pixel Stitch comparison remain pending on an Android-capable environment.
2. Habit-to-Resolution cross-linking, `Flexible Weekly` habits, and Focus Timer remain unimplemented pending owner sign-off on Decision #3.

---

## 5. Final Verdict & Next Action

- **Final Verdict:** **`COMPLETE WITH CONDITIONS`** (all automated static, formatting, modularity, and `159/159` widget/unit/DB integration checks pass; Android device runtime and screenshot comparison remain unverified due to missing Android emulator/device on this host).
- **Next Action:** Audit complete. **Stopped before Batch 5** awaiting explicit product owner approval.
