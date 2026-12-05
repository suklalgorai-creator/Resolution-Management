# Resolution Assistant — Stitch to Flutter Implementation Blueprint

**Date:** 2026-12-04  
**Reference Folder:** `UI & UX Design/stitch_migrated_copy_of_resolution_assistant_app_design/`  
**Scope:** Discovery & planning only (zero production code, token, schema, or test edits made).  
**Verdict:** **`NEEDS DESIGN DECISIONS`**

---

## 1. Stitch Export Inventory

The Stitch export contains **3 identical design-system Markdown files** (`design_system_1.md`, `design_system_2.md`, `design_system_3.md`, SHA-256 `9E559F89...`, 7,147 bytes each) and **45 HTML screen folders** (`code.html`).

### A. Core App Screens (20 folders — 10 Dark/Light Pairs)
| Screen Group | Dark Folder | Light Folder | Primary Purpose |
| :--- | :--- | :--- | :--- |
| Home | `home_dark` | `home_light` | Daily rhythm greeting, Today snapshot, weekly pulse, shortcuts to Today & Progress |
| Today Dashboard | `today_dashboard_dark` | `today_dashboard_light` | Date switcher, progress summary, Habits / Flexible Weekly / Resolution Target groups |
| Task Execution | `today_task_execution_dark` | `today_task_execution_light` | Partial duration/quantity logging, quick skip reasons, completion action |
| History & Correction | `today_history_correction_dark` | `today_history_correction_light` | Selected day audit entries (`-3d`..`Today`, locked `+1d`), explicit correction confirmation |
| System States | `today_system_states_dark` | `today_system_states_light` | Empty rest-day state, error/retry card, read-only archive state |
| Goals & Habits | `resolutions_milestones_dark` | `resolutions_milestones_light` | Segmented toggle (`Resolutions` \| `Habits`), ranked goal cards, `+ New Goal` |
| Goal Detail | `resolution_detail_milestones_dark` | `resolution_detail_milestones_light` | Goal progress metrics, milestone checklist, pause/archive/edit actions |
| Create/Edit Goal & Habit | `create_edit_goal_habit_dark` | `create_edit_goal_habit_light` | Unified Goal/Habit form (Count / Duration / Milestone, Daily / Flexible Weekly / Specific Days) |
| Progress Analytics | `progress_analytics_dark` | `progress_analytics_light` | Daily / Weekly / Monthly summary, resolution & habit breakdown, recent activity |
| Profile & Settings | `profile_settings_dark` | `profile_settings_light` | Theme selector (`Dark` \| `Light` \| `System`), timezone/reminders/local storage info |

### B. Onboarding Screens (25 folders — Steps 1–8 with Duplicate Variants)
Each onboarding step includes **1 Light variant** and **2 Dark variants** (earlier/duplicate iterations). `1._welcome_1` and `1._welcome_2` are byte-identical (`F083A42E`). Only **one canonical Dark + Light pair** per step should be implemented (Batch 7):

| Step | Canonical Dark Reference | Canonical Light Reference | Redundant / Duplicate Variants (Skip) |
| :---: | :--- | :--- | :--- |
| 1. Welcome | `1._welcome_1` | `1._welcome_light` | `1._welcome_2` (exact duplicate), `1._welcome_3` |
| 2. Product Intro | `2._product_introduction_1` | `2._product_introduction_3` | `2._product_introduction_2` |
| 3. Personalization | `3._personalization_setup_1` | `3._personalization_setup_3` | `3._personalization_setup_2` |
| 4. First Resolution | `4._first_resolution_3` | `4._first_resolution_2` | `4._first_resolution_1` |
| 5. First Habit | `5._first_habit_3` | `5._first_habit_1` | `5._first_habit_2` |
| 6. Optional Schedule | `6._optional_schedule_1` | `6._optional_schedule_2` | `6._optional_schedule_3` |
| 7. Timezone & Reminders | `7._timezone_notifications_1` | `7._timezone_notifications_3` | `7._timezone_notifications_2` |
| 8. Setup Complete | `8._setup_complete_2` | `8._setup_complete_1` | `8._setup_complete_3` |

