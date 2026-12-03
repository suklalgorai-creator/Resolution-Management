# Technical Domain, Data Model & Integration Specification
## Module: Resolution Management (Flutter + Riverpod + Drift)

This document translates the **Resolution Management PRD (v1.1)** into concrete domain models, SQLite/Drift schema definitions, constraints & indexes, migration rules, mathematical formulas, and cross-module port contracts.

---

## 1. Domain Entities & Relational Schema (Drift / SQLite)

> **SQLite Requirement:** Enable `PRAGMA foreign_keys = ON;` in Drift's `MigrationStrategy.beforeOpen` so all foreign keys and `ON DELETE CASCADE` rules are enforced at runtime.

### 1.1 `resolutions`
| Column | Type | Nullable | Constraints / Notes |
|---|---|---|---|
| `id` | `TEXT` (UUIDv7) | NO | Primary key (`BR-15`) |
| `owner_id` | `TEXT` | YES | Cloud user ID (null in guest-first MVP) |
| `title` | `TEXT` | NO | Trimmed, length `1..120` (`CHECK (length(trim(title)) BETWEEN 1 AND 120)`) |
| `description` | `TEXT` | YES | Optional context |
| `motivation` | `TEXT` | YES | "Why it matters" (local-only in MVP) |
| `category` | `TEXT` | YES | Nullable **only** while `status == 'draft'`; required on activation (`BR-01`) |
| `priority` | `TEXT` | NO | `high` \| `medium` \| `low`; default `'medium'` (`BR-12`) |
| `status` | `TEXT` | NO | `draft` \| `active` \| `paused` \| `completed` \| `not_achieved` \| `archived` |
| `pre_archive_status` | `TEXT` | YES | Prior status before `archived` (`active`, `paused`, `completed`, or `not_achieved`) |
| `icon_key` | `TEXT` | YES | Optional visual token |
| `accent_key` | `TEXT` | YES | `blue` \| `pink` \| `orange` |
| `start_date` | `TEXT` | YES | Local calendar date `YYYY-MM-DD`; nullable **only** while `status == 'draft'` (`BR-16`) |
| `end_date` | `TEXT` | YES | Local calendar date `YYYY-MM-DD`; `NULL` = Ongoing; `CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)` (`BR-02`) |
| `first_activated_local_date` | `TEXT` | YES | `YYYY-MM-DD`; set once on first `Draft -> Active` transition (anchors Consistency start) |
| `timezone` | `TEXT` | NO | IANA timezone ID (e.g., `Asia/Kolkata`); synced to current device TZ on change |
| `target_value` | `REAL` | YES | `CHECK (target_value IS NULL OR target_value > 0)` |
| `target_unit` | `TEXT` | YES | e.g., `books`, `pages`, `km`, `hours`, `sessions`, `INR`, custom |
| `achieved_value` | `REAL` | NO | Default `0.0`; `CHECK (achieved_value >= 0)`; maintained transactionally from `target_progress_logs` |
| `deadline_reminder_days_before` | `INTEGER` | YES | Optional lead days before `end_date` (e.g., `3` or `1`); null = disabled |
| `closure_reason` | `TEXT` | YES | Optional reflection tag/note on `not_achieved` |
| `created_at` | `INTEGER` | NO | Epoch millis (UTC) |
| `updated_at` | `INTEGER` | NO | Epoch millis (UTC) |
| `completed_at` | `INTEGER` | YES | Epoch millis (UTC) |
| `closed_at` | `INTEGER` | YES | Epoch millis (UTC) |
| `archived_at` | `INTEGER` | YES | Epoch millis (UTC) |
| `deleted_at` | `INTEGER` | YES | Reserved soft-delete tombstone for future cloud sync; all MVP queries filter `deleted_at IS NULL` |

**Table Check Constraint (`BR-01`):**
`CHECK (status = 'draft' OR (category IS NOT NULL AND start_date IS NOT NULL))`

> **Date Storage Rule:** Pure calendar dates (`start_date`, `end_date`, `first_activated_local_date`, `effective_from`, `effective_to`, `paused_local_date`, `resumed_local_date`, `logged_local_date`) are stored as ISO-8601 `YYYY-MM-DD` strings so travel across timezones never shifts intended calendar boundaries by ±1 day.

