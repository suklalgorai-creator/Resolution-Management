# Resolution Assistant — Section 9 Design & Scope Decisions Review

**Date:** 2026-12-04  
**Source Blueprint:** `docs/36-stitch-to-flutter-implementation-blueprint.md` (Section 9)  
**Scope:** Analysis and recommendations only (zero code, token, schema, or routing changes made).

---

## 1. Decision Governance Summary

### A. Already Approved Decisions (Must Remain Unchanged)
- **Navigation Shell & Default Route:** Exactly 5 primary tabs (`Home`, `Goals`, `Today`, `Progress`, `Profile`) with `/today` as the initial landing route; Habits are managed inside `Goals`, not as a 6th tab (`docs/34`, `docs/35`).
- **Visual Direction & Performance Guardrails:** Apple-inspired Liquid Glass for Android with Light and Dark themes, `48dp` minimum touch targets, icon+text semantic badges, and gradient-filled cards without per-card `BackdropFilter` (`docs/01` §10.2, `docs/02` §5.1, `docs/06`).
- **Architecture & Scope:** Flutter/Dart + Riverpod + GoRouter + local-first Drift/SQLite (`schemaVersion => 4`), reusing existing domain use cases; no Supabase, AI, or schema migrations for visual alignment (`docs/01`, `docs/32`).
- **Deferred Post-MVP Modules:** Full Habits UI, Notification Engine, Cloud Sync, AI Assistant, and Resolution `HistoricalCorrectionPolicy` (`P2-1`) were deferred in Phase 5.4 closure (`docs/32`).

### B. New Decisions Requiring Owner Approval (Section 9 of Blueprint)
| ID | Decision Title | Documented Options | Recommended Choice | Status |
| :---: | :--- | :--- | :--- | :---: |
| **#1** | Brand Color Reconciliation | (A) Proposed hybrid (`#080A10`/`#F8F6F4` + Blue `#3B82F6`, Violet `#7C3AED`/Pink `#EC4899`, Orange `#F97316`) vs. (B) Strictly Stitch `design_system_1.md` (`#0F1413` + Orange/Violet/Teal without Blue/Pink) | **Option A — Proposed Hybrid** | Ready for Approval |
| **#2** | Font Bundling (`Manrope` & `Inter`) | (A) Bundle offline `.ttf` font files under `assets/fonts/` in `pubspec.yaml` vs. (B) Add `google_fonts` | **Option A — Bundle Offline `.ttf` Assets** *(pending `.ttf` asset supply)* | **`NEEDS CLARIFICATION`** *(asset availability)* |
| **#3** | Habit Creation UI & Focus Timer | **Timer:** (A) In-session timer vs. (B) Manual duration entry only.<br>**Habit Creation:** Gap flagged (no explicit Batch 4 vs. Phase 6 options documented in §9) | **Batch 3:** Manual duration entry only.<br>**Batch 4:** Clarify whether to surface existing Habit lifecycle UI only or add `CreateHabit` | **`NEEDS CLARIFICATION`** *(Habit creation scope)* |
| **#4** | Profile `"Local-first encrypted storage"` & `"Export personal history"` | (A) Omit/defer those badges vs. (B) Mark them `"Coming soon"` | **Option A — Omit/Defer** (show honest `"Local-first offline storage"` status without false encryption/export claims) | Ready for Approval |

### C. Decisions That Should Remain Open For Now
- **Onboarding persistence & activation trigger (`Batch 7`):** Keep open until Batch 7 (no onboarding flag exists in Drift/preferences yet).
- **Progress chart aggregation details (`Batch 5` / `Phase 5.6`):** Keep aligned with Phase 5.6 summary calculator design rather than locking early.
- **Reminder permissions & notification scheduling (`Profile` / `Onboarding Step 7`):** Remains deferred to Phase 6 (`docs/32`).

---

## 2. Detailed Decision Analysis

### Decision #1 — Brand Color Reconciliation
- **Why Necessary:** `design_system_1.md` (`Aurora Liquid Glass`: `#0F1413` + Orange/Violet/Teal) conflicts with both `docs/01` §10.2 / `design_tokens.dart` (Blue/Pink/Orange on `#050608`) and the actual Stitch core HTML screens (`#0B0F10` / `#F8F6F4` + Blue `#3B82F6`, Violet `#7C3AED`, Orange `#F97316`, Emerald `#34D399`/`#047857`).
- **Documented Options:**
  1. Adopt the **proposed hybrid** (`#080A10` / `#F8F6F4` canvas + Blue `#3B82F6`, Violet `#7C3AED`/Pink `#EC4899`, Orange `#F97316`, plus existing semantic emerald/amber/rose and teal). *(Note: `docs/36` §4 also notes `#0B0F10` as an alternative to `#080A10` for dark canvas.)*
  2. Adopt **strictly Stitch `design_system_1.md`** (`#0F1413` + Orange/Violet/Teal without Blue/Pink).
