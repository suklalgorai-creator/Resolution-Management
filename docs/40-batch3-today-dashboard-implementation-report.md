# Batch 3 — Today Dashboard Stitch-Aligned Implementation Report

**Date:** 2026-12-04  
**Scope:** Align `TodayScreen`, `TodayScreenSections`, `DailyTaskCard`, and Today action/history/correction bottom sheets with approved Stitch Today references and Batch 1 Liquid Glass components while preserving 100% of Phase 5.5 behavior and domain rules.  
**Final Verdict:** **`COMPLETE WITH CONDITIONS`**

---

## 1. Discovery Findings

- **Existing Phase 5.5 Functionality Preserved:** Date switching (`Previous day`, `Next day`, `Today`), live `watchTasksForDate` stream, `TodaySummary` counts, `Start`/`Complete`/`Partial`/`Skip`/`Undo` actions, `GetTaskActivityHistory` sheet, `CorrectHistoricalActivity` confirmation dialog, and `[today - 30d, today]` + future read-only guards in `HistoricalCorrectionPolicy`, `TodayTaskActionController`, and `TaskTransitionExecutor`.
- **Pre-Batch 3 UI Gaps Identified:**
  1. `TodayScreenSections` used a raw `LinearProgressIndicator` and plain Material cards instead of `GlassProgressBar`, `GlassPillButton`, and `LiquidGlassCard` accents.
  2. `TodayDateSwitcherHeader` lacked a direct calendar picker (`showDatePicker`) trigger.
  3. `DailyTaskCard` used custom `_TagChip` widgets instead of `GlassStatusBadge` and Batch 1 semantic `StatusTone` mappings.
  4. `PartialLogBottomSheet` lacked Stitch `-5 min` / `+5 min` quick duration steppers; `TaskActivityHistorySheet` and `HistoricalCorrectionSheet` used ad-hoc styling instead of `GlassStatusBadge`, `GlassPillButton`, and `LiquidGlassCard`.

---

## 2. Stitch References Used

- `UI & UX Design/stitch_migrated_copy_of_resolution_assistant_app_design/today_dashboard_dark/code.html` & `today_dashboard_light/code.html`
- `UI & UX Design/stitch_migrated_copy_of_resolution_assistant_app_design/today_task_execution_dark/code.html` & `today_task_execution_light/code.html`
- `UI & UX Design/stitch_migrated_copy_of_resolution_assistant_app_design/today_history_correction_dark/code.html` & `today_history_correction_light/code.html`
- `UI & UX Design/stitch_migrated_copy_of_resolution_assistant_app_design/today_system_states_dark/code.html` & `today_system_states_light/code.html`