### 1.2 `resolution_schedules` (Effective-Dated Versions)
Supports `BR-05` and `BR-18`: schedule edits insert a new version with `effective_from` and close the prior version (`effective_to = new.effective_from - 1 day`).

| Column | Type | Nullable | Notes |
|---|---|---|---|
| `id` | `TEXT` (UUID) | NO | Primary key |
| `resolution_id` | `TEXT` | NO | FK -> `resolutions.id` (`ON DELETE CASCADE`) |
| `recurrence_type` | `TEXT` | NO | `daily` \| `selected_weekdays` \| `weekly` \| `custom_interval` |
| `selected_days_mask` | `INTEGER` | NO | Bitmask Mon(1), Tue(2), Wed(4), Thu(8), Fri(16), Sat(32), Sun(64); `127` for `daily` |
| `interval_days` | `INTEGER` | YES | Required (`>= 1`) when `recurrence_type == 'custom_interval'` |
| `interval_anchor_date` | `TEXT` | YES | `YYYY-MM-DD`; defaults to `effective_from` when `custom_interval` is used |
| `weekly_target_count` | `INTEGER` | YES | `1..7` when `recurrence_type == 'weekly'` in flexible N-times/week mode |
| `preferred_time_minutes` | `INTEGER` | YES | Minutes from midnight `0..1439` |
| `expected_duration_minutes` | `INTEGER` | YES | Optional planned minutes (`> 0`) |
| `daily_quantity` | `REAL` | YES | Optional target delta per scheduled session (`> 0`) |
| `reminders_enabled` | `INTEGER` | NO | Boolean `0`/`1`, default `0` |
| `reminder_days_mask` | `INTEGER` | YES | Nullable weekday bitmask; `NULL` inherits `selected_days_mask` |
| `reminder_offset_minutes` | `INTEGER` | NO | Default `0` (at `preferred_time_minutes`) |
| `effective_from` | `TEXT` | NO | `YYYY-MM-DD` inclusive |
| `effective_to` | `TEXT` | YES | `YYYY-MM-DD` inclusive (`NULL` = current active version; `>= effective_from`) |
| `created_at` | `INTEGER` | NO | Epoch millis (UTC) |

### 1.3 `resolution_milestones`
| Column | Type | Nullable | Notes |
|---|---|---|---|
| `id` | `TEXT` (UUID) | NO | Primary key |
| `resolution_id` | `TEXT` | NO | FK -> `resolutions.id` (`ON DELETE CASCADE`) |
| `title` | `TEXT` | NO | Non-empty trimmed |
| `description` | `TEXT` | YES | Optional |
| `sequence` | `INTEGER` | NO | `>= 0` display order |
| `is_completed` | `INTEGER` | NO | Boolean `0`/`1`, default `0` |
| `completed_at` | `INTEGER` | YES | Epoch millis (UTC) |
| `created_at` | `INTEGER` | NO | Epoch millis (UTC) |

### 1.4 `resolution_pause_history`
| Column | Type | Nullable | Notes |
|---|---|---|---|
| `id` | `TEXT` (UUID) | NO | Primary key |
| `resolution_id` | `TEXT` | NO | FK -> `resolutions.id` (`ON DELETE CASCADE`) |
| `paused_at` | `INTEGER` | NO | Epoch millis (UTC) |
| `paused_local_date` | `TEXT` | NO | `YYYY-MM-DD` in active timezone at pause |
| `resumed_at` | `INTEGER` | YES | Null while currently paused; set on Resume or direct closure/archive |
| `resumed_local_date` | `TEXT` | YES | `YYYY-MM-DD` |
| `reason` | `TEXT` | YES | Optional user reason |
| `pause_policy` | `TEXT` | NO | `extend_deadline` \| `keep_deadline` |
| `resume_nudge_at` | `INTEGER` | YES | Optional UTC epoch millis if user explicitly requested a resume reminder |
| `extended_days_applied` | `INTEGER` | NO | Default `0`; populated on Resume if `extend_deadline` |

### 1.5 `resolution_audit_events` (`BR-10`, `BR-11`)
Immutable audit log for both lifecycle transitions and non-status plan revisions.