---

## 2. Existing Flutter Architecture Inventory

- **App & Router (`lib/app/`):**
  - `app.dart` (61 lines): `ResolutionAssistantApp` with startup/resume sync (`appSyncControllerProvider`), `themeModeProvider`, `AppTheme.light` / `AppTheme.dark`, and `appRouterProvider`.
  - `router/app_router.dart` (157 lines): `StatefulShellRoute.indexedStack` with 5 destinations (`Home` `/home`, `Goals` `/resolutions`, `Today` `/today` [initialLocation], `Progress` `/progress`, `Profile` `/profile`) + top-level routes `/resolutions/create`, `/resolutions/:id`, `/design-showcase`.
  - `sync/`: `accountability_execution_providers.dart` (73), `app_sync_controller.dart` (133), `habit_lifecycle_providers.dart` (59), `rollover_source_eligibility_adapter.dart` (76).
- **Database (`lib/core/database/`):** Drift SQLite (`schemaVersion => 4`, `app_database.dart` 378 lines) with 10 tables (`resolutions`, `resolution_schedules`, `resolution_milestones`, `resolution_pause_history`, `target_progress_logs`, `resolution_audit_events`, `daily_tasks`, `activity_logs`, `habits`, `habit_pause_history`).
- **Theme & Shared Widgets (`lib/core/theme/`, `lib/core/widgets/`):**
  - `design_tokens.dart` (131), `liquid_glass_theme.dart` (313), `app_theme.dart` (77), `theme_mode_provider.dart` (22).
  - `ambient_glass_scaffold.dart` (153), `liquid_glass_card.dart` (110), `glass_pill_button.dart` (103), `glass_progress_bar.dart` (100), `glass_status_badge.dart` (59).
- **Features (`lib/features/`):**
  - `daily_accountability/`: Complete domain/data + Phase 5.5 UI (`today_screen.dart` 227, `today_screen_providers.dart` 222, `today_screen_sections.dart` 263, `daily_task_card.dart` 215, `partial_log_bottom_sheet.dart` 160, `task_activity_history_sheet.dart` 174, `historical_correction_sheet.dart` 256).
  - `resolutions/`: Complete domain/data + Phase 1–4 UI (`resolution_list_screen.dart` 339, `create_resolution_wizard_screen.dart` 239, `wizard_steps_basic.dart` 264, `wizard_steps_plan.dart` **472**, `resolution_detail_screen.dart` **497**, `resolution_detail_actions.dart` **400**, `resolution_detail_dialogs.dart` 342, `resolution_list_card.dart` 137).
  - `habits/`: Domain/data + lifecycle use cases (`PauseHabit`, `ResumeHabit`, `ArchiveHabit`, `UnarchiveHabit`, `habit_providers.dart` 26); **no Habits UI screens yet**.
  - `shell/`: `shell_placeholder_screens.dart` (106) for `Home`, `Progress`, `Profile`.
  - `design_showcase/`: `design_showcase_screen.dart` (385).
- **Fonts (`pubspec.yaml`):** Neither `google_fonts` nor bundled `Manrope`/`Inter` font assets are configured yet.

---

## 3. Screen-to-Code Mapping