- **Recommended Option:** **Proposed Hybrid** (`#080A10` dark canvas, `#F8F6F4` light canvas, Blue/Pink/Violet/Orange accents + semantic colors).
- **Reason:** Preserves the PRD-approved Blue/Pink/Orange identity (`01-prd` §10.2) **and** matches the actual Stitch core HTML exports (which actively use `#3B82F6`/`#2563EB` and `#7C3AED`), whereas `design_system_1.md` alone removes Blue/Pink and introduces a green-tinted `#0F1413` background.
- **Impact on Stitch UI Consistency:** High fidelity to all 10 Dark/Light core HTML screen pairs while keeping onboarding's `#F97316`/`#7C3AED` accents harmonious.
- **Impact on Existing Flutter Architecture:** Zero architectural change; updates only `design_tokens.dart`, `liquid_glass_theme.dart`, and `app_theme.dart` without touching providers, Drift, or domain logic.
- **Reversible Later:** **Yes** — all colors are centralized in `ThemeExtension<LiquidGlassThemeExtension>` and `AppColors`.

---

### Decision #2 — Font Bundling (`Manrope` & `Inter`)
- **Why Necessary:** Stitch specifies `Manrope` (display/headings) and `Inter` (body/labels), whereas `pubspec.yaml` currently has neither `google_fonts` nor local `.ttf` assets, and `AppTypography` uses the OS default font.
- **Documented Options:**
  1. Bundle offline `.ttf` font files under `assets/fonts/` in `pubspec.yaml`.
  2. Add `google_fonts` dependency.
- **Recommended Option:** **Bundle offline `.ttf` font files under `assets/fonts/` in `pubspec.yaml`**.
- **Reason:** Consistent with the mandatory **offline-first** Android guarantee (`01-prd` §15, `02-prd`): bundled `.ttf` fonts work with zero internet access, avoid runtime network/cache errors, and render deterministically in Flutter widget tests.
- **Clarification Needed (`NEEDS CLARIFICATION`):** Confirm who supplies the `Manrope` and `Inter` `.ttf` files (or whether system fallback remains until Batch 1 receives the font assets).
- **Impact on Stitch UI Consistency:** Exact typographic match to Stitch `code.html` and `design_system_1.md`.
- **Impact on Existing Flutter Architecture:** Adds font asset declarations in `pubspec.yaml` and `fontFamily` properties in `AppTypography` (`design_tokens.dart`); no logic or dependency risk.
- **Reversible Later:** **Yes** — `AppTypography` can switch font families or `google_fonts` at any time.

---

### Decision #3 — Habit Creation UI & Focus Timer (Scope Decision)
- **Why Necessary:** Stitch visuals include two capabilities not currently implemented in the codebase:
  - *(a)* Habit listing & creation UI (`resolutions_milestones_*`, `create_edit_goal_habit_*`), whereas `lib/features/habits/` currently contains domain/data + `PauseHabit`, `ResumeHabit`, `ArchiveHabit`, `UnarchiveHabit` (`habit_lifecycle_providers.dart`), with **no `CreateHabit` use case or Habits UI**.
  - *(b)* A `"Start Focus Timer (8m left)"` action in `today_task_execution_*`, whereas no timer service exists.
- **Documented Options:**
  - **Focus Timer (Batch 3):** (1) Keep an **in-session timer**, or (2) **Manual duration entry only**.
  - **Habit Creation UI (Batch 4):** Options are **not explicitly enumerated** in Section 9 (prior `docs/32` deferred full Habits UI to Phase 6).
- **Recommended Option:**
  - **Focus Timer:** **Manual duration entry only** in Batch 3 (reusing `CompleteDailyTask` / `LogPartialDailyTask` / `CompleteDailyTask.startTask`).
  - **Habit Creation UI:** **`NEEDS CLARIFICATION`** — clarify whether Batch 4 should (i) display the existing Habits list + `Pause`/`Resume`/`Archive`/`Unarchive` actions only (deferring `CreateHabit` UI/use case to Phase 6 per `docs/32`), or (ii) introduce a minimal `CreateHabit` use case + form alongside Goals in Batch 4.