| Column | Type | Nullable | Notes |
|---|---|---|---|
| `id` | `TEXT` (UUID) | NO | Primary key |
| `resolution_id` | `TEXT` | NO | FK -> `resolutions.id` (`ON DELETE CASCADE`) |
| `event_type` | `TEXT` | NO | `created` \| `status_changed` \| `deadline_extended` \| `target_updated` \| `schedule_updated` \| `priority_changed` |
| `from_status` | `TEXT` | YES | Previous lifecycle status |
| `to_status` | `TEXT` | NO | Current lifecycle status after event |
| `metadata_json` | `TEXT` | YES | Structured diff (e.g., old/new `end_date`, old/new `target_value`) |
| `occurred_at` | `INTEGER` | NO | Epoch millis (UTC) |

### 1.6 `target_progress_logs`
Solves `achieved_value` attribution across Daily Accountability and manual logs.

| Column | Type | Nullable | Notes |
|---|---|---|---|
| `id` | `TEXT` (UUID) | NO | Primary key |
| `resolution_id` | `TEXT` | NO | FK -> `resolutions.id` (`ON DELETE CASCADE`) |
| `delta_value` | `REAL` | NO | Positive or negative adjustment |
| `source_type` | `TEXT` | NO | `daily_task` \| `manual` \| `adjustment` |
| `source_activity_log_id` | `TEXT` | YES | Linked ActivityLog ID when `source_type == 'daily_task'` |
| `logged_local_date` | `TEXT` | NO | `YYYY-MM-DD` |
| `note` | `TEXT` | YES | Optional note |
| `created_at` | `INTEGER` | NO | Epoch millis (UTC) |

**Transactional Update Rule:** Whenever a row is inserted, updated (e.g., task changed from `Completed` to `Partially completed`), or deleted (e.g., task undone back to `Not started`) in `target_progress_logs`, recompute inside the same Drift transaction:
`achieved_value = MAX(0.0, COALESCE((SELECT SUM(delta_value) FROM target_progress_logs WHERE resolution_id = :id), 0.0))`.

---

### 1.7 Indexes & Uniqueness Constraints

| Table | Index / Constraint | Purpose |
|---|---|---|
| `resolutions` | `CREATE INDEX idx_resolutions_status_priority ON resolutions(status, priority, end_date, created_at) WHERE deleted_at IS NULL;` | Fast Home Dashboard priority ranking & list filtering |
| `resolution_schedules` | `CREATE UNIQUE INDEX uq_schedule_current ON resolution_schedules(resolution_id) WHERE effective_to IS NULL;` | Enforces at most **one** open current schedule version (`BR-17`) |
| `resolution_schedules` | `CREATE INDEX idx_schedule_effective_range ON resolution_schedules(resolution_id, effective_from, effective_to);` | Fast schedule lookup for historical Consistency date walks |
| `resolution_milestones` | `CREATE UNIQUE INDEX uq_milestone_sequence ON resolution_milestones(resolution_id, sequence);` | Deterministic milestone ordering |
| `resolution_pause_history` | `CREATE UNIQUE INDEX uq_open_pause ON resolution_pause_history(resolution_id) WHERE resumed_at IS NULL;` | Prevents multiple concurrent open pause intervals |
| `resolution_audit_events` | `CREATE INDEX idx_audit_resolution_time ON resolution_audit_events(resolution_id, occurred_at DESC);` | Fast history timeline rendering |
| `target_progress_logs` | `CREATE UNIQUE INDEX uq_progress_activity_source ON target_progress_logs(source_activity_log_id) WHERE source_activity_log_id IS NOT NULL;` | Prevents double-counting a single daily task completion |
| `target_progress_logs` | `CREATE INDEX idx_progress_resolution_date ON target_progress_logs(resolution_id, logged_local_date);` | Fast target log inspection |
| Daily Accountability `daily_tasks` (port contract) | `UNIQUE(resolution_id, local_date, slot_index)` (MVP `slot_index = 0`) | Prevents duplicate daily task generation across mid-day schedule edits or retries (`BR-17`) |