*(Deferred items from Stitch references not fabricated: Focus Timer per Open Decision #3; Habit Creation quick-add per Batch 4 / Open Decision #3.)*

---

## 3. UI Changes & Preserved Behavior

- **`TodayScreen` & `TodayScreenSections`:**
  - Added calendar date picker trigger (`Select date` icon button) wired to `selectedTodayDateProvider.selectDate(...)` alongside existing `Previous day`, `Next day`, and `Today` controls.
  - Upgraded `TodaySummaryCard` to `"Daily Momentum"` hero layout using `GlassProgressBar`, `AppTypography`, and `LiquidGlassThemeExtension` gradients while preserving `'Daily Progress'` and `'X/Y done'` accessibility labels.
  - Upgraded `ReadOnlyDateBanner`, `TodayEmptyState` (`"View Goals"` CTA), and `TodayErrorState` (`"Retry"` CTA) with `LiquidGlassCard` accents and `GlassPillButton`.
- **`DailyTaskCard`:**
  - Replaced custom `_TagChip` with `GlassStatusBadge` using semantic `StatusTone` pairs for `Resolution`/`Habit`, all 6 `DailyTaskStatus` states, and `Read-only` pill.
  - Applied selective `GlassAccent` borders (`blue` for unfinished resolutions, `orange` for unfinished habits, `neutral` for resolved/read-only).
- **Bottom Sheets:**
  - `PartialLogBottomSheet`: Added `-5 min` / `+5 min` quick duration steppers + `GlassPillButton` (`Save Progress`).
  - `TaskActivityHistorySheet`: Used `GlassStatusBadge` (`Current`), `48dp` close target, `AppSpacing`, and `context.glass`.
  - `HistoricalCorrectionSheet`: Used `LiquidGlassCard(accent: GlassAccent.violet)`, `GlassPillButton` (`Review & Confirm`), fixed `DropdownButtonFormField` `isExpanded: true` to prevent narrow-screen (`360px`) overflow, and preserved explicit `AlertDialog` confirmation (`Confirm Historical Correction`).

---

## 4. Historical Correction Behavior

- **Allowed Range:** `[today - 30 days, today]` inclusive (**31 calendar dates**), verified on both boundary day `-30` (editable) and `-31` (read-only) plus future `+1` (read-only).
- **Multi-Layer Enforcement:** UI hides/disables all mutation buttons (`Start`, `Complete`, `Partial`, `Skip`, `Undo`, `Correct`) outside `[today - 30d, today]` while keeping read-only `History` accessible; `TodayTaskActionController` and domain `TaskTransitionExecutor` both enforce `HistoricalCorrectionPolicy.assertEditable`.

---

## 5. Files Modified & Line Counts

| File | Lines | Notes |
| :--- | :---: | :--- |
| `lib/features/daily_accountability/presentation/providers/today_screen_providers.dart` | 222 | Unchanged domain-wired providers reused |
| `lib/features/daily_accountability/presentation/screens/today_screen.dart` | 265 | Added `_pickDate`, Stitch spacing, `maxWidth: 680` responsive constraint |
| `lib/features/daily_accountability/presentation/widgets/today_screen_sections.dart` | 345 | Reused `GlassProgressBar`, `GlassPillButton`, `LiquidGlassCard` (`<400`) |
| `lib/features/daily_accountability/presentation/widgets/daily_task_card.dart` | 219 | Upgraded to `GlassStatusBadge` & `GlassAccent` |
| `lib/features/daily_accountability/presentation/widgets/partial_log_bottom_sheet.dart` | 193 | Added `-5/+5 min` steppers & `GlassPillButton` |
| `lib/features/daily_accountability/presentation/widgets/task_activity_history_sheet.dart` | 175 | Upgraded to `GlassStatusBadge` & Batch 1 tokens |
| `lib/features/daily_accountability/presentation/widgets/historical_correction_sheet.dart` | 280 | Upgraded to `LiquidGlassCard` + `isExpanded: true` fix |
| `test/features/daily_accountability/presentation/today_screen_test.dart` | 488 | Test file covering loading, empty, error/retry, Light/Dark, `360×800`/`840×900`, actions, 30-day window |
| `docs/40-batch3-today-dashboard-implementation-report.md` | — | Batch 3 implementation report |

All production files are **175–345 lines** (zero files exceed 400 lines). Zero schema, domain, router, or dependency changes were made.

---

## 6. Dependencies Reused

`selectedTodayDateProvider`, `tasksForSelectedDateProvider`, `todayTaskActionProvider`, `appClockProvider`, `HistoricalCorrectionPolicy`, `CompleteDailyTask` (`call` & `startTask`), `LogPartialDailyTask`, `SkipDailyTask`, `ReverseDailyTaskActivity`, `GetTaskActivityHistory`, `CorrectHistoricalActivity`, `AppErrorMapper`.

---

## 7. Verification Results

### Issues Caught & Fixed During Batch 3 Testing
- `task-496` / `task-514`: Combined `StreamController` test timed out on teardown -> split loading state into isolated `Completer`-backed `Stream.fromFuture` test (`task-522`).
- `task-522`: `360×800` test uncovered a `42px` horizontal overflow in `HistoricalCorrectionSheet`'s `DropdownButtonFormField` -> fixed with `isExpanded: true` (`task-528`).

### Final Command Outputs (After Final Edit)
- **`dart format .`:** `Formatted 196 files (0 changed) in 2.32 seconds.`
- **`flutter analyze --no-pub`:** `No issues found! (ran in 7.9s)`
- **Focused Batch 3 Suite (`task-533`):** `00:13 +26: All tests passed!` (`today_screen_test.dart`, `historical_correction_and_timezone_test.dart`, `daily_task_lifecycle_policy_test.dart`, `widget_test.dart`, `home_screen_test.dart`).
- **Complete Flutter Test Suite (`flutter test --timeout 30s --no-pub`, `task-537`):** `01:04 +155: All tests passed!` (**155 passed**, 0 failed, 0 skipped).

---

## 8. Visual Verification Status, Limitations & Deferred Work

- **Widget-Level Verification:** Verified Light (`#F8F6F4`) and Dark (`#0B0F10`) themes, `360×800` (`2.0x` text scale), `840×900`, `SafeArea` top/bottom insets, and zero render overflow across all states and sheets.
- **Unverified:** Physical Android device / emulator runtime and pixel-level screenshot comparison against Stitch HTML exports remain unverified (host has no Android SDK/AVD/device attached).
- **Deferred Work:** Batch 4 (`Goals` & `Habits` refactor + Stitch alignment), Batch 5 (`Progress`), Batch 6 (`Profile`), Batch 7 (`Onboarding`), Focus Timer, and Habit Creation UI remain untouched.

---

**Final Verdict:** **`COMPLETE WITH CONDITIONS`**  
*(Waiting for explicit owner approval before starting Batch 4.)*


---

## Batch 3.1 — Test Modularization & Regression Verification

**Date:** 2026-12-04  
**Scope:** Split the 488-line `today_screen_test.dart` below the 400-line ceiling without modifying any production code or losing any test assertions.  
**Batch 3.1 Verdict:** **`COMPLETE`** *(Android physical/emulator runtime and pixel screenshot comparison remain external environment limitations.)*

### 1. Original vs. New Test Structure
- **Original Structure:** Single monolithic file `test/features/daily_accountability/presentation/today_screen_test.dart` (488 lines, 7 `testWidgets` cases).
- **New Modular Structure (`test/features/daily_accountability/presentation/`):**
  - `today_test_helpers.dart` (**195 lines**, Created): Shared `FakeAppClock`, `FakeTodayTaskActionController`, `sampleDailyTask`, and `buildTodayTestApp`.
  - `today_screen_test.dart` (**132 lines**, Modified): Loading, error/retry/empty, Light & Dark themes on `360×800` (`2.0x` text scale) & `840×900`, and `SafeArea` top inset (4 `testWidgets` cases).
  - `today_task_actions_test.dart` (**64 lines**, Created): `Start`, `Complete`, `Partial` (`+5 min` stepper & `Log Partial Progress`), `Skip`, and `Undo` interactions (1 `testWidgets` case).
  - `today_history_correction_test.dart` (**136 lines**, Created): `[today - 30d, today]` inclusive 31-day boundary, future & `>30-day` read-only locks, `TodayTaskActionController` domain guard, `Activity History` sheet, and `Confirm Historical Correction` dialog (3 `testWidgets` cases).

### 2. Test Count & Coverage Preservation
- **Original Test Count:** 7 `testWidgets` in `today_screen_test.dart` (155 total suite tests).
- **New Test Count:** 8 `testWidgets` across the 3 Today presentation test files (156 total suite tests) — the former combined task-action + history/correction test was separated cleanly by responsibility into `today_task_actions_test.dart` and `today_history_correction_test.dart` with **100% of assertions preserved** and zero weakened checks.

### 3. Verification Outputs (After Final Edit)
- **`dart format .`:** `Formatted 199 files (2 changed) in 2.31 seconds.`
- **`flutter analyze --no-pub`:** `No issues found! (ran in 8.5s)`
- **Focused Split Tests (`task-563`):** `00:11 +8: All tests passed!` (`today_screen_test.dart`, `today_task_actions_test.dart`, `today_history_correction_test.dart`).
- **Complete Flutter Test Suite (`flutter test --timeout 30s --no-pub`, `task-570`):** `01:13 +156: All tests passed!` (**156 passed**, 0 failed, 0 skipped).
- **Production File & Git Scope Check (`git status --short`, `git diff --stat`):** Confirmed zero production files (`lib/**`, `pubspec.yaml`, database schemas, router) were modified during Batch 3.1.

### 4. Remaining External Limitations
- Physical Android device / emulator runtime and pixel-level screenshot comparison remain unverified (host lacks Android SDK/AVD/device). Batch 4 has **not** been started.
