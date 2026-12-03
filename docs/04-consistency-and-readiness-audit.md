# Final Documentation Consistency & Implementation-Readiness Audit
## Module: Resolution Management (Pre-Flutter Implementation Gate)

**Documents Audited:**
1. [README.md](../README.md)
2. [01-prd-resolution-management.md](01-prd-resolution-management.md) (PRD v1.1)
3. [02-prd-analysis-and-opinion.md](02-prd-analysis-and-opinion.md)
4. [03-technical-and-domain-spec.md](03-technical-and-domain-spec.md)

**Audit Status:** **PASS (after 10 cross-document defects identified and resolved in v1.1 specs during this audit).**

---

## Executive Summary of Defects Found & Resolved During Audit

Before patching, cross-checking the four documents uncovered **10 concrete consistency/readiness defects**:

| ID | Defect Found | Severity | Resolution Applied |
|---|---|---|---|
| **AUD-01** | **Duplicate task unique key mismatch** across `01-prd` (`(resolution_id, schedule_version_id, local_date)` vs `(resolution_id, local_date)` vs `(resolution_id, task_date, slot_key)`) — keying by `schedule_version_id` would allow duplicate tasks on the day of a mid-day schedule edit. | **High** | Unified across `01-prd` and `03-technical-spec` to `(resolution_id, local_date, slot_index)` (`slot_index = 0` for MVP). |
| **AUD-02** | **Closed pause interval off-by-one bug** in `03-technical-spec` §2.2 (`[paused_local_date, resumed_local_date]`) excluded the resume day itself and gave 1 day for same-day pause+resume. | **High** | Standardized to **half-open** `[paused_local_date, resumed_local_date)` when resumed and **closed** `[paused_local_date, today]` while currently paused. |
| **AUD-03** | **Past `start_date` / `Draft` pre-activation days polluted Consistency** in `03-technical-spec` §2.2 (looped from `start_date` even though Edge Case #1 generates no retroactive tasks). | **High** | Added `first_activated_local_date` to `resolutions` and anchored Consistency at `max(start_date, first_activated_local_date)`. |
| **AUD-04** | **`Draft` Step-1 save contradicted `NOT NULL` schema** (`01-prd` §6.3 allows Save Draft with Title only, while `03-technical-spec` had `category` and `start_date` as `NOT NULL`). | **Medium** | Made `category` and `start_date` nullable for `draft` and added DB `CHECK (status = 'draft' OR (category IS NOT NULL AND start_date IS NOT NULL))`. |
| **AUD-05** | **Internal lifecycle contradiction in `01-prd` §5.2:** Table listed `Archived -> Active`, while clarification directly below said `Archived -> Paused`. Also terminal unarchive wasn't listed. | **Medium** | Updated §5.2 table to `Archived -> Paused` (for prior `Active`/`Paused`) and `Archived -> Completed / Not Achieved` (for prior terminal states). |
| **AUD-06** | **Partial completion weighting ambiguity** (`01-prd` §7.2 allowed "optionally weighted 0.5", while `03-technical-spec` §2.2 used strict `completed` count). | **Medium** | Locked strict `completed` count in `01-prd` §7.2 and `03-technical-spec` §2.3, with `partially_completed` always reported separately. |
| **AUD-07** | **Schedule math gaps for `custom_interval` and `weekly` (`weekly_target_count`):** Missing `interval_anchor_date` and missing weekly consistency rule. | **High** | Added `interval_anchor_date` to `resolution_schedules` and explicit weekly-bucket Consistency formula in `03-technical-spec` §2.3. |
| **AUD-08** | **Reminder & audit schema gaps:** Missing `reminder_days_mask`, `deadline_reminder_days_before`, `resume_nudge_at`, and `event_type` separation in audit log (`to_status` mixed non-status events). | **Medium** | Added missing reminder columns and refactored `resolution_status_history` -> `resolution_audit_events` with explicit `event_type`. |
| **AUD-09** | **Missing SQLite constraints, partial unique indexes, and migration rules** in `03-technical-spec`. | **High** | Added §1.7 (all indexes & partial unique constraints) and §1.8 (`PRAGMA foreign_keys = ON`, Drift `schemaVersion`, `SchemaVerifier`). |
| **AUD-10** | **MVP scope mismatch** between `01-prd` (`Custom` schedule in MVP) and `02-prd-analysis` §5.4 (`Custom interval` in MVP 1.1). | **Low** | Aligned `02-prd-analysis` §5.4 to include all 4 schedule types in MVP 1.0. |

---

## 1. Requirements Traceability

### 1.1 Product Requirements -> Technical Implementation Map

| PRD Section / Feature | Technical Component (`03-technical-and-domain-spec.md`) | Status |
|---|---|---|
| **§5** Lifecycle States & Transitions | `resolutions.status`, `pre_archive_status`, `resolution_audit_events` + Domain UseCases | Covered |
| **§6.2A** Basic Info (`title`, `description`, `motivation`, `category`, `priority`, `cover/icon`) | `resolutions` columns + `CHECK` length/non-draft constraints | Covered |
| **§6.2B** Duration & Timeframe (Presets, Custom, Ongoing, Timezone) | `start_date`, `end_date` (nullable), `timezone`, Preset `$N - 1$` day rule | Covered |
| **§6.2C** Measurable Targets & Attribution | `target_value`, `target_unit`, `achieved_value`, `target_progress_logs` | Covered |
| **§6.2C** Milestones (flat checklist) | `resolution_milestones` + `uq_milestone_sequence` | Covered |
| **§6.2D** Schedules (`daily`, `selected_weekdays`, `weekly`, `custom_interval`) & Versioning | `resolution_schedules` (`effective_from`, `effective_to`, `uq_schedule_current`) | Covered |
| **§6.2E** Reminders, Quiet Hours & Resume Nudge | `reminders_enabled`, `reminder_days_mask`, `reminder_offset_minutes`, `deadline_reminder_days_before`, `resume_nudge_at`, `ResolutionReminderPort` | Covered (Quiet Hours owned by Notification Engine via port) |
| **§7.1–7.5** Four Independent Progress Dimensions | Domain calculators in §2.2–§2.5 (`TimeProgress`, `ConsistencyResult`, `TargetProgress`, `MilestoneProgress`) | Covered |
| **§8** Management Actions (`Edit`, `Pause`, `Resume`, `Extend`, `Complete`, `Not Achieved`, `Archive`) | UseCases + `resolution_pause_history` + `resolution_audit_events` + `DailyScheduleSyncPort` + `ResolutionReminderPort` | Covered |
| **§9.1** Daily Activity Integration | `DailyScheduleSyncPort` + `(resolution_id, local_date, slot_index)` unique contract | Covered |
| **§9.2** Home Dashboard Prioritization | Priority Comparator (§3) + `idx_resolutions_status_priority` | Covered |
| **§10** Detail Screen & Liquid Glass UI / A11y | Presentation layer (`features/resolutions/presentation/` — to be scaffolded in Flutter) | UI layer is PRD-specified; no Dart widgets yet (expected pre-code) |
| **Adaptive Assistant Integration** | `ResolutionSignalsProvider` (excludes raw `motivation` text) | Covered |

### 1.2 Business Rules (`BR-01` – `BR-20`) Traceability & Test Matrix

| Rule | Rule Summary | Technical Enforcement | Required Automated Test Case |
|---|---|---|---|
| **BR-01** | Cannot be `Active` without required fields | Domain activation validator + DB `CHECK (status = 'draft' OR (category IS NOT NULL AND start_date IS NOT NULL))` | `activate_resolution_rejects_missing_category_or_blank_title` |
| **BR-02** | `end_date >= start_date` | Domain validator + DB `CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)` | `create_or_extend_rejects_end_date_before_start_date` |
| **BR-03** | `Completed` cannot generate new tasks | Lifecycle guard + `DailyScheduleSyncPort.cancelFutureTasks` on complete | `complete_resolution_cancels_future_tasks_and_blocks_generation` |
| **BR-04** | `Paused` cannot generate future tasks | `status == active` guard in sync/boot worker + `cancelFutureTasks` on pause | `paused_resolution_emits_zero_tasks_across_sync_and_reboot` |
| **BR-05** | Edits preserve past activity records | `ScheduleVersion` effective-dating + read-only `ActivityLog` link | `edit_schedule_mid_month_preserves_past_activity_logs` |
| **BR-06** | Passing deadline never auto-completes | No timer/cron mutates `status` to `completed`; only user UseCase does | `past_deadline_resolution_stays_active_with_100pct_time` |
| **BR-07** | Time & Target progress kept separate | Distinct value objects (`TimeProgress` vs `TargetProgress`) | `progress_calculator_returns_independent_time_and_target` |
| **BR-08** | Future activities never count as missed | Date walk bounded by `min(today, end_date)` + `today` unresolved guard | `consistency_excludes_future_dates_and_unresolved_today` |
| **BR-09** | Paused periods excluded from consistency | Skip dates in `[paused_local_date, resumed_local_date)` / `[paused, today]` | `consistency_excludes_paused_week_under_both_policies` |
| **BR-10** | Historical status transitions preserved | Append-only `resolution_audit_events` on every transition | `lifecycle_transitions_append_immutable_audit_events` |
| **BR-11** | Target changes don't erase achievement | `target_progress_logs` untouched when `target_value` updates | `update_target_value_recalculates_percent_without_losing_achieved` |
| **BR-12** | Priority is user-controlled | No background job/port has write access to `resolutions.priority` | `signals_provider_is_read_only_on_priority` |
| **BR-13** | Closing as `Not Achieved` keeps history | Sets `status = 'not_achieved'`, `closed_at`; zero cascading deletes | `close_not_achieved_retains_logs_milestones_and_pauses` |
| **BR-14** | `Archived` remains recoverable | Sets `status = 'archived'`, `pre_archive_status`; queryable in Archive | `archive_and_unarchive_restores_prior_state_safely` |
| **BR-15** | Stable unique ID | UUIDv7 assigned on entity creation | `created_resolution_retains_stable_uuid_across_updates` |
| **BR-16** | Date calculations respect timezone | `YYYY-MM-DD` local dates + device TZ sync on TZ change | `timezone_shift_preserves_calendar_dates_without_off_by_one` |
| **BR-17** | Prevent duplicate schedule/task generation | `uq_schedule_current` + `(resolution_id, local_date, slot_index)` upsert | `repeated_sync_and_midday_edit_never_duplicates_task` |
| **BR-18** | Schedule edits affect future only | `effective_from = today` closes previous `effective_to = yesterday` | `schedule_edit_uses_old_rules_before_effective_from` |
| **BR-19** | Completion requires explicit user confirmation | UI confirmation + explicit `CompleteResolutionUseCase` | `reaching_100pct_target_does_not_auto_complete` |
| **BR-20** | Hard delete restricted to `Draft` or double-confirmed `Archived` | Repository `hardDelete` throws if `status` not in `{draft, archived}` | `hard_delete_rejects_active_paused_completed_resolutions` |

### 1.3 Traceability Delta Check
- **Requirements without technical implementation:** None remaining for Resolution Management domain/data. Presentation widgets (`Liquid Glass` cards, guided wizard screens) are intentionally deferred to the Flutter implementation phase. Global `quiet_hours` storage belongs to **User Profile / Notification Engine** (consumed via `ResolutionReminderPort`).
- **Technical components without PRD requirement:** `resolutions.deleted_at` is reserved strictly for future Phase 2 cloud-sync tombstones; all MVP queries must filter `deleted_at IS NULL` (or omit tombstoning until Phase 2 migration if preferred—keeping the column nullable & unused in MVP is low-risk as long as repository base queries enforce `deleted_at IS NULL`).

---

## 2. Lifecycle Validation

### 2.1 Complete Transition Matrix (`6 × 6` + Hard Delete)

| From \ To | `Draft` | `Active` | `Paused` | `Completed` | `Not Achieved` | `Archived` | `Hard Delete` |
|---|---|---|---|---|---|---|---|
| **`Draft`** | — | **VALID** (`BR-01`) | INVALID | INVALID | INVALID | **VALID** | **VALID** (`BR-20`) |
| **`Active`** | INVALID | — | **VALID** | **VALID** (`BR-19`) | **VALID** | **VALID** (warns & stops tasks) | INVALID |
| **`Paused`** | INVALID | **VALID** (Resume) | — | **VALID** (closes pause row) | **VALID** (closes pause row) | **VALID** (closes pause row) | INVALID |
| **`Completed`** | INVALID | INVALID (must Clone) | INVALID | — | INVALID | **VALID** | INVALID |
| **`Not Achieved`** | INVALID | INVALID (must Clone) | INVALID | INVALID | — | **VALID** | INVALID |
| **`Archived`** | **Clone Only** (new ID) | INVALID (must Unarchive to `Paused` first) | **VALID** (if `pre_archive_status` was `active`/`paused`) | **VALID** (if `pre_archive_status` was `completed`) | **VALID** (if `pre_archive_status` was `not_achieved`) | — | **VALID** (double-confirmed, `BR-20`) |

### 2.2 Lifecycle Invariants Verified
1. **Invalid transitions rejected:** Every cell marked `INVALID` must throw a `DomainTransitionException` in the state-machine UseCase before touching Drift.
2. **No resurrection of terminal resolutions:** `Completed` and `Not Achieved` cannot mutate back to `Active` directly (`BR-10`); users clone them into a new `Draft` to restart cleanly.
3. **No orphaned open pause rows:** Transitioning `Paused -> Completed`, `Paused -> Not Achieved`, or `Paused -> Archived` closes the open `resolution_pause_history` row (`resumed_at = occurred_at`, `resumed_local_date = today`, `extended_days_applied = 0`).
4. **History preservation across all non-delete transitions:** `resolution_audit_events`, `resolution_pause_history`, `target_progress_logs`, `resolution_schedules`, and Daily Accountability `ActivityLog` remain intact across `Pause`, `Resume`, `Extend`, `Complete`, `Not Achieved`, and `Archive`.

---

## 3. Database Validation

### 3.1 Schema, Foreign Keys & Deletion Policies
- **Foreign Keys:** All child tables (`resolution_schedules`, `resolution_milestones`, `resolution_pause_history`, `resolution_audit_events`, `target_progress_logs`) reference `resolutions(id)` with `ON DELETE CASCADE`, enforced by `PRAGMA foreign_keys = ON`.
- **Deletion Policy Safety:** Because `Hard Delete` is blocked (`BR-20`) for `Active`, `Paused`, `Completed`, and `Not Achieved` resolutions, `ON DELETE CASCADE` only executes when deleting a `Draft` (which has no activity history) or permanently purging from `Archived` after double confirmation.
- **Orphaned Cross-Module Logs:** Daily Accountability's `daily_tasks` / `activity_logs` must handle resolution hard-delete from `Archived` cleanly (cascade or nullify + cleanup via `DailyScheduleSyncPort`).

### 3.2 Constraints, Indexes & Integrity Guards
- **Draft vs. Active validation (`BR-01`):** `CHECK (status = 'draft' OR (category IS NOT NULL AND start_date IS NOT NULL))`.
- **Date invariant (`BR-02`):** `CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)`.
- **Single active schedule (`BR-17`):** `uq_schedule_current` partial unique index ensures `effective_to IS NULL` appears at most once per `resolution_id`.
- **Single open pause:** `uq_open_pause` partial unique index ensures at most one `resumed_at IS NULL` row per `resolution_id`.
- **Idempotent target attribution:** `uq_progress_activity_source` ensures completing/editing a `DailyTask` never inserts two `target_progress_logs` rows for the same `source_activity_log_id`. Reversing a task deletes/updates that row transactionally and recalculates `resolutions.achieved_value`.
- **Idempotent daily task generation (`BR-17`):** Port contract enforces `UNIQUE(resolution_id, local_date, slot_index)` inside Daily Accountability, preventing duplicates on timezone change, app restart, or mid-day schedule edits.

### 3.3 Migration & Timezone Readiness
- Pure calendar dates stored as `YYYY-MM-DD` strings eliminate timezone drift on `start_date`, `end_date`, `effective_from`, and `paused_local_date`.
- UTC epoch millis stored exclusively for audit timestamps (`created_at`, `updated_at`, `paused_at`, `resumed_at`, `completed_at`, `closed_at`, `archived_at`).
- Drift `MigrationStrategy` requires `schemaVersion` increments + `stepByStep` migrations + automated `SchemaVerifier` tests (no `destructiveFallback`).

---

## 4. Calculation Validation (Numerical Proofs)

### 4.1 Time Progress & Remaining Duration
**Preset check:** `90 days` starting `2026-01-01` -> `end_date = 2026-01-01 + 89 days = 2026-03-31`. `daysBetweenInclusive(2026-01-01, 2026-03-31) = 90` days.

- **Case A — Normal Active (`start=Jan 1`, `end=Mar 31`, 90 days, `today=Jan 30`):**
  - `effectivePlannedDays = 90`
  - `activeElapsedDays = daysBetweenInclusive(Jan 1, Jan 30) = 30`
  - `timeProgressPercent = (30 / 90) * 100 = 33.33%`
  - `daysUntilDeadline = Mar 31 - Jan 30 = 60 days left` (`30 + 60 = 90`).
- **Case B — Future Start (`start=Jan 10`, `end=Jan 19`, 10 days, `today=Jan 5`):**
  - `today < start_date` -> `activeElapsedDays = 0`, `timeProgressPercent = 0.0%`, `"Starts in 5 days"`.
- **Case C — Currently Paused with `extend_deadline` (`start=Jan 1`, `end=Jan 10`, 10 days; paused `Jan 4`, `today=Jan 15`, still paused):**
  - Paused interval: `[Jan 4, Jan 15]` (closed).
  - `effectivePlannedDays = 10 - 0 = 10`.
  - `upperBound = min(Jan 15, Jan 10) = Jan 10`.
  - Days in `[Jan 1, Jan 10]` not in `[Jan 4, Jan 15]` = `{Jan 1, Jan 2, Jan 3}` = `3`.
  - `timeProgressPercent = (3 / 10) * 100 = 30.0%` (frozen!).
- **Case D — Resumed with `extend_deadline` (resumed on `Jan 7`):**
  - `extendedDays = daysBetween(Jan 4, Jan 7) = 3` -> `end_date` shifts `Jan 10 -> Jan 13`, `extended_days_applied = 3`.
  - Closed pause interval: `[Jan 4, Jan 7)` = `{Jan 4, Jan 5, Jan 6}`.
  - On `today = Jan 7`: `effectivePlannedDays = daysBetweenInclusive(Jan 1, Jan 13) - 3 = 13 - 3 = 10`. `activeElapsedDays` (`Jan 1..3` + `Jan 7`) = `4`. `timeProgress = 40.0%`. `daysUntilDeadline = Jan 13 - Jan 7 = 6 days left` (`4 + 6 = 10`).
  - Same-day pause & resume (`paused=Jan 4`, `resumed=Jan 4`): `[Jan 4, Jan 4)` = empty -> `extendedDays = 0`, `Jan 4` remains active!
- **Case E — Paused with `keep_deadline` (`start=Jan 1`, `end=Jan 10`, paused `Jan 4..Jan 7`):**
  - `end_date` stays `Jan 10`, `extended_days_applied = 0`.
  - Pause policy is `keep_deadline`, so time clock does NOT freeze: on `today = Jan 7`, `activeElapsedDays = 7`, `timeProgressPercent = 70.0%`, `daysUntilDeadline = 3 days left`.
- **Case F — Past Deadline (`start=Jan 1`, `end=Jan 10`, `today=Jan 15`, still `Active`):**
  - `upperBound = min(Jan 15, Jan 10) = Jan 10` -> `activeElapsedDays = 10`, `timeProgress = 100.0%`.
  - `daysUntilDeadline = Jan 10 - Jan 15 = -5` -> `"5 days overdue"`. Status remains `Active` (`BR-06`).
- **Case G — Ongoing (`end_date = null`, `start=Jan 1`, paused `Jan 4..Jan 7`, `today=Jan 10`):**
  - Active days in `[Jan 1, Jan 10]` excluding `[Jan 4, Jan 7)` = `10 - 3 = 7`. Renders `"Day 7"` (no percentage bar).

### 4.2 Activity Consistency
**Scenario:** Resolution activated on `Jan 1` (`start=Jan 1`).
- Schedule v1 (`effective_from=Jan 1`, `effective_to=Jan 7`): `Daily` (7 days).
- Paused `Jan 5` to `Jan 7` (resumed `Jan 7`, so `[Jan 5, Jan 7)` = `Jan 5, Jan 6` excluded).
- Schedule v2 (`effective_from=Jan 8`, `effective_to=null`): `Mon/Wed/Fri` (say Jan 8 is Thu, Jan 9 is Fri, Jan 10 is Sat, Jan 11 is Sun, Jan 12 is Mon).
- On `today = Jan 12` at 8:00 AM (Jan 12 task still `not_started`):
  - **Jan 1–4** (v1 Daily): `Completed` on Jan 1, 2, 4; `Missed` on Jan 3 -> `3 / 4`.
  - **Jan 5–6**: Excluded (paused, `BR-09`).
  - **Jan 7** (v1 Daily, resume day): `Partially completed` -> counts in `eligible` (`+1`), `0` in `completedCount`, `+1` in `partialCount`.
  - **Jan 8–11** (v2 Mon/Wed/Fri): Jan 8 (Thu, unscheduled -> skip), Jan 9 (Fri -> `Completed`), Jan 10–11 (Sat/Sun, unscheduled -> skip) -> `1 / 1`.
  - **Jan 12** (today, `not_started`): Excluded until resolved (`BR-08` guard).
  - **Result:** `completedCount = 3 + 0 + 1 = 4`; `eligibleCount = 4 + 1 + 1 = 6`; `consistencyPercent = (4 / 6) * 100 = 66.67%` (with breakdown: `4 completed, 1 partial, 1 missed, 0 skipped`).

### 4.3 Target Progress & Milestone Progress
- **Target Overshoot:** `target_value = 20`, `achieved_value = 25` -> `rawPercent = 125.0%`, `barFraction = 1.0` (capped at `100%`), `isOvershot = true`.
- **Mid-flight Target Edit:** User edits `target_value` from `20` to `40`; `achieved_value` remains `25` (`BR-11`) -> `rawPercent = 62.5%`, `barFraction = 0.625`, `isOvershot = false`.
- **Milestones:** 6 total, 3 completed -> `(3 / 6) * 100 = 50.0%` (`3 of 6 milestones`).

### 4.4 Priority Ranking Tie-Breaker Proof
Suppose `today = 2026-12-02` and we have 5 `Active` resolutions:
1. `R1`: `High`, `end_date = 2026-12-01` (overdue by `-1` day), `created = Nov 1`
2. `R2`: `High`, `end_date = 2026-12-10` (`+8` days), `created = Oct 1`
3. `R3`: `High`, `end_date = null` (Ongoing), `created = Sep 1`
4. `R4`: `Medium`, `end_date = 2026-12-03` (`+1` day), `created = Nov 10`
5. `R5`: `Medium`, `end_date = 2026-12-03` (`+1` day), `created = Nov 5`

**Sorted Order:**
1. **`R1`** (`High`, `-1` day overdue beats `+8` days)
2. **`R2`** (`High`, dated beats ongoing `R3`)
3. **`R3`** (`High`, ongoing)
4. **`R5`** (`Medium`, `+1` day, earlier `created_at = Nov 5` beats `Nov 10`)
5. **`R4`** (`Medium`, `+1` day, `Nov 10`)

---

## 5. Implementation-Readiness Sign-Off

All four documents are now **internally consistent**, mathematically verified, and ready for Flutter implementation in `features/resolutions/` (`domain` -> `data` (Drift) -> `presentation` (Riverpod + Liquid Glass UI)).