| Stitch Reference (Dark / Light) | Existing Screen | Required Flutter Screen / Refactor | Existing Reusable Widgets | Missing Components | Providers / Use Cases | Theme & Tests Required |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `home_dark` / `home_light` | `HomePlaceholderScreen` | `HomeScreen` (`features/shell/` or `features/home/`) | `AmbientGlassScaffold`, `LiquidGlassCard`, `GlassProgressBar` | Daily greeting header, Today progress summary card, weekly rhythm card, `"Go to Today"` / `"Full Report"` CTAs | `tasksForSelectedDateProvider`, `filteredResolutionsProvider`, `appClockProvider` | Light + Dark; `home_screen_test.dart` (tab switch, empty/populated) |
| `today_dashboard_dark` / `_light` | `TodayScreen` | Restyle `TodayScreen` + `TodayScreenSections` + `DailyTaskCard` | `AmbientGlassScaffold`, `LiquidGlassCard`, `GlassProgressBar`, `GlassStatusBadge`, `TodayDateSwitcherHeader` | Calendar picker trigger, grouped sections (`Daily Habits`, `Flexible This Week`, `Resolution Target`), `GlassProgressBar` + `GlassStatusBadge` | `selectedTodayDateProvider`, `tasksForSelectedDateProvider`, `todayTaskActionProvider` | Light + Dark + `360×800` + `2.0x` text scale; expand `today_screen_test.dart` |
| `today_task_execution_dark` / `_light` | `showPartialLogBottomSheet` | Upgrade `partial_log_bottom_sheet.dart` | `LiquidGlassCard`, `GlassPillButton` | Quick `-5/+5 min` steppers, quick skip reason chips (`Low energy`, `Busy day`, `Rest day`), optional in-session focus timer | `LogPartialDailyTask`, `SkipDailyTask`, `CompleteDailyTask` | Light + Dark; sheet interaction widget tests |
| `today_history_correction_dark` / `_light` | `showTaskActivityHistorySheet`, `showHistoricalCorrectionSheet` | Align styling & inline `-3d..Today` + locked `+1d` context | `LiquidGlassCard`, `GlassStatusBadge` | Timeline connector styling, superseding log diff summary | `GetTaskActivityHistory`, `CorrectHistoricalActivity`, `HistoricalCorrectionPolicy` | Light + Dark; 30-day window & confirmation tests |
| `today_system_states_dark` / `_light` | `TodayEmptyState`, `TodayErrorState`, `ReadOnlyDateBanner` | Restyle state cards in `today_screen_sections.dart` | `LiquidGlassCard`, `GlassPillButton` | Stitch illustration/iconography + `"View Goals"` / `"Retry"` CTAs | `tasksForSelectedDateProvider` | Light + Dark; state rendering tests |
| `resolutions_milestones_dark` / `_light` | `ResolutionListScreen` | Upgrade `ResolutionListScreen` with `Resolutions \| Habits` segmented switcher | `AmbientGlassScaffold`, `ResolutionListCard`, `GlassStatusBadge`, `GlassProgressBar` | `Habits` list segment & `HabitCard` (`Pause`/`Resume`/`Archive`) | `filteredResolutionsProvider`, `habitRepositoryProvider`, `habit_lifecycle_providers.dart` | Light + Dark; `resolution_list_screen_test.dart` + habit list tests |
| `resolution_detail_milestones_dark` / `_light` | `ResolutionDetailScreen` (497 lines) | **Refactor first** (`<300` lines/file), then restyle metrics & milestone list | `GlassProgressBar`, `GlassStatusBadge`, `LiquidGlassCard` | Stitch milestone progress header & inline quick-add milestone trigger | `resolutionDetailProvider`, `toggleMilestoneProvider`, lifecycle use cases | Light + Dark; `resolution_detail_screen_test.dart` |
| `create_edit_goal_habit_dark` / `_light` | `CreateResolutionWizardScreen` (+ `wizard_steps_plan.dart` 472 lines) | **Split `wizard_steps_plan.dart`**, support Stitch Goal/Habit visual form | `AmbientGlassScaffold`, `LiquidGlassCard`, `GlassPillButton` | Unified Goal vs Habit type selector (once Habit creation use case exists) | `createOrSaveDraftProvider`, `editResolutionProvider` | Light + Dark; `create_resolution_wizard_screen_test.dart` |
| `progress_analytics_dark` / `_light` | `ProgressPlaceholderScreen` | `ProgressScreen` (populated with Phase 5.6 summary calculators) | `AmbientGlassScaffold`, `LiquidGlassCard`, `GlassProgressBar`, `GlassStatusBadge` | `Daily \| Weekly \| Monthly` segmented selector, breakdown cards, recent activity feed | Phase 5.6 summary calculators + `GetTaskActivityHistory` | Light + Dark; `progress_screen_test.dart` |
| `profile_settings_dark` / `_light` | `ProfilePlaceholderScreen` | `ProfileScreen` (`features/shell/` or `features/profile/`) | `AmbientGlassScaffold`, `LiquidGlassCard` | Theme switcher (`Dark \| Light \| System`), timezone display (`TimezoneService`), honest local-storage note | `themeModeProvider`, `timezoneServiceProvider` | Light + Dark; `profile_screen_test.dart` (theme toggle) |
| Onboarding `1..8` (canonical pairs) | *(None)* | `OnboardingFlowScreen` (Batch 7, post-core MVP) | `AmbientGlassScaffold`, `LiquidGlassCard`, `GlassPillButton` | 8-step onboarding flow + local completion preference + skip-to-Today | `CreateOrSaveDraft`, `TimezoneService` | Light + Dark; `onboarding_flow_test.dart` |