### 1.8 Drift Migration & Schema Versioning Policy
- Initial release uses `schemaVersion => 1` with `PRAGMA foreign_keys = ON`.
- Every subsequent schema change increments `schemaVersion`, adds an explicit `stepByStep` Drift migration block, and **never** uses `destructiveFallback` in production.
- Automated Drift schema tests (`verifySelf` / `SchemaVerifier`) must assert zero data loss across `v1 -> vN` migrations (`01-prd` §13.4).

---

## 2. Progress Calculation Specifications

Let `today` be the local calendar date in the user's current local timezone (`resolutions.timezone`, kept synced with device timezone per Edge Case #11).

### 2.1 Pause Interval Semantics
For any row `p` in `resolution_pause_history`:
- If `p.resumed_local_date != null` (closed pause): paused dates are the **half-open** interval **`[p.paused_local_date, p.resumed_local_date)`** (excludes `resumed_local_date`, so same-day pause+resume = `0` paused days and resume day is active).
- If `p.resumed_local_date == null` (currently paused): paused dates are the **closed** interval **`[p.paused_local_date, today]`**.

On **Resume** (or direct closure from `Paused`):
- If `p.pause_policy == 'extend_deadline'` and resuming to `Active` and `resolutions.end_date != null`:
  - `overlapStart = max(p.paused_local_date, resolution.start_date)`
  - `extendedDays = max(0, daysBetween(overlapStart, today))` (difference in calendar days, 0 if `today <= overlapStart`)
  - `resolution.end_date = resolution.end_date.addDays(extendedDays)`
  - `p.extended_days_applied = extendedDays`