- **Reason:** Prevents inventing unverified timer state or expanding Batch 3/4 scope into new domain use cases without explicit owner sign-off.
- **Impact on Stitch UI Consistency:** `today_task_execution_*` omits the live countdown widget (retaining `-5/+5 min` duration steppers and partial logging); `resolutions_milestones_*` shows the `Resolutions | Habits` toggle cleanly either way.
- **Impact on Existing Flutter Architecture:** Manual duration entry preserves existing Phase 5.3–5.5 providers untouched. Adding `CreateHabit` later only adds a new use case + UI form without altering Drift tables (`habits` table already exists in `v4`).
- **Reversible Later:** **Yes** — both an in-session focus timer and `CreateHabit` UI can be added cleanly in a later batch or Phase 6.

---

### Decision #4 — Profile `"Local-first encrypted storage"` & `"Export personal history"`
- **Why Necessary:** `profile_settings_dark/light` displays a `"Local-first encrypted storage: On"` toggle and `"Export personal history"` row, but the current Drift/SQLite database (`app_database.dart`) is unencrypted standard SQLite and no export use case exists.
- **Documented Options:**
  1. **Omit / defer** those badges/rows until implemented.
  2. Mark them **`"Coming soon"`**.
- **Recommended Option:** **Omit / defer** unimplemented encryption and export controls (displaying an honest `"Local-first offline storage (SQLite)"` informational row instead; or marking `"Export personal history"` as `"Coming soon"` only if visual slot parity is desired).
- **Reason:** Showing `"Encrypted storage: On"` when data is unencrypted violates accuracy and security transparency; omitting or clearly labeling unbuilt features preserves user trust and avoids fake toggles.
- **Impact on Stitch UI Consistency:** Minor visual simplification in `ProfileScreen` while preserving the Stitch card layout and working `Dark | Light | System` theme switcher (`themeModeProvider`) + `TimezoneService` display.
- **Impact on Existing Flutter Architecture:** Zero impact; avoids premature `sqlcipher` or file-export dependencies before Batch 6 / Phase 6.
- **Reversible Later:** **Yes** — controls can be enabled once SQLite encryption or JSON/CSV export is implemented.

---

## 3. Summary & Batch 1 Readiness

- **Four Decisions Awaiting Owner Approval:**
  1. **#1 Brand Color Reconciliation:** Hybrid (`#080A10`/`#F8F6F4` + Blue/Pink/Violet/Orange) vs. strict `design_system_1.md` (`#0F1413` + Orange/Violet/Teal).
  2. **#2 Font Bundling (`Manrope` & `Inter`):** Offline `.ttf` assets vs. `google_fonts` *(confirm `.ttf` asset supply)*.
  3. **#3 Habit Creation UI & Focus Timer:** Manual duration entry vs. in-session timer; clarify Habit creation scope for Batch 4 (`NEEDS CLARIFICATION`).
  4. **#4 Profile Encryption & Export:** Omit/defer vs. `"Coming soon"`.
- **Recommended Choices:**
  - **#1:** Proposed Hybrid palette (with `#080A10` dark canvas, `#F8F6F4` light canvas, Blue `#3B82F6`, Pink `#EC4899` + Violet `#7C3AED`, Orange `#F97316`).
  - **#2:** Bundle offline `.ttf` assets for `Manrope` and `Inter`.
  - **#3:** Manual duration entry only in Batch 3; clarify Habit creation scope before Batch 4.
  - **#4:** Omit/defer unimplemented encrypted-storage/export toggles (or label `"Coming soon"`).
- **Unresolved Questions:**
  1. Should `darkCanvas` use `#080A10` (PRD/Blueprint primary) or `#0B0F10` (Stitch HTML)?
  2. Can `Manrope` and `Inter` `.ttf` files be provided/bundled into `assets/fonts/` for Batch 1?
  3. For Batch 4 (`Goals`), should `CreateHabit` UI/use case be included now or remain deferred to Phase 6 while listing existing Habits + `Pause`/`Resume`/`Archive`?
- **Readiness for Batch 1:** **Yes — ready to begin Batch 1 immediately once Decisions #1 and #2 (plus dark canvas hex `#080A10` vs `#0B0F10` and `.ttf` asset availability) are approved.** Decisions #3 and #4 only gate Batches 3/4/6 and do not block Batch 1.