---

## 4. Design Token Reconciliation

Stitch `design_system_1.md` (`Aurora Liquid Glass`) differs slightly from both the actual Stitch HTML files (`#0B0F10` / `#F8F6F4` + Blue `#3B82F6` + Violet `#7C3AED` + Orange `#F97316`) and the existing Flutter `design_tokens.dart` (`#050608` / `#F4F6FA` + Blue `#3B82F6` + Pink `#EC4899` + Orange `#F97316`). Below is the proposed reconciliation for approval:

| Existing Flutter Token | Stitch Spec (`design_system_1.md`) / HTML | Proposed Final Token | Reason | Dark Theme Impact | Light Theme Impact |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `darkCanvas` `#050608` | `#0F1413` (MD) / `#0B0F10` (HTML) / `#080A10` (PRD direction) | `#080A10` (or `#0B0F10`) | Preserves deep obsidian Liquid Glass contrast without green tint | Slightly warmer obsidian backdrop; improves glass card contrast | None |
| `lightCanvas` `#F4F6FA` | `#F8F6F4` (HTML light) | `#F8F6F4` | Matches Stitch warm frosted light canvas across all 10 light screens | None | Softer warm alabaster canvas behind white glass cards |
| `darkSurfaceElevated` `#0E121B` | `#171D1C` (MD) / `#13191B` (HTML) | `#121722` (with glass fill `0x14FFFFFF` -> `0x06FFFFFF`) | Aligns dark card elevation with blue/violet/orange ambient glow | Better glass sheen (`inset` highlight border) | None |
| `accentBlue` `#3B82F6` | `#3B82F6` / `#2563EB` (HTML) | `#3B82F6` (dark) / `#2563EB` (light) | Used extensively in Stitch core HTML screens (`Today`, `Home`, `Goals`, `Progress`) | Primary cool glass highlight & active state | Higher contrast WCAG AA blue in light mode |
| `accentPink` `#EC4899` | Secondary `#712AE2` (MD) / `#7C3AED` / `#A78BFA` (HTML) | Keep `accentPink` `#EC4899` + add `accentViolet` `#7C3AED` (`#A78BFA` dark) | Bridges existing PRD pink glow with Stitch violet badges & secondary highlights | Richer ambient orb + violet/pink secondary accents | Crisp violet/pink secondary tags |
| `accentOrange` `#F97316` | Primary `#F97316` (MD & Onboarding HTML) | `#F97316` (dark) / `#EA580C` (light) | Shared primary/brand highlight across both systems | Preserved | Slightly deeper orange for light-mode contrast |
| `emerald` `#10B981`, `amber` `#F59E0B`, `rose` `#F43F5E` | `#059669` / `#34D399` (Success), `#D97706` (Amber), `#BA1A1A` (Error), `#0D9488` (Teal) | Preserve `emerald` `#10B981`/`#047857`, `amber` `#F59E0B`/`#B45309`, `rose` `#F43F5E`/`#BE123C`, add `teal` `#0D9488` | Preserves existing accessible semantic status colors while supporting Stitch teal | Consistent status tones (`Completed`, `Partial`, `Missed`) | High-contrast deep semantic hues |
| `AppTypography` (system default) | Display `Manrope`, Body `Inter` | Display/Headings `Manrope`, Body/Labels `Inter` (bundled `.ttf` assets) | Matches Stitch typography scale without runtime network dependency | Crisp geometric headings + legible body | Same |

