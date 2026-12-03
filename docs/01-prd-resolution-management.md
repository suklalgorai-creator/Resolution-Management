# Resolution Assistant — Product Requirements Document (PRD)
## Module: Resolution Management

**Document Version:** 1.1 (Refined & Implementation-Ready from v1.0)  
**Status:** Proposed Final Specification for MVP Review  
**Platform:** Android first (Flutter)  
**Product:** Resolution Assistant  
**Module:** Resolution Management  
**Architecture:** Offline-first, modular, cloud-ready

---

## 1. Executive Summary

Resolution Management is one of the core modules of **Resolution Assistant**. Its purpose is to help users create, organize, track, manage, and eventually complete long-term personal resolutions.

Unlike conventional habit or goal trackers, this module strictly distinguishes between:

1. **The passage of time** (Time Progress)
2. **The user's actual scheduled execution** (Activity Consistency)
3. **Measurable outcome progress** (Target Progress)
4. **Sequential completion steps** (Milestone Progress)
5. **Final intentional closure** (Completed vs. Not Achieved)

A resolution **must never** automatically become completed simply because its deadline has passed. The system preserves historical progress, supports temporary pauses, allows deadline extensions, and provides dignified closure options.

The module integrates cleanly via domain interfaces with the **Daily Accountability System**, **Progress Intelligence Engine**, **Adaptive Assistant**, and **Notification Engine**.

> **Core Philosophy:** Help users keep their promises to themselves without making them feel guilty when progress is imperfect. The resolution belongs to the user; the application exists to support it, not control it.

---

## 2. Problem Statement

People frequently create long-term resolutions such as:

- Get fit in 90 days.
- Learn programming in 6 months.
- Prepare for a competitive examination.
- Read 20 books in a year.
- Improve financial discipline.
- Develop a consistent exercise routine.

Conventional tracking apps fail these users because they:

1. Focus on ticking daily checkboxes rather than tracking meaningful outcomes.
2. Conflate elapsed time with actual achievement.
3. Mishandle pauses, missed days, or changing life circumstances.
4. Punish users by resetting progress when a streak breaks.
5. Offer little recovery support after periods of inactivity.
6. Blur the boundary between a goal, its schedule, and the daily tasks derived from it.

---

## 3. Product Goals & Scope Boundaries

### 3.1 Primary Goals (MVP)
- Allow users to create personalized resolutions with clear motivation ("Why it matters").
- Support measurable (numeric), milestone-based, hybrid, and qualitative (confirmation-based) resolutions.
- Track duration, consistency, targets, and milestones independently.
- Support daily, selected-weekday, weekly, and custom schedules.
- Allow users to pause, resume, extend, complete, close as not achieved, and archive resolutions.
- Preserve all historical activity and status transitions across edits and closures.
- Integrate with Daily Accountability without duplicating task/activity ownership.
- Supply structured, non-judgmental progress signals to the Adaptive Assistant.

### 3.2 Secondary Goals
- Help users identify their highest-priority active resolutions.
- Provide clear milestone feedback and non-punitive completion/closure flows.
- Support smooth recovery after inactivity.
- Surface upcoming deadlines clearly.
- Allow safe mid-flight revisions when life circumstances change.

### 3.3 Explicit Non-Goals for MVP
- AI-generated resolutions or natural-language editing.
- Automatic silent modification of goals, priorities, or schedules.
- Social goal sharing, public leaderboards, or collaborative resolutions.
- Advanced AI coaching or personalized recovery plans.
- Paid goal templates or marketplace templates.

---

## 4. Core Product Concepts

The system enforces strict separation between four domain concepts:

| Concept | Definition | Owner Module | Example |
|---|---|---|---|
| **Resolution** | Long-term personal commitment with an intended outcome and timeframe/criteria | Resolution Management | "Learn Flutter development in 90 days" |
| **Schedule** | Recurring plan defining when the user intends to work toward the resolution | Resolution Management | Mon–Fri, 60 min/day; Sat project; Sun rest |
| **Daily Activity** | Concrete task instance generated for a specific date from an active schedule | Daily Accountability | "Study Flutter for 60 minutes (Today)" |
| **Progress** | Multi-dimensional state across Time, Consistency, Target, and Milestones | Resolution Management / Progress Intelligence | 33% time, 80% consistency, 2/6 milestones |

---

