# PRD Analysis & Product / Engineering Opinion

**Subject:** Review of *Resolution Assistant — Module: Resolution Management (PRD v1.0)*  
**Target Platform:** Android-first (Flutter + Riverpod + Drift + GoRouter)

---

## 1. Executive Assessment

**Overall Verdict: Strong, unusually thoughtful product foundation (8.5 / 10 for product clarity; 6.5 / 10 for engineering readiness prior to v1.1 refinements).**

Most habit/goal-tracker PRDs are shallow CRUD checklists disguised with "streaks" and AI buzzwords. This PRD does the opposite: it identifies the *actual psychological and structural failure modes* of personal goal apps and designs around them with discipline.

Its strongest asset is **intellectual honesty about progress**: refusing to pretend that "30 days passed out of 90" equals "33% achieved", refusing to reset a user's progress on a missed day, and refusing to auto-complete a resolution just because a calendar date arrived.

Where the v1.0 PRD needs tightening before engineers write Drift tables or UI flows is **data ownership boundaries, edge-case determinism, Android platform realities (notifications + blur performance), and MVP scope discipline**.

---

## 2. What the PRD Gets Exceptionally Right

1. **The Four-Concept Domain Split (Section 4):** Separating *Resolution*, *Schedule*, *Daily Activity*, and *Progress* prevents the classic monolith mistake where editing a schedule or skipping a day corrupts goal history.
2. **Non-Punitive Closure & Pause Semantics (Sections 5, 8, 27):** Treating *Paused* and *Not Achieved* as first-class, guilt-free states with preserved history directly addresses user churn after life interruptions.
3. **Strict Anti-Streak Philosophy (Sections 1, 2, 27):** Excluding future days, rest days, and paused days from consistency math makes metrics trustworthy.
4. **Module Boundaries & AI Restraint (Sections 3.3, 14, 20, 22):** Keeping AI out of MVP and forbidding personal motivation text from leaving the device in MVP is both privacy-responsible and execution-smart.
5. **Explicit Edge-Case Awareness (Section 19):** Listing timezone travel, device restarts while paused, mid-flight target edits, and duplicate task generation upfront prevents nasty late-stage bugs.

---

## 3. Critical Gaps, Contradictions & Hidden Risks in v1.0

### 3.1 `achieved_value` Ownership Gap (Sections 9, 12.1, 12.2, 12.5)
- **The Problem:** `Resolution` stores `achieved_value`, `ResolutionSchedule` stores `daily_quantity`, and `Daily Accountability` owns `ActivityLog`. Yet v1.0 never defines *how* `achieved_value` gets updated.
- **Why it breaks:** Suppose a user's resolution is "Read 12 books" or "Save ₹50,000", and their schedule says "Read 30 minutes daily". Minutes read (consistency) is not books finished (target). Conversely, for "Run 100 km" with `daily_quantity = 5 km`, completing a daily task *should* contribute `+5 km` (or partial `3 km`).
- **Recommendation:** Introduce a lightweight **`TargetProgressLog`** (or `ProgressEntry`) owned by Resolution Management, recording `(id, resolution_id, delta_value, source_type: daily_task | manual, source_activity_log_id?, logged_at, note)`. Compute `achieved_value` as the sum of entries (or cached transactionally), so users can log progress **both** from daily tasks and manually—and undoing a daily task cleanly reverses its linked delta.

### 3.2 `target_type` Mutually Exclusive Enum Trap (Section 12.1 vs. 7.3–7.4)
- **The Problem:** v1.0 models `target_type` as `Enum? { Numeric, Milestone, None }`. This forces a resolution to choose *either* a numeric target *or* milestones.
- **Opinion:** Real long-term goals frequently combine both (e.g., *"Learn Flutter: 60 hours AND 6 milestones"*). Decoupling `has_numeric_target` (`target_value`/`target_unit`) from the `ResolutionMilestone` table removes this artificial limitation with near-zero schema cost.

### 3.3 Missing Schedule Versioning Semantics (Section 12.2, BR-05, BR-18)
- **The Problem:** BR-18 states *"Schedule modifications must affect future tasks without corrupting past tasks"*, and Section 12.2 mentions *"Schedule history or effective-date records may be needed"*, leaving it optional.
- **Opinion:** It is **not optional**. If a user switches from 6 days/week to 3 days/week at Day 45, calculating overall `Consistency` without effective-dated schedule versions will retroactively apply 3 days/week to Days 1–44 and produce a completely wrong percentage. Use append-only `ScheduleVersion` rows with `effective_from` and `effective_to`.