---

## 5. Navigation Changes

- **Keep Existing 5-Tab `StatefulShellRoute.indexedStack`** in `lib/app/router/app_router.dart`:
  1. `Home` (`/home`)
  2. `Goals` (`/resolutions` — hosts `ResolutionListScreen` with `Resolutions | Habits` segmented view inside Goals; **no 6th tab**)
  3. `Today` (`/today` — remains `initialLocation`)
  4. `Progress` (`/progress`)
  5. `Profile` (`/profile`)
- **Required Shell Visual Upgrade (Batch 2):** Restyle `_AppNavigationShell` `NavigationBar` with Stitch frosted glass surface, `1px` top hairline border, active accent indicator, and compact `2.0x` text-scale-safe labels.
- **Sub-routes Preserved:** `/resolutions/create`, `/resolutions/:id`, `/design-showcase`.
- **Optional Future Route (Batch 7):** `/onboarding` with redirect guard once onboarding completion preference exists.

---

## 6. Reusable Component Mapping

| Existing Component (`lib/core/widgets/`) | Role in Stitch Integration | Required Enhancement |
| :--- | :--- | :--- |
| `AmbientGlassScaffold` | Base screen scaffold for all 5 tabs + sub-screens | Support Stitch optional subtitle/action header layout & top/bottom `SafeArea` |
| `LiquidGlassCard` | Maps directly to Stitch `.glass-panel` | Update gradient fill/border opacities (`darkGlassFill`, `lightGlassFill`) + support `GlassAccent.violet` / `GlassAccent.teal` without per-card `BackdropFilter` |
| `GlassProgressBar` | Replaces plain `LinearProgressIndicator` on `TodaySummaryCard`, `HomeScreen`, `ProgressScreen` | Add compact/inline size variant matching Stitch card progress bars |
| `GlassStatusBadge` | Replaces custom `_TagChip` in `DailyTaskCard` & `History` sheet | Add mappings for `DailyTaskStatus` (`Not Started`, `In Progress`, `Completed`, `Partial`, `Skipped`, `Missed`) and `Read-only` |
| `GlassPillButton` | Maps to Stitch primary pill CTAs (`Get Started`, `New Goal`, `Complete`, `View Goals`) | Support compact height variant for card action rows |

---

## 7. Implementation Batches

| Batch | Scope | Key Deliverables |
| :---: | :--- | :--- |
| **Batch 1** | Design Token Reconciliation & Shared Components | Bundle `Manrope` & `Inter` fonts; update `design_tokens.dart`, `liquid_glass_theme.dart`, `app_theme.dart`; enhance `LiquidGlassCard`, `GlassProgressBar`, `GlassStatusBadge`, `GlassPillButton`; update `DesignShowcaseScreen` |
| **Batch 2** | Navigation Shell & Home | Restyle `_AppNavigationShell` (`NavigationBar`); implement `HomeScreen` wired to `tasksForSelectedDateProvider`, `filteredResolutionsProvider`, and `appClockProvider` |
| **Batch 3** | Today Dashboard & Task Interactions | Align `TodayScreen`, `TodayScreenSections`, `DailyTaskCard`, `PartialLogBottomSheet` (steppers + skip chips), `TaskActivityHistorySheet`, `HistoricalCorrectionSheet` with Stitch dark/light designs |
| **Batch 4** | Goals, Resolutions & Habits | **Refactor `resolution_detail_screen.dart` (497 lines) & `wizard_steps_plan.dart` (472 lines) <300 lines/file**; restyle `ResolutionListScreen` with `Resolutions \| Habits` segment + Habit lifecycle actions (`Pause`/`Resume`/`Archive`) |
| **Batch 5** | Progress & History (aligns with Phase 5.6) | Implement `ProgressScreen` (`Daily \| Weekly \| Monthly`) backed by Phase 5.6 summary calculators & `GetTaskActivityHistory` |
| **Batch 6** | Profile & Settings | Implement `ProfileScreen` with working `Dark \| Light \| System` switcher (`themeModeProvider`), `TimezoneService` display, and honest local-first storage status |
| **Batch 7** | Onboarding (Canonical 8-Step Flow) | Implement canonical 8-step flow (`1._welcome`..`8._setup_complete`) using existing `CreateOrSaveDraft` & `TimezoneService` + local persistence flag |