## 5. Resolution Lifecycle & State Machine

### 5.1 Lifecycle States

1. **Draft:** Created or partially configured; has not started. Does not generate daily activities or routine reminders.
2. **Active:** Currently in progress. Appears in primary lists, participates in daily task generation, contributes to progress/priority calculations, and triggers configured reminders.
3. **Paused:** Intentionally suspended by the user. Stops future activity generation and routine reminders; preserves all past records; records pause period and selected deadline policy.
4. **Completed:** Intentionally marked achieved by the user (supported by target/milestone/criteria state). Stops future scheduling and cancels pending reminders. Preserved in history.
5. **Not Achieved (Unsuccessful):** Intentionally closed without reaching the outcome. Non-punitive closure with optional reflection. Preserves full history and supports restarting/cloning into a new resolution.
6. **Archived:** Removed from the primary active workspace while preserving full historical records and remaining recoverable/viewable in Archive.

### 5.2 Allowed State Transitions

| From State | Allowed To States | Required Action / Side Effects |
|---|---|---|
| **Draft** | `Active`, `Archived`, `Deleted (Hard)` | Activating validates required fields (`BR-01`) and triggers schedule generation from `max(today, start_date)` onward (see Edge Cases #1–#2). Drafts may be hard-deleted. |
| **Active** | `Paused`, `Completed`, `Not Achieved`, `Archived` | Transitioning out of `Active` cancels future uncompleted scheduled tasks/reminders and records timestamped history. Archiving an `Active` resolution prompts confirmation and suspends scheduling. |
| **Paused** | `Active`, `Completed`, `Not Achieved`, `Archived` | Resuming applies the selected pause policy, updates deadline if chosen, and resumes scheduling from resume date forward (`BR-04`). Closing or archiving directly from `Paused` closes the open pause interval at the closure timestamp. |
| **Completed** | `Archived` | Historical record stays immutable (`BR-10`). Users may clone into a new resolution. |
| **Not Achieved** | `Archived` | Optional reflection recorded. Users may clone/restart with a revised plan. |
| **Archived** | `Paused` (if previously `Active`/`Paused`), `Completed` / `Not Achieved` (if previously terminal), `Draft` (clone), `Deleted (Hard, double-confirmed)` | Unarchiving a previously active resolution restores it into `Paused` so the user reviews schedule and deadline before reactivating. Terminal resolutions unarchive back to their prior terminal status. |

> **v1.1 Clarification:** Archiving an `Active` resolution transitions it into `Archived` while automatically suspending future scheduling/reminders (identical to pausing/stopping generation). Restoring a previously active resolution from `Archived` places it in `Paused` so the user reviews their schedule and deadline before reactivating.

---

## 6. Resolution Creation & Editing

### 6.1 Creation Entry Points
- Home Dashboard
- Goals / Resolutions section
- Empty-state Call to Action (CTA)
- (Phase 2) Resolution templates

### 6.2 Creation Fields

#### A. Basic Information
| Field | Description | Requirement | Notes |
|---|---|---|---|
| Title | Name of the resolution | **Required** | Non-empty trimmed string (recommended max 120 chars) |
| Description | Additional context | Optional | Plain text |
| Why it matters (`motivation`) | Personal reason / anchor | Recommended | Never sent to external AI in MVP |
| Category | Classification | **Required to Activate** | Health & Fitness, Education, Career, Personal Development, Finance, Relationships, Lifestyle, Other (nullable in `Draft`) |
| Priority | Importance level | **Required to Activate** | `High`, `Medium` (default), `Low`; strictly user-controlled (`BR-12`) |
| Cover / Icon | Visual token | Optional | Icon/color accent (`blue`, `pink`, `orange`) from theme palette |

#### B. Duration & Timeframe
| Field | Description | Rules |
|---|---|---|
| Duration Mode | `Dated` (Preset or Custom end date) or `Ongoing` | MVP default: Presets (`7, 21, 30, 60, 90, 180, 365 days`) + `Custom Date` + `Ongoing (No End Date)`. A preset of $N$ days sets `end_date = start_date + (N - 1) days` so inclusive planned duration equals $N$ days. |
| Start Date | Intended start date | Defaults to today on activation (nullable in `Draft`); past/future dates allowed (see Edge Cases #1–#2) |
| End Date | Planned deadline | Nullable if Ongoing; if set, must satisfy `end_date >= start_date` (`BR-02`) |
| Timezone | User's IANA local scheduling timezone | Captured from device on creation/activation (e.g., `Asia/Kolkata`) |

#### C. Target & Completion Criteria
To avoid limiting users to either numeric targets OR milestones, targets and milestones are modeled orthogonally:

- **Measurable Target (Optional):**
  - `target_value` (> 0), `target_unit` (`Pages`, `Books`, `km`, `Sessions`, `Hours`, `Currency`, or `Custom`), and `achieved_value` (default `0`).
  - **Progress Attribution:** `achieved_value` updates either automatically when linked Daily Activities with a `daily_quantity` are logged as completed/partially completed, or via explicit manual target log entries (e.g., logging 1 finished book or ₹5,000 saved).
- **Milestones (Optional checklist):**
  - Ordered list (`title`, optional `description`, `sequence`, `status`, `completed_at`).
  - **MVP Scope Note:** MVP supports simple sequential/checklist milestones; Phase 2 adds weighted milestones and milestone dependencies.
- **Completion Criteria:**
  - Explicit user confirmation (always required for final `Completed` transition), optionally guided by target reached and/or all milestones checked.

#### D. Schedule Configuration
- **Recurrence Types:** `Daily`, `Selected Weekdays`, `Weekly` (fixed day or `N` times/week), `Custom` (interval-based every `N` days from an anchor date).
- **Fields:** `selected_days`, `interval_days` + `interval_anchor_date`, `weekly_target_count`, `preferred_time` (optional), `expected_duration_minutes` (optional), `daily_quantity` (optional), derived rest days, `effective_from` / `effective_to`.
- **Schedule Versioning:** Modifications create a new effective-dated schedule version (`effective_from = today` or chosen future date) so historical `Consistency` calculations remain accurate (`BR-05`, `BR-18`).

#### E. Reminder Configuration
- Enable/disable reminders per resolution
- Reminder time, lead offset, and active reminder days (aligned with schedule by default, or custom day mask)
- Deadline-approaching reminder lead days (optional, e.g., 3 days & 1 day before `end_date`)
- Quiet hours compliance (global user preference)
- Optional resume nudge date/time (only if explicitly enabled by user during Pause)

### 6.3 Guided Creation Flow
1. Basic Information
2. Why It Matters (optional, skippable)
3. Duration & Timeframe
4. Target & Milestones (optional, skippable)
5. Schedule
6. Reminders
7. Review & Activate (or **Save as Draft** at any step once Title is entered)

---

## 7. Resolution Progress System

All four progress dimensions are computed and displayed **independently** (`BR-07`). Never collapse them into a single composite percentage.

### 7.1 Time Progress
Measures elapsed planned duration (applicable when `end_date != null`):
- **Total Planned Days** = inclusive days from `start_date` to `end_date` (adjusted by freeze-policy paused days if applicable).
- **Elapsed Days** = elapsed active days up to `min(current_date, end_date)` excluding frozen pause days.
- **Time Progress (%)** = `clamp((Elapsed Days / Total Planned Days) * 100, 0, 100)`.
- **Ongoing Resolutions (`end_date == null`):** Display `"Day N"` / active duration elapsed instead of a percentage bar.
- **Pause Policy Impact:**
  - `keep_deadline`: Clock continues; `end_date` does not move; elapsed days include pause period while Consistency still excludes paused days.
  - `extend_deadline`: Pause days freeze the time clock (`end_date` shifts forward by paused duration upon resume); Time Progress stays frozen during the pause.

### 7.2 Activity Consistency
Measures execution consistency on eligible scheduled days:
- **Formula:** `Consistency (%) = (Completed Eligible Scheduled Units / Total Eligible Scheduled Units) * 100`
- **Rules:**
  - Only dates from `max(start_date, first_activated_local_date)` onward (where the resolution was `Active` and tasks were eligible to generate) are included.
  - Exclude unscheduled/rest days.
  - Exclude future dates (`> today`, `BR-08`), and exclude `today` until today's task is resolved (`Completed`, `Partially completed`, or `Intentionally skipped`) or the day ends.
  - Exclude days covered by `Paused` intervals (`[paused_local_date, resumed_local_date)` when resumed; `[paused_local_date, today]` while paused, `BR-09`).
  - Partial completions are **not** counted in the strict `Completed` numerator; they are surfaced explicitly alongside Consistency (`Completed`, `Partially completed`, `Intentionally skipped`, `Missed`).
  - Intentionally skipped tasks are **never** counted as completed; they are tracked separately so users aren't penalized without context.
  - If `Eligible Scheduled Units == 0` (e.g., newly started or future start date), display `"No scheduled sessions yet"` instead of `0%` or `100%`.

### 7.3 Target Progress
Applicable when `target_value > 0`:
- **Formula:** `Target Progress (%) = (achieved_value / target_value) * 100`
- **Display:** Progress bar visually caps at `100%`, while numeric readout shows exact achievement (e.g., `24 / 20 books (120%)` when exceeded).
- **Validation:** `target_value > 0`; `achieved_value >= 0`. Target edits apply going forward and never erase logged achievement (`BR-11`).

### 7.4 Milestone Progress
Applicable when at least one milestone exists:
- **Formula:** `Milestone Progress (%) = (Completed Milestones / Total Milestones) * 100`
- Displayed as both count (`3 of 6 milestones`) and percentage.

### 7.5 Completion Status vs. Progress
- `Time Progress == 100%` **never** auto-completes a resolution (`BR-06`).
- `Target Progress >= 100%` or `Milestone Progress == 100%` prompts a celebratory **"Ready to complete?"** CTA, while leaving final closure strictly in the user's hands.

---

## 8. Resolution Management Actions

| Action | Behavior & Guarantees |
|---|---|
| **Edit** | Updates metadata, target, schedule (new effective version), reminders, or deadline. Past `ActivityLog` entries remain untouched (`BR-05`, `BR-18`). |
| **Pause** | Prompts for optional reason and pause policy (`Extend deadline on resume` vs. `Keep original deadline`). Sets status to `Paused`, logs `ResolutionPauseHistory`, stops future task generation (`BR-04`), suspends routine reminders. |
| **Resume** | Displays current schedule and deadline (showing adjusted deadline if `extend_deadline` was chosen). Allows user to keep or edit schedule/deadline before switching to `Active`. Never backfills missed tasks for the paused window. |
| **Extend Deadline** | Shows current `end_date`, accepts new `end_date >= max(start_date, today)` (or allows extending past-due deadlines), records extension reason/event, preserves `start_date` and all progress, and updates future scheduling. |
| **Complete** | Requires explicit confirmation. Records `completed_at`, cancels future tasks/reminders (`BR-03`), preserves all history, emits completion event for Notification/Achievement engines. |
| **Close as Not Achieved** | Non-punitive closure. Offers optional reflection tags (*Target too ambitious*, *Circumstances changed*, *Priorities changed*, *Schedule unsuitable*, *Other*). Preserves all history (`BR-13`) and offers "Create revised resolution" CTA. |
| **Archive** | Moves resolution out of primary list (`BR-14`). If currently `Active`, prompts confirmation and stops future tasks/reminders. Fully readable in Archive. |

---

## 9. Daily Activity Integration & Prioritization

### 9.1 Daily Activity Contract
`Resolution → Active Schedule Version → Daily Task → Activity Log`

Daily Accountability owns task instances and statuses (`Not started`, `In progress`, `Completed`, `Partially completed`, `Missed`, `Intentionally skipped`).

Integration guarantees:
1. Future tasks are never marked `Missed` (`BR-08`).
2. Pausing, completing, closing, or archiving stops future task generation (`BR-03`, `BR-04`).
3. Idempotent generation keyed by `(resolution_id, local_date, slot_index)` (with `slot_index = 0` for MVP single-task-per-day) prevents duplicate daily tasks even across mid-day schedule edits (`BR-17`).
4. Schedule edits only apply from their effective date forward (`BR-18`).

### 9.2 Home Dashboard Prioritization
The Home Dashboard highlights the top priority **Active** resolution using a deterministic ranking rule:
1. **Filter:** `status == Active` only.
2. **Primary sort:** User priority (`High` > `Medium` > `Low`).
3. **Secondary sort:** Deadline proximity — resolutions with an `end_date` sort before ongoing (`end_date == null`) resolutions, ordered by smallest `(end_date - today)` ascending (overdue active resolutions surface first for review/extension).
4. **Tie-breaker:** Earliest `created_at` (stable creation order), then `id` ascending.

The system may *suggest* priority changes in Adaptive Assistant (Phase 2+), but must **never** mutate `priority` silently (`BR-12`).

---

## 10. Resolution Detail Screen & UX Requirements

### 10.1 Detail Screen Sections
1. **Header:** Title, Category badge, Status pill (with icon + text, never color alone), Priority badge, Overflow/Edit menu.
2. **Overview:** Description, "Why it matters" card, Start Date, End Date (or Ongoing), Total Duration, Remaining/Overdue days.
3. **Progress Section:** Separate cards/bars for Time, Consistency, Target (if set), and Milestones (if set).
4. **Schedule Section:** Weekly cadence summary, daily duration/quantity, reminder summary, next upcoming activities.
5. **Activity History:** Chronological breakdown of Completed, Partially Completed, Missed, and Intentionally Skipped logs.
6. **Milestones:** Interactive checklist with completion timestamps.
7. **Actions:** Contextual primary/secondary actions (Edit, Pause/Resume, Extend, Complete, Close as Not Achieved, Archive) with confirmation dialogs for state-ending actions.

### 10.2 Visual Design & Accessibility
- **Theme:** Apple-inspired Liquid Glass adapted cleanly for Android — Deep Black Dark theme and Frosted White Light theme, using Blue, Pink, and Orange accent palette, gradient borders, rounded cards, and editorial typography.
- **Performance & Readability Guardrail:** Apply subtle blur selectively on top-level surfaces/headers rather than heavy per-card `BackdropFilter` inside scrolling lists; back frosted surfaces with high-contrast scrims so text always meets WCAG AA contrast (`>= 4.5:1` body, `>= 3:1` large text/UI).
- **Accessibility:**
  - Dynamic text scaling (tested up to 200% font scale without overflow).
  - Semantic screen-reader labels (`Semantics`) on all controls and progress bars.
  - Status communicated via **icon + text label**, never color alone.
  - Respect OS `disableAnimations` / Reduced Motion (also disables/reduces glass shimmer/transitions).
  - Minimum `48×48 dp` touch targets on Android.

---

## 11. Mandatory Business Rules

- **BR-01:** A resolution cannot be active without valid required information (Title, Category, Priority, Start Date, valid Timezone).
- **BR-02:** End date cannot be earlier than start date.
- **BR-03:** Completed resolutions cannot generate new daily activities.
- **BR-04:** Paused resolutions cannot generate ordinary future activities.
- **BR-05:** Previous activity records must remain preserved after edits.
- **BR-06:** Passing the deadline does not automatically mean achievement.
- **BR-07:** Time progress and target progress must be separate.
- **BR-08:** Future activities cannot count as missed.
- **BR-09:** Paused periods must be excluded from relevant consistency calculations.
- **BR-10:** The system must preserve historical status transitions.
- **BR-11:** A target change must not silently rewrite historical achievements.
- **BR-12:** Priority changes must be user-controlled.
- **BR-13:** Closing a resolution as not achieved must not delete its history.
- **BR-14:** Archived resolutions must remain recoverable through history.
- **BR-15:** Every resolution must have a stable unique identifier (UUID v4/v7).
- **BR-16:** Date-based calculations must respect the user's timezone.
- **BR-17:** Duplicate schedule generation must be prevented.
- **BR-18:** Schedule modifications must affect future tasks without corrupting past tasks.
- **BR-19 `[Added in v1.1]`:** Final completion (`Completed`) always requires intentional user confirmation, even when Target or Milestone progress reaches 100%.
- **BR-20 `[Added in v1.1]`:** Hard deletion is restricted to `Draft` resolutions or explicitly double-confirmed permanent deletion from `Archived`.

---

## 12. Resolved Edge Cases Matrix (Section 19 Resolution)

| # | Edge Case | Expected System Behavior |
|---|---|---|
| **1** | Past `start_date` on creation | Allowed. Time Progress reflects elapsed days from `start_date`. Daily task generation begins from `today` forward (no automatic retroactive `Missed` tasks created for past days). Users may optionally log prior `achieved_value`. |
| **2** | Future `start_date` on creation | Allowed. Resolution may be `Active` (scheduled) in "Upcoming" state. Daily tasks and reminders begin on `start_date`. Time Progress = `0%`; Consistency = `"Starts on <date>"`. |
| **3** | `end_date` changed after tasks exist | New `end_date` must satisfy `>= start_date`. Time Progress recalculates against new duration. Past `ActivityLog` entries remain untouched; future tasks beyond old `end_date` generate up to new `end_date` (or tasks beyond a shortened `end_date` are cancelled). |
| **4** | Paused for several weeks | Pause interval stored in `ResolutionPauseHistory`. Zero tasks generated during pause. Consistency excludes entire paused span (`BR-09`). |
| **5** | Resumed after original `end_date` | On Resume, if `now > end_date` (and policy wasn't auto-extended past `now`), app prompts user to either **Extend deadline** to a new future date or **Convert to Ongoing** before generating new tasks. |
| **6** | Target changed mid-resolution | `target_value` updates going forward; `achieved_value` is preserved (`BR-11`), and `Target Progress` recalculates immediately as `achieved_value / new_target_value`. Target revision history entry recorded. |
| **7** | User exceeds intended target | `achieved_value` stores full actual value (e.g., `25` of `20`). Visual progress bar caps at `100%`; label displays `25 / 20 (+25% over target)`. Prompts optional `"Complete resolution?"` without forcing closure. |
| **8** | Target completed before deadline | App celebrates milestone/target reached and offers `"Mark Resolution Complete"` CTA, or user can keep it active to continue practicing/exceeding until `end_date`. |
| **9** | Closed as Not Achieved | Status -> `Not Achieved`, `closed_at` + optional reflection saved, future tasks/reminders cancelled, all history preserved (`BR-13`). |
| **10** | Archiving an Active resolution | Confirmation modal warns that daily tasks and reminders will stop. On confirm, records status transition, cancels future tasks/reminders, moves to Archive (`BR-14`). |
| **11** | User changes device timezone | App detects timezone change on foreground/background sync, updates schedule anchor per policy (local wall-clock time preserved, e.g., 7:00 AM local), and reschedules pending local notifications without duplicating today's task (`BR-16`, `BR-17`). |
| **12** | User travels across timezones | Same-day calendar date transitions use current local timezone safely; already-completed tasks for a calendar date are never re-generated for the same logical day. |
| **13** | Device restarts while paused | All state is persisted in Drift/SQLite. On `BOOT_COMPLETED`, notification/scheduler worker verifies `status == Paused` and schedules **zero** routine reminders/tasks. |
| **14** | Two schedules overlap (e.g., edit or multiple rules) | Each resolution has at most one active schedule version at any instant (`effective_from <= date <= effective_to` or `effective_to IS NULL`). Unique constraint on `(resolution_id, local_date, slot_index)` prevents duplicate tasks (`BR-17`). |
| **15** | Same activity generated twice | Idempotent upsert/unique key `(resolution_id, local_date, slot_index)` rejects duplicates at the repository/DB layer (`BR-17`). |
| **16** | User deletes/modifies resolution with history | Active/Paused/Completed/Not Achieved resolutions offer **Edit** or **Archive**, not accidental Delete (`BR-20`). Permanent delete is only accessible from Archive with explicit warning that all linked history will be removed. |

---

## 13. Acceptance Criteria & Definition of Done (MVP)

The MVP is complete when:
1. **Creation & Editing:** Valid resolutions (Dated & Ongoing, Numeric, Milestone, or Qualitative) can be saved as Draft or Activated; invalid dates (`BR-02`) and missing required fields (`BR-01`) are rejected; edits preserve history (`BR-05`, `BR-18`).
2. **Progress Accuracy:** Automated unit tests verify Time, Consistency, Target, and Milestone formulas across pauses, extensions, overshoots, future starts, past starts, and timezone boundaries.
3. **Lifecycle & Safety:** All transitions in Section 5.2 enforce business rules; passing `end_date` never auto-completes (`BR-06`).
4. **Offline Reliability:** All operations succeed offline via Drift + SQLite; app restart, device reboot, and DB migrations preserve 100% of user data.
5. **Scheduling & Notifications:** Zero duplicate daily tasks (`BR-17`); zero notifications/tasks emitted while `Paused`, `Completed`, `Not Achieved`, or `Archived`; quiet hours respected.
6. **UI & Accessibility:** Light and Dark Liquid Glass themes render smoothly on Android without jank; contrast, dynamic font scaling, reduced motion, and `48dp` touch targets pass audit.
