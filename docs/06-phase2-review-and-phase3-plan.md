# Phase 2 Verification Review & Phase 3 Design System Plan

**Review Date:** 2026-12-02  
**Baseline Verified:** `flutter analyze` (`0` issues), `flutter test` (`38/38` passed)

---

## 1. Phase 2 Audit Against Audited Documentation (`docs/01`–`05`)

### Confirmed Compliant
- **Feature-First Architecture (`05-phase1-architecture-plan.md`):** Domain calculators, entities, lifecycle policy, ports, and UseCases live strictly inside `lib/features/resolutions/domain/` with zero Flutter UI or Drift dependencies. Data persistence is isolated behind `ResolutionRepository` and `DriftResolutionRepository`.
- **Lifecycle Matrix (`01-prd` §5.2, `04-consistency-audit` §2.1):** `ResolutionLifecyclePolicy` enforces all valid and invalid `6 × 6` transitions, `UnarchiveResolution` restores prior `active`/`paused` to `paused` and terminal states to themselves, and `CompleteResolution` / `CloseNotAchieved` / `ArchiveResolution` close any open `ResolutionPauseRecord`.
- **Independent Progress & Priority (`BR-06`, `BR-07`, `BR-12`):** `TimeProgressCalculator`, `ActivityConsistencyCalculator`, `TargetProgressCalculator`, `MilestoneProgressCalculator`, and `ResolutionPriorityRanker` are pure, independently testable, and never collapse dimensions or mutate `priority`.
- **Schedule Versioning & Target Attribution (`BR-05`, `BR-11`, `BR-18`):** `EditResolution` and `ResolutionLocalDataSource._upsertEffectiveSchedule` version schedules cleanly (including safe same-day replacement), and `RecordTargetProgress` records/updates activity-linked rows and reversible adjustments transactionally.

### Untested Business Rules / Lifecycle Edge Cases Identified in the 38-Test Suite
While all **38 existing tests pass**, inspecting test coverage reveals the following minor gaps that should be covered in dedicated regression tests (without altering already-correct business logic):

1. **`BR-20` Archived Hard-Delete Path:** `drift_resolution_repository_test.dart` verifies that `hardDelete` rejects `Active` and allows `Draft`, but does not yet have an explicit test deleting an `Archived` resolution (and verifying cascade deletion of child rows).
2. **`Paused -> Not Achieved` and `Paused -> Archived` Open-Pause Closure:** `CompleteResolution` from `Paused` is tested for closing the open pause row, whereas direct `CloseNotAchieved` and `ArchiveResolution` from `Paused` are implemented with the same guard but lack dedicated `Paused`-origin test cases.
3. **`UnarchiveResolution` for `Not Achieved` and `Draft`:** `Active -> Archived -> Paused` and `Completed -> Archived -> Completed` are tested; `Not Achieved -> Archived -> Not Achieved` and `Draft -> Archived -> Draft` are untested.
4. **Terminal Edit & Invalid Extend Guards:** Rejecting `EditResolution` on `Completed`/`Not Achieved`, rejecting `ExtendDeadline` earlier than `today` or `<= current endDate`, and rejecting invalid `Pause -> Pause` or `Draft -> Complete` at the UseCase layer are verified at the policy unit level (`resolution_lifecycle_policy_test.dart`) rather than end-to-end UseCase calls.
5. **Cross-Timezone Travel Day Deduplication (`Edge Case #12`):** `ResumeResolution` updates `resolution.timezone` on timezone change (`Edge Case #11`), while full same-day travel deduplication depends on the future `Daily Accountability` adapter honoring `(resolution_id, local_date, slot_index)`.

---

## 2. Documented Phase 2 Remaining Limitations

1. **Missing `ToggleMilestone` UseCase:** `resolution_milestones` table, entity, mapper, and `MilestoneProgressCalculator` exist, and `CreateOrSaveDraft` persists initial milestones, but an interactive `ToggleMilestone` / `UpdateMilestones` UseCase is not yet implemented (will be added when wiring the Resolution Detail Screen).
2. **No-Op Cross-Module Port Adapters:** `resolution_providers.dart` binds `dailyScheduleSyncPortProvider` and `resolutionReminderPortProvider` to `_NoopDailyScheduleSyncPort` and `_NoopResolutionReminderPort`, and `ResolutionSignalsProvider` has no concrete provider yet. These remain stubs until the Daily Accountability, Notification Engine, and Adaptive Assistant modules are built.
3. **Target Reversal Tracking via Structured Note:** `ResolutionLocalDataSource.reverseTargetProgressEntry` prevents double-reversal by matching `note LIKE 'reversal:<entryId>%'` on `adjustment` rows. If user-editable notes are later shown or edited on reversal rows, `schemaVersion 2` should introduce an explicit nullable `reversed_entry_id` column with a partial unique index.

---

## 3. Readiness Sign-Off for Phase 3

**Status: READY for Phase 3 (Design System Foundation & Presentation Integration).**  
The domain contracts, Drift persistence, Riverpod dependency graph, and 38 automated tests provide a stable foundation to build the Liquid Glass design system and showcase screen without touching core business logic.

---

## 4. Phase 3 Scope: Design System Foundation (Showcase First)

Aligned with `01-prd-resolution-management.md` §10.2 and `02-prd-analysis-and-opinion.md` §5.1:

- **Centralized Design Tokens (`lib/core/theme/design_tokens.dart`):** Blue (`#3B82F6`), Pink (`#EC4899`), Orange (`#F97316`), Deep Black dark mode (`#050608`), Frosted White light mode (`#F4F7FC` with high-contrast frosted card fills), spacing, radii, editorial typography, and `48.0 dp` minimum touch targets.
- **`ThemeExtension`-Based Themes (`lib/core/theme/liquid_glass_theme.dart`, `app_theme.dart`):** Full `lerp` + `copyWith` support for smooth Light/Dark switching.
- **Reusable Liquid Glass Components (`lib/core/widgets/`):**
  - `AmbientGlassScaffold` (selective `BackdropFilter` blur on header bar only, respecting `disableAnimations`)
  - `LiquidGlassCard` (120fps-safe gradient translucency + 1px gradient borders without per-card `BackdropFilter`)
  - `GlassStatusBadge` (icon + text + semantic tint; never color alone)
  - `GlassProgressBar` (accessible `Semantics`, reduced-motion aware)
  - `GlassPillButton` (`>= 48×48 dp` touch targets)
- **Dedicated Showcase Screen (`lib/features/design_showcase/design_showcase_screen.dart`):** Interactive Light/Dark mode toggle displaying tokens, typography, badges, progress bars, buttons, and cards. Full feature screens remain deferred to Phase 4.