---

## 8. Test Strategy

- **Per-Batch Gate:**
  - `dart format` on all changed files (`0` diffs).
  - `flutter analyze --no-pub` (`0` issues).
  - Focused widget tests covering both **Light** and **Dark** themes, `360×800` Android phone viewport, `2.0x` text scale, `SafeArea` top/bottom insets, and interactive callbacks.
- **Milestone Gate:** Run complete `flutter test --timeout 30s --no-pub` at the end of Batches 1, 3, 4, 5, 6, and 7 (preserving all existing 148 domain/migration/widget tests).
- **Android Runtime Transparency:** On hosts without an attached Android device/emulator or Android SDK, report runtime verification honestly as **not verified** rather than claiming device validation.

---

## 9. Risks and Unresolved Decisions

1. **Design Decision #1 — Brand Color Reconciliation:** Confirm whether Batch 1 adopts the **proposed hybrid** (`#080A10` / `#F8F6F4` canvas + Blue `#3B82F6`, Violet `#7C3AED`/Pink `#EC4899`, Orange `#F97316`) or strictly Stitch `design_system_1.md` (`#0F1413` + Orange/Violet/Teal without Blue/Pink).
2. **Design Decision #2 — Font Bundling (`Manrope` & `Inter`):** Confirm bundling offline `.ttf` font files under `assets/fonts/` in `pubspec.yaml` (recommended for offline-first Android) vs. adding `google_fonts`.
3. **Scope Decision #3 — Habit Creation UI & Focus Timer:**
   - Stitch `resolutions_milestones_*` and `create_edit_goal_habit_*` include Habit creation/listing, whereas `features/habits/` currently only has lifecycle use cases (`Pause`/`Resume`/`Archive`/`Unarchive`), not a `CreateHabit` UI flow.
   - `today_task_execution_*` includes a `"Start Focus Timer"` button, whereas no timer service exists yet. Confirm whether Batch 3 keeps an in-session timer or manual duration entry only.
4. **Scope Decision #4 — Profile `"Local-first encrypted storage"` & `"Export personal history"`:** SQLite database is currently unencrypted standard Drift SQLite, and JSON/CSV export does not exist yet. Confirm omitting/deferring those badges or marking them `"Coming soon"` so the UI never misleads users.
5. **Modularity Prerequisite:** `resolution_detail_screen.dart` (497 lines) and `wizard_steps_plan.dart` (472 lines) must be split into smaller modules before Batch 4 Stitch styling.
6. **Performance Risk:** Stitch HTML applies `backdrop-filter: blur(20px)` on every `.glass-panel`. On Android Flutter `ListView`s, per-card `BackdropFilter` degrades scroll frame rates; keep `LiquidGlassCard`'s gradient translucency approach and reserve `BackdropFilter` strictly for top/bottom navigation chrome.

---

**Final Verdict:** **`NEEDS DESIGN DECISIONS`**  
*(Ready to begin Batch 1 immediately once Design Decisions #1–#4 above are confirmed.)*