### 3.4 Ongoing Resolutions (`end_date == null`) Break Time Progress & Priority Tie-Breaking
- **The Problem:** Section 6.2B allows ongoing resolutions and Section 12.1 makes `end_date` nullable, but Section 7.1 (`Time Progress = Elapsed / Planned`) and Section 10 (tie-breaker: deadline proximity) assume `end_date` exists.
- **Fix (applied in v1.1):** For `end_date == null`, Time Progress renders `"Day N"` (active days elapsed) without a percentage bar, and Priority Tie-Breaking sorts dated resolutions by deadline proximity ahead of ongoing resolutions (or treats ongoing as `infinity` remaining days).

### 3.5 Pause Policy Math Ambiguity (Sections 5.3, 7.1, 8.3)
- **The Problem:** Section 5.3 leaves pause deadline adjustment user-controlled, and Section 12.4 includes `pause_policy`, but v1.0 doesn't specify *when* `end_date` changes or how `Time Progress` behaves while paused.
- **Opinion:** Keep two clear policies:
  1. **Extend Deadline (`extend_on_resume`):** Freeze the time clock during pause; upon resume, shift `end_date` forward by `ceil(paused_days)` (or exact local calendar days paused). Show the projected new end date clearly before confirming Pause and again on Resume.
  2. **Keep Original Deadline (`keep_deadline`):** Clock keeps ticking toward the fixed exam/event date (e.g., JEE/UPSC exam doesn't move because you paused for a week), while Consistency still excludes the paused days so you aren't unfairly penalized.

### 3.6 Lifecycle Transitions & Archive Safety (Section 5 vs. Edge Case #10 & #16)
- **The Problem:** v1.0 only sketches `Draft → Active → Paused → Active → Completed / Unsuccessful / Archived`. It doesn't specify:
  - What happens if a user **archives an Active resolution** (Edge Case #10)? Does scheduling stop? (Yes, it must!)
  - Can a **Paused** resolution be **Completed** or closed **Not Achieved** directly without forcing a Resume step first? (Yes, it should!)
  - Can an **Active/Completed** resolution be **hard-deleted** (Edge Case #16)? (No—require Archive first, and allow hard-delete only for Drafts or via double-confirmed "Permanently Delete" inside Archive.)

### 3.7 Minor Scope Contradiction Inside v1.0 (Milestones in MVP vs. Phase 2)
- **The Problem:** Sections 7.4, 11.6, and 12.3 treat Milestones as core functionality, while Section 21 puts *"Advanced milestones"* in Phase 2 without defining *"basic"* vs. *"advanced"* milestones.
- **Opinion:** Define **MVP Milestones** strictly as a flat ordered checklist (`title`, `sequence`, `is_completed`, `completed_at`). Defer sub-milestones, milestone weights, milestone-specific deadlines, and dependencies to Phase 2.

---

## 4. Recommendations for Section 24 Pending Product Decisions

| # | Pending Decision | Recommended Choice | Rationale |
|---|---|---|---|
| 1 | **Duration options** | **Presets (7, 21, 30, 60, 90, 180, 365 days) + Custom End Date + Ongoing** | Presets eliminate friction during onboarding while Custom and Ongoing cover real-world exams and lifelong habits. |
| 2 | **Pause & deadline behavior** | **User chooses at Pause time: `Extend deadline` (default) vs. `Keep original deadline`** | Matches life reality: fitness goals shift when you're sick; fixed exam dates don't. Defaulting to `Extend` feels supportive. |
| 3 | **Numeric targets** | **Flexible units + curated presets** (`Pages, Books, km, Sessions, Hours, ₹/Currency, Custom`) | Presets prevent messy typos (`hr` vs `hours`); `Custom` handles everything else. |
| 4 | **Non-numeric resolutions** | **Qualitative confirmation + optional Milestones** | Don't force fake numbers onto "Improve relationship with parents". Milestones give structure without arbitrary math. |
| 5 | **Schedule changes** | **Effective from today (or chosen future date) via `ScheduleVersion`** | Preserves past Consistency integrity (`BR-05`, `BR-18`) without complex UI. |
| 6 | **Priority tie-breaking** | **`Priority` (High>Med>Low) → `Dated before Ongoing` → `Soonest/Overdue end_date` → `Oldest created_at` → `id`** | Deterministic, transparent, and highlights urgent deadlines naturally. |
| 7 | **Cloud sync** | **Offline-first Drift DB now; design UUIDv7 + `updated_at` + soft-delete tombstones for future sync** | Don't build sync in MVP, but include `owner_id`, `sync_version`/`updated_at`, and `deleted_at` columns from Day 1 so migration to cloud isn't painful. |
| 8 | **Account system** | **Guest-first (zero login wall at install), optional account binding later** | Asking users to sign up before creating their first resolution kills activation. Local UUID can bind to `owner_id` on later sign-in. |
| 9 | **Deletion policy** | **Drafts: hard-delete; Active/Closed: Archive first, hard-delete only from Archive with explicit warning** | Prevents catastrophic accidental loss of months of activity logs (`BR-13`, `BR-14`). |

---

## 5. Android & Flutter Engineering Opinion

### 5.1 "Liquid Glass" on Android: Performance & Contrast Warning
- Section 16 specifies Apple-inspired Liquid Glass (`subtle glass blur`, frosted white light theme, deep black dark theme).
- **Risk:** Wrapping every card in a `ListView` with Flutter's `BackdropFilter(ImageFilter.blur(...))` triggers expensive offscreen render-target passes per frame on mid-range Android GPUs—especially under dynamic scrolling.
- **Engineering Advice:**
  - Use **real blur (`BackdropFilter`) sparingly**—only on persistent floating navigation bars, modal sheets, or sticky detail headers.
  - For scrolling resolution cards, simulate frosted glass using **layered translucent gradients, subtle 1px gradient borders, and soft surface elevation**, which runs at 120fps on all Android devices.
  - Pair Light Theme frosted surfaces with opaque-enough surface tints (`>= 0.78–0.88` alpha) so text contrast never drops below WCAG AA when colored accents sit behind cards.

### 5.2 Android Local Notifications & Timezone Pitfalls
- **Risk:** Android OEMs (Xiaomi, Samsung, Vivo, Oppo) aggressively kill background services, and Android 12+ restricts `SCHEDULE_EXACT_ALARM` (`USE_EXACT_ALARM` requires Play Store policy justification for non-alarm/calendar apps).
- **Engineering Advice:**
  - Decide early whether reminders can use **inexact/windowed notifications** (WorkManager / `flutter_local_notifications` standard scheduling) or if exact alarms are truly needed—prefer non-exact/alarm-clock-safe scheduling unless user opts in, to avoid Google Play review rejection.
  - Always store reminder intent as **wall-clock local time + IANA timezone** (`07:00`, `Asia/Kolkata`), and re-sync scheduled notifications on: (a) app resume, (b) `ACTION_TIMEZONE_CHANGED` / `ACTION_TIME_CHANGED`, and (c) `BOOT_COMPLETED`.
  - Cap pre-scheduled notification slots (e.g., rolling **7–14 days** ahead) rather than scheduling 365 individual notifications upfront (Android limits concurrent alarms per app—typically 500 on Samsung/stock limits).

### 5.3 Schema & Date Storage in Drift (SQLite)
- Store pure calendar dates (`start_date`, `end_date`, `task_date`) as **ISO-8601 `YYYY-MM-DD` strings (or local date integers `20261202`)** rather than UTC timestamps!
- **Why:** Storing `start_date` as `2026-12-02T00:00:00Z` breaks immediately when a user in `UTC+5:30` travels to `UTC-5` (their start date shifts backward by a day!). Reserve UTC `int/DateTime` timestamps strictly for audit events (`created_at`, `updated_at`, `paused_at`, `completed_at`).

### 5.4 Recommended MVP Release Slicing
To avoid building 10 interdependent modules simultaneously before validating core UX:
- **MVP 1.0 (Core Loop):**
  - Guided Resolution Creation (Basic, Duration + Presets/Custom/Ongoing, Numeric Target, Simple Milestones, Daily/Selected Weekdays/Weekly/Custom Interval schedules, Local Reminders).
  - Resolution List + Detail Screen (4 independent progress indicators + Edit/Pause/Resume/Extend/Complete/Not Achieved/Archive).
  - Minimal `DailyTask` generation interface + Home Dashboard priority card.
- **MVP 1.1 / Fast Follow:**
  - Detailed historical analytics charts, target revision history UI, Archive search/restore polish, flexible weekly N-times/week optimization.
- **Phase 2 & 3:**
  - Templates, weighted milestones, Adaptive Assistant nudges, Cloud Sync, optional opt-in AI coaching.