### 2.2 Time Progress & Remaining Duration (`end_date != null`)
- **Preset convention:** Choosing an $N$-day preset from `start_date` sets `end_date = start_date.addDays(N - 1)`, so `daysBetweenInclusive(start_date, end_date) == N`.
- **Total extended pause days:** `totalExtendedPauseDays = SUM(p.extended_days_applied)` over closed `extend_deadline` pauses.
- **Effective planned days:** `effectivePlannedDays = max(1, daysBetweenInclusive(start_date, end_date) - totalExtendedPauseDays)`.
- **If `today < start_date` (Edge Case #2):**
  - `activeElapsedDays = 0`, `timeProgressPercent = 0.0`, `daysUntilDeadline = daysBetweenInclusive(start_date, end_date)` (UI shows `"Starts in X days"`).
- **If `today >= start_date`:**
  - `upperBound = min(today, end_date)`
  - `activeElapsedDays` = count of calendar days `d` in `[start_date, upperBound]` **not** inside any pause interval with `pause_policy == 'extend_deadline'`.
  - `timeProgressPercent = clamp((activeElapsedDays / effectivePlannedDays) * 100.0, 0.0, 100.0)`.
  - `daysUntilDeadline = differenceInDays(end_date, today)` (`> 0` = `"N days left"`, `0` = `"Due today"`, `< 0` = `"|N| days overdue"`). When `status == 'paused'` and `pause_policy == 'extend_deadline'`, UI notes `"Paused (deadline freezes while paused)"`.
- **If `end_date == null` (Ongoing):**
  - Return `TimeProgress.ongoing(activeDaysElapsed)` where `activeDaysElapsed` counts non-paused active days since `start_date` (or `0` if `today < start_date`), displayed as `"Day N"` with no percentage bar.

### 2.3 Activity Consistency
- **Eligible anchor start:** `eligibleStart = max(start_date, first_activated_local_date ?? today)`.
- **If `status == 'draft'` or `today < eligibleStart`:** return `ConsistencyResult.empty()` (`"No scheduled sessions yet"`).
- Walk local calendar dates `d` in `[eligibleStart, min(today, end_date ?? today)]`:
  1. Skip `d` if `d` falls inside **any** pause interval (both `extend_deadline` and `keep_deadline`, per `BR-09`).
  2. Find the schedule version `s` active on `d` (`s.effective_from <= d && (s.effective_to == null || d <= s.effective_to)`). If none exists, skip `d`.
  3. **Scheduled-day evaluation by `s.recurrence_type`:**
     - `daily`: scheduled on all days.
     - `selected_weekdays`: scheduled if weekday bit `(1 << (d.weekday - 1)) & s.selected_days_mask != 0`.
     - `weekly` (fixed weekday): scheduled if weekday matches `s.selected_days_mask`; OR if `s.weekly_target_count != null` (flexible $N$-times/week), evaluate per ISO week bucket `[weekStart, weekEnd]` capped at `min(completedInWeek, targetForActiveDaysInWeek)`.
     - `custom_interval`: scheduled if `differenceInDays(d, s.interval_anchor_date ?? s.effective_from) % s.interval_days == 0`.
  4. **Today guard (`BR-08`):** If `d == today` and today's task status is still `not_started` or `in_progress`, exclude `today` from `eligibleCount` so users do not see an artificial drop before the day ends. Include `today` once resolved (`completed`, `partially_completed`, or `intentionally_skipped`).
  5. Count `completedCount` where `ActivityLog.status == completed` (strict rule: `partially_completed` is tracked separately in `partialCount`, `intentionally_skipped` in `skippedCount`, `missed` in `missedCount`).
  6. `consistencyPercent = eligibleCount == 0 ? null : (completedCount / eligibleCount) * 100.0`.

### 2.4 Target Progress
- If `target_value == null || target_value <= 0`: `TargetProgress.none()`.
- `rawPercent = (achieved_value / target_value) * 100.0`.
- `barFraction = clamp(achieved_value / target_value, 0.0, 1.0)`.
- `isOvershot = achieved_value > target_value`.

### 2.5 Milestone Progress
- If `milestones.isEmpty`: `MilestoneProgress.none()`.
- `completed = milestones.where((m) => m.isCompleted).length`.
- `percent = (completed / milestones.length) * 100.0`.

---

## 3. Priority Ranking Comparator (Home Dashboard)

For `activeResolutions` (`status == active` and `deleted_at == null`), sort using:
1. `priorityRank(a.priority).compareTo(priorityRank(b.priority))` where `high=0, medium=1, low=2`.
2. Dated vs. Ongoing: `hasDeadline(a)` (`0`) before `!hasDeadline(b)` (`1`).
3. If both have `end_date`: compare `differenceInDays(a.end_date, today).compareTo(differenceInDays(b.end_date, today))` ascending (overdue negative values and soonest deadlines sort first).
4. `a.created_at.compareTo(b.created_at)` ascending.
5. `a.id.compareTo(b.id)` ascending.

---

## 4. Cross-Module Integration Ports (Clean Architecture Interfaces)

Resolution Management defines abstract interfaces in `features/resolutions/domain/ports/`:

1. **`DailyScheduleSyncPort`** (implemented by Daily Accountability)
   - `Future<void> syncTasksForResolution(Resolution resolution, ScheduleVersion schedule, DateRange window)` — idempotent upsert keyed by `(resolutionId, localDate, slotIndex)`.
   - `Future<void> cancelFutureTasks(String resolutionId, LocalDate fromDate)` — removes uncompleted tasks (`>= fromDate`) on Pause, Complete, Not Achieved, or Archive.
   - `Future<List<ActivityLogSummary>> getActivityHistory(String resolutionId)` — read-only stream/query for Detail Screen and Consistency calculator.

2. **`ResolutionReminderPort`** (implemented by Notification Engine)
   - `Future<void> rescheduleRemindersForResolution(Resolution resolution, ScheduleVersion? schedule)` — schedules rolling 7–14 day window respecting quiet hours, `status == active`, `deadline_reminder_days_before`, and local timezone.
   - `Future<void> scheduleResumeNudge(String resolutionId, DateTime triggerAtUtc)` — scheduled only when user explicitly opts in during Pause.
   - `Future<void> cancelAllReminders(String resolutionId)` — called on Pause (except optional resume nudge), Complete, Not Achieved, and Archive.

3. **`ResolutionSignalsProvider`** (consumed by Adaptive Assistant / Progress Intelligence)
   - Exposes read-only `ResolutionTelemetrySnapshot` (`status`, `priority`, `timeProgress`, `consistency`, `targetProgress`, `milestoneProgress`, `pauseCount`, `daysUntilDeadline`) without exposing raw `motivation` text to external network services.
