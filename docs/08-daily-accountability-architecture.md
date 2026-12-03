# Phase 5.0 — Daily Accountability Engine
## Architecture Discovery, Domain Design & Implementation Blueprint

**Document Status:** Architecture & Technical Design Only (No Dart code or schema changes applied)  
**Target Platform:** Android-first (Flutter + Riverpod + GoRouter + Drift/SQLite)  
**Compliance Baseline:** `docs/01-prd-resolution-management.md` (v1.1), `docs/03-technical-and-domain-spec.md`, `docs/07-architecture-security-scalability-standards.md`

---

## 1. Existing Architecture Inspection Findings

Inspection of the current repository (`lib/` and `docs/`) establishes the exact boundary between implemented, stubbed, and absent components:

### 1.1 Implemented & Verified Components
- **Drift Database (`lib/core/database/app_database.dart`):**
  - `schemaVersion => 1`, `PRAGMA foreign_keys = ON` in `beforeOpen`, non-destructive `onUpgrade` guard.
  - Six tables owned by Resolution Management: `Resolutions`, `ResolutionSchedules`, `ResolutionMilestones`, `ResolutionPauseHistory`, `ResolutionAuditEvents`, `TargetProgressLogs`.
  - Eight indexes/partial unique constraints including `uq_schedule_current`, `uq_open_pause`, and `uq_progress_activity_source` (on `target_progress_logs.source_activity_log_id`).
- **Date & Time Utilities:**
  - `LocalDate` (`lib/core/utils/local_date.dart`): Pure `YYYY-MM-DD` calendar value type using internal UTC midnight arithmetic, immune to DST/timezone shifts.
  - `AppClock` / `SystemAppClock` (`lib/core/utils/clock.dart`): Injectable clock returning `nowUtc()`, `todayLocal()`, and `currentTimezoneName()`.
  - `AppErrorMapper` (`lib/core/utils/app_error_mapper.dart`): Masks raw exceptions/SQL errors from UI surfaces.
- **Resolution Scheduling & Progress Integration (`lib/features/resolutions/`):**
  - `DailyScheduleSyncPort`, `DailyTaskStatus`, `ActivityLogSummary` (`domain/ports/daily_schedule_sync_port.dart`).
  - `ResolutionUseCaseHelpers.syncActiveTasksAndReminders` (`domain/usecases/resolution_usecase_helpers.dart`): Calculates a 14-day rolling horizon (`rollingSyncHorizonDays = 14`) bounded by `[max(today, startDate), min(endDate ?? today+13, today+13)]` and delegates to `DailyScheduleSyncPort.syncTasksForResolution(...)`.
  - `ResolutionUseCaseHelpers.cancelTasksAndReminders`: Calls `DailyScheduleSyncPort.cancelFutureTasks(resolutionId, fromDate: today)` on Pause, Complete, CloseNotAchieved, Archive, and beyond `endDate + 1` when deadlines shorten in `EditResolution`.
  - `ResolutionSchedule.isEffectiveOn(LocalDate)` and `isScheduledOn(LocalDate)` (`domain/entities/resolution_schedule.dart`): Supports `daily`, `selectedWeekdays`, fixed-day `weekly`, and `customInterval` (anchored via `intervalAnchorDate ?? effectiveFrom`).
  - `RecordTargetProgress.syncFromActivity` (`domain/usecases/record_target_progress.dart`) & `ResolutionLocalDataSource.syncActivityTargetProgress`: Atomically upserts a `target_progress_logs` entry keyed by `source_activity_log_id` (`deltaValue = 0.0` on undo) and recomputes `resolutions.achieved_value = MAX(0, SUM(delta_value))`.
  - `ActivityConsistencyCalculator` (`domain/calculators/activity_consistency_calculator.dart`): Consumes `List<ActivityLogSummary>` alongside schedule versions and pause records.
- **Liquid Glass Design System (`lib/core/theme/`, `lib/core/widgets/`):**
  - `LiquidGlassThemeExtension`, `AmbientGlassScaffold`, `LiquidGlassCard` (selective gradient borders, no per-card `BackdropFilter`), `GlassStatusBadge`, `GlassProgressBar`, `GlassPillButton`.

### 1.2 Stubbed Components
- `_NoopDailyScheduleSyncPort` (`lib/features/resolutions/presentation/providers/resolution_providers.dart`): Bound to `dailyScheduleSyncPortProvider`; performs no-op writes and returns `[]` for `getActivityHistory`.
- `_NoopResolutionReminderPort`: Bound to `resolutionReminderPortProvider` (Notification Engine remains out of scope).
- `ResolutionSignalsProvider` (`domain/ports/resolution_signals_provider.dart`): Abstract interface only; no concrete implementation or Riverpod provider exists yet.

### 1.3 Absent Components (To Be Designed Here)
- No `daily_tasks` or `activity_logs` Drift tables exist in `AppDatabase`.
- No `lib/features/daily_accountability/` module exists.
- No `lib/features/habits/` module exists (no `habits` table, habit entity, or habit recurrence repository).
- No `Today` screen or route exists in `AppRouter` (`lib/app/router/app_router.dart`).

---

## 2. Current Implementation Reuse Analysis

| Component | Classification | Action for Phase 5 |
|---|---|---|
| `LocalDate`, `AppClock`, `AppErrorMapper` | **Reuse Unchanged** | Inject via existing Riverpod providers (`appClockProvider`) for all date math and error masking. |
| `DailyTaskStatus`, `ActivityLogSummary`, `DailyScheduleSyncPort` | **Reuse + Implement** | Keep the exact Resolution Management port contract intact; build the real adapter inside `daily_accountability` (or a shared integration adapter) to replace `_NoopDailyScheduleSyncPort`. |
| `RecordTargetProgress.syncFromActivity` | **Reuse via Port** | Expose behind a slim `ResolutionTargetAttributionPort` so Daily Accountability updates `target_progress_logs` without writing to Resolution tables directly. |
| `ResolutionSchedule.isScheduledOn` / `isEffectiveOn` | **Reuse + Extend Carefully** | Reuse directly for `daily`, `selectedWeekdays`, fixed `weekly`, and `customInterval`. Handle `weeklyTargetCount != null` explicitly (see Gap #2 & Open Decision #1). |
| `LiquidGlassCard`, `AmbientGlassScaffold`, `GlassProgressBar`, `GlassStatusBadge`, `GlassPillButton` | **Reuse Unchanged** | Compose Today screen with existing phone-optimized components (`360×800`, `48dp` targets, `2.0x` text scaling). |
| `ResolutionDetailScreen` & `CreateResolutionWizardScreen` | **Keep Unchanged** | Only `dailyScheduleSyncPortProvider` override/binding changes so Consistency & Activity History populate automatically. |

### Critical Mismatches & Gaps Identified During Inspection
1. **`EditResolution` future-dated schedule edge case:** `ResolutionUseCaseHelpers.syncActiveTasksAndReminders` passes `[today, today+13]` with the *new* `ResolutionSchedule`, even if `schedule.effectiveFrom > today`. Daily Accountability's `syncTasksForResolution` **must** check `schedule.isEffectiveOn(date)` and preserve tasks for dates `< schedule.effectiveFrom`.
2. **Flexible weekly (`weeklyTargetCount != null`) mismatch:** `ResolutionSchedule.isScheduledOn(date)` returns `false` when `weeklyTargetCount != null` (`resolution_schedule.dart` line 77). Flexible *"N times per week"* resolutions need an explicit daily surfacing rule (Open Decision #1).
3. **`SystemAppClock.currentTimezoneName()` limitation:** Currently returns `DateTime.now().timeZoneName` (OS abbreviation/name like `'IST'` rather than IANA `'Asia/Kolkata'`). Real travel/IANA timezone detection will require an `AppTimezoneService` or `flutter_timezone` in a later phase when exact timezone offsets matter.
4. **Unbounded `getActivityHistory(resolutionId)`:** Currently returns the full list of `ActivityLogSummary`. Add an optional date-windowed query or paginated history method alongside the port method as data scales (`Standards` §C).

---

## 3. Feature Boundaries & Dependency Diagram

The app remains a **modular monolith** with strict unidirectional dependencies (`UI → Providers → UseCases → Repository Interfaces → DataSources → Drift`):

```text
┌─────────────────────────────────────────────────────────────────────────┐
│                         Presentation / App Shell                        │
│   AppRouter (/today, /resolutions, ...)  •  Liquid Glass Core Widgets   │
└──────────────────┬───────────────────────────────────┬──────────────────┘
                   │                                   │
                   ▼                                   ▼
┌─────────────────────────────────┐  ┌────────────────────────────────────┐
│      features/resolutions       │  │   features/daily_accountability    │
│  (Owns Resolutions, Schedules,  │  │  (Owns DailyTasks & ActivityLogs)  │
│   Pauses, TargetProgressLogs)   │  │                                    │
│                                 │  │  • Implements DailyScheduleSyncPort│
│  Calls: DailyScheduleSyncPort ──┼──┼─►• Consumes:                       │
│  Exposes: TargetAttributionPort◄┼──┼──  - ResolutionScheduleReadPort    │
└─────────────────────────────────┘  │    - HabitScheduleReadPort         │
                                     │    - TargetAttributionPort         │
                                     └─────────────────▲──────────────────┘
                                                       │
                                     ┌─────────────────┴──────────────────┐
                                     │       features/habits (Future/5.4) │
                                     │  (Owns Habits, Pause/Archive state)│
                                     └────────────────────────────────────┘
```

### Boundary Guarantees
- **Daily Accountability NEVER writes** to `resolutions`, `resolution_schedules`, `target_progress_logs`, or `habits` tables directly.
- **Resolution Management NEVER writes** to `daily_tasks` or `activity_logs` tables directly.
- **Shared Core (`lib/core/`):** Only database (`AppDatabase`), `LocalDate`, `AppClock`, `AppErrorMapper`, and Liquid Glass UI primitives live in `core/`.

---

## 4. Domain Model & Daily Task Lifecycle

### 4.1 Activity Source Model (`ActivitySourceType`)
- `resolution`: Originated from an `Active` Resolution and its active `ResolutionSchedule`.
- `habit`: Originated from an `Active` Everyday Habit (daily, selected weekdays, custom interval, optional quantity + unit).

### 4.2 Daily Task States (`DailyTaskStatus`)
Reuses the existing 6 states in `daily_schedule_sync_port.dart`:

1. **`notStarted`** *(Scheduled / Not Started)* — Generated for today or a future date within the rolling horizon; awaiting user action.
2. **`inProgress`** — Optional active/started state (e.g., user began a timed session or saved draft progress without finishing).
3. **`completed`** — User fulfilled the planned task. Records an `ActivityLog` and attributes `plannedQuantity` (if configured) to `RecordTargetProgress.syncFromActivity`.
4. **`partiallyCompleted`** — User made meaningful progress below the full planned goal (e.g., 15 min of 45 min, or 2 km of 5 km). Records an `ActivityLog` with `actualQuantity`; **never** silently counted as `0.5` of a completed task.
5. **`intentionallySkipped`** — User consciously chose to skip for a valid reason/rest without guilt. Recorded in `ActivityLog`; excluded from `missed` counts, and **never** counted as `completed`.
6. **`missed`** — A past scheduled task (`localDate < today`) that was never resolved (`notStarted` or `inProgress`) when the calendar day rolled over. **Future tasks (`localDate >= today`) must NEVER be marked `missed` (`BR-08`).**

### 4.3 Valid State Transition Matrix

| From \ To | `inProgress` | `completed` | `partiallyCompleted` | `intentionallySkipped` | `missed` | `notStarted` (Undo/Reset) |
|---|---|---|---|---|---|---|
| **`notStarted`** | User starts | User completes | User logs partial | User skips | System rollover (`date < today`) | — |
| **`inProgress`** | — | User completes | User logs partial | User skips | System rollover (`date < today`) | User resets |
| **`completed`** | User corrects | Update note/qty | User corrects down | User corrects | Invalid | User undoes (reverses target delta) |
| **`partiallyCompleted`** | User resumes | User finishes | Update qty/note | User converts to skip | Invalid | User undoes (reverses target delta) |
| **`intentionallySkipped`** | Invalid | User retroactively completes | User retroactively logs partial | Update note | Invalid | User un-skips (`date == today` or re-evaluate) |
| **`missed`** | Invalid | User corrects past day | User corrects past day | User excuses past day | — | Invalid (must resolve to a factual outcome) |

### 4.4 Undo, Partial Progress & Reversal Safety
- **Target Attribution Rule:**
  - `completed`: attributes `plannedQuantity` (or user-entered `actualQuantity`, defaulting to `schedule.dailyQuantity`) via `RecordTargetProgress.syncFromActivity(deltaValue: qty)`.
  - `partiallyCompleted`: attributes user-entered `actualQuantity` (if units match the resolution target; otherwise `0` if purely duration/checklist partial).
  - `notStarted` / `intentionallySkipped` / `missed`: attributes `0.0` via `syncFromActivity(deltaValue: 0.0)`, cleanly reversing any prior credit in `target_progress_logs` without losing the audit trail!
- **Duplicate Completion Prevention:** Transitioning `completed -> completed` with identical values is a no-op (idempotent); mutating an already-logged task updates the task status and appends a superseding `ActivityLog` inside a single DB transaction.

---

## 5. Scheduling, Task Identity & Idempotency Strategy

### 5.1 Extending Task Identity for Resolutions & Habits
Previous specs referenced `(resolution_id, local_date, slot_index)`. To support Habits and future sources cleanly in one normalized table without duplicate schemas:

- **Canonical Unique Task Identity:**
  **`(source_type, source_id, local_date, slot_index)`**
  - `source_type`: `'resolution'` | `'habit'`
  - `source_id`: UUID of the parent Resolution or Habit
  - `local_date`: `'YYYY-MM-DD'`
  - `slot_index`: `INTEGER NOT NULL DEFAULT 0` (allows multiple slots per day if needed later, while guaranteeing at most one task per slot per day).
  - For resolutions, `(source_type = 'resolution', source_id = resolution_id, local_date, slot_index)` preserves 100% compatibility with `BR-17`.

### 5.2 Deterministic Generation & Cleanup Rules
1. **Eligibility Check per Date `d` in `[fromDate, toDateInclusive]`:**
   - Source must be `active` (`Draft`, `Paused`, `Completed`, `Not Achieved`, `Archived` emit **zero** future tasks).
   - `d >= source.startDate` and `(source.endDate == null || d <= source.endDate)`.
   - `d` must **not** fall inside any pause interval (`ResolutionPauseRecord.containsDate` / Habit pause span).
   - For Resolutions, locate the schedule version `s` effective on `d` (`s.effectiveFrom <= d && (s.effectiveTo == null || d <= s.effectiveTo)`) and verify `s.isScheduledOn(d)`.
2. **Idempotent Upsert (`BR-17`):**
   - If no row exists for `(source_type, source_id, local_date, slot_index)`: insert `notStarted` with snapshots (`title_snapshot`, `category_snapshot`, `preferred_time_minutes`, `expected_duration_minutes`, `planned_quantity`, `unit`, `schedule_version_id`).
   - If a row **already exists** and `status == 'notStarted'` (unresolved future/today task): update mutable plan snapshots (`title_snapshot`, `preferred_time_minutes`, `expected_duration_minutes`, `planned_quantity`) if the plan changed.
   - If a row **already exists** and `status != 'notStarted'` (completed, partial, skipped, inProgress, missed): **leave historical task untouched (`BR-05`, `BR-18`)**.
   - If an existing `notStarted` task for `d >= today` is no longer eligible (e.g., schedule switched from Daily to Mon/Wed/Fri): delete only unstarted future/today tasks (`status == 'notStarted' AND local_date >= today`).
3. **Midnight / App-Resume Rollover:**
   - On app launch / foreground resume / date change, mark past unresolved tasks (`local_date < today AND status IN ('notStarted', 'inProgress')`) as `missed`, and ensure the rolling horizon (`[today, today + 13]`) is synced for all active sources.
   - **Never** backfill `missed` tasks for dates prior to `first_activated_local_date` (`Edge Case #1`) or during paused windows (`BR-04`, `BR-09`).

---

## 6. Activity Logging Design

`daily_tasks` (the **plan**) and `activity_logs` (the **factual execution history**) are strictly separated:

- **`daily_tasks`:** Holds one row per `(source_type, source_id, local_date, slot_index)`, tracking the current lifecycle status of that scheduled instance and snapshot metadata from when it was scheduled.
- **`activity_logs`:** Append-only event ledger recording *what actually happened*:
  - Every completion, partial log, skip, missed rollover, or historical correction inserts an `ActivityLog` row with `occurred_at` (UTC epoch millis), `logged_local_date` (`YYYY-MM-DD`), `status`, `actual_quantity`, `actual_duration_minutes`, `note`, `timezone`, and `supersedes_log_id` (nullable FK to prior log when correcting a past entry).
  - Exactly **one** `is_current = 1` row per `daily_task_id` represents the active factual outcome at any moment, while superseded rows preserve the complete correction audit trail (`Standards` §D).
  - **Transactional Consistency:** Changing a task's status updates `daily_tasks.status`, marks any prior `is_current` `activity_logs` row as `is_current = 0`, inserts the new `activity_logs` row (`is_current = 1`), and invokes `TargetAttributionPort` inside one coordinated unit of work.

---

## 7. Database Schema & Migration Proposal (`schemaVersion: 2`)

> **Design Only:** No schema modifications are made in Phase 5.0. When Phase 5.1 executes, `AppDatabase.schemaVersion` increments from `1` to `2` using Drift `stepByStep` migrations (no `destructiveFallback`).

### 7.1 Proposed Table: `daily_tasks`
| Column | Type | Nullable | Constraints / Notes |
|---|---|---|---|
| `id` | `TEXT` (UUIDv7) | NO | Primary key |
| `source_type` | `TEXT` | NO | `'resolution'` \| `'habit'` |
| `source_id` | `TEXT` | NO | Parent Resolution or Habit UUID |
| `schedule_version_id` | `TEXT` | YES | Reference to schedule version active when scheduled |
| `local_date` | `TEXT` | NO | `YYYY-MM-DD` local calendar date |
| `slot_index` | `INTEGER` | NO | Default `0` (`CHECK (slot_index >= 0)`) |
| `title_snapshot` | `TEXT` | NO | Snapshot of Resolution/Habit title (`CHECK (length(trim(title_snapshot)) >= 1)`) |
| `category_snapshot` | `TEXT` | YES | Optional display category snapshot |
| `preferred_time_minutes` | `INTEGER` | YES | `0..1439` |
| `expected_duration_minutes` | `INTEGER` | YES | `> 0` when set |
| `planned_quantity` | `REAL` | YES | `> 0` when set |
| `quantity_unit` | `TEXT` | YES | Unit snapshot (e.g., `'km'`, `'pages'`) |
| `status` | `TEXT` | NO | `not_started` \| `in_progress` \| `completed` \| `partially_completed` \| `intentionally_skipped` \| `missed` |
| `timezone` | `TEXT` | NO | Scheduling timezone context |
| `created_at` | `INTEGER` | NO | Epoch millis (UTC) |
| `updated_at` | `INTEGER` | NO | Epoch millis (UTC) |
| `deleted_at` | `INTEGER` | YES | Soft-delete tombstone for future cloud sync |

**Indexes & Constraints on `daily_tasks`:**
- `CREATE UNIQUE INDEX uq_daily_task_source_slot ON daily_tasks(source_type, source_id, local_date, slot_index) WHERE deleted_at IS NULL;` *(enforces `BR-17`)*
- `CREATE INDEX idx_daily_tasks_date_status ON daily_tasks(local_date, status) WHERE deleted_at IS NULL;` *(fast Today & rollover queries)*
- `CREATE INDEX idx_daily_tasks_source_date ON daily_tasks(source_type, source_id, local_date);` *(fast per-resolution/habit history)*

### 7.2 Proposed Table: `activity_logs`
| Column | Type | Nullable | Constraints / Notes |
|---|---|---|---|
| `id` | `TEXT` (UUIDv7) | NO | Primary key (maps to `TargetProgressLogs.sourceActivityLogId`) |
| `daily_task_id` | `TEXT` | NO | FK -> `daily_tasks.id` (`ON DELETE CASCADE`) |
| `source_type` | `TEXT` | NO | `'resolution'` \| `'habit'` |
| `source_id` | `TEXT` | NO | Parent Resolution or Habit UUID |
| `logged_local_date` | `TEXT` | NO | `YYYY-MM-DD` |
| `status` | `TEXT` | NO | `completed` \| `partially_completed` \| `intentionally_skipped` \| `missed` \| `reverted` |
| `actual_quantity` | `REAL` | YES | `>= 0` when set |
| `actual_duration_minutes` | `INTEGER` | YES | `>= 0` when set |
| `note` | `TEXT` | YES | Optional user note or correction reason |
| `supersedes_log_id` | `TEXT` | YES | Self-reference to prior `activity_logs.id` on correction |
| `is_current` | `INTEGER` | NO | Boolean `1` for current effective log, `0` if superseded |
| `timezone` | `TEXT` | NO | Timezone when logged |
| `occurred_at` | `INTEGER` | NO | Event timestamp in UTC epoch millis |
| `created_at` | `INTEGER` | NO | Record creation UTC millis |

**Indexes & Constraints on `activity_logs`:**
- `CREATE UNIQUE INDEX uq_activity_log_current_task ON activity_logs(daily_task_id) WHERE is_current = 1;` *(guarantees single current log per task)*
- `CREATE INDEX idx_activity_logs_source_date ON activity_logs(source_type, source_id, logged_local_date, is_current);`

### 7.3 Proposed Table: `habits` (Minimal Phase 5.4 Schema Preview)
A dedicated `habits` table (`id`, `title`, `category`, `status` [`active`\|`paused`\|`archived`], `recurrence_type`, `selected_days_mask`, `interval_days`, `interval_anchor_date`, `preferred_time_minutes`, `expected_duration_minutes`, `target_quantity`, `quantity_unit`, `start_date`, `timezone`, `created_at`, `updated_at`, `deleted_at`) will be owned by `features/habits/` and added in the same `v2` or `v3` migration depending on whether Habits ship in Phase 5.4.

### 7.4 Migration Plan (`v1 -> v2`)
1. Export Drift `v1` schema snapshot (`drift_schemas/drift_schema_v1.json`) and generate `v2` snapshot.
2. Implement `onUpgrade: stepByStep(from1To2: ...)` creating `daily_tasks`, `activity_logs`, and all new indexes **without touching any `v1` Resolution tables or rows**.
3. Verify zero data loss via Drift `SchemaVerifier` migration tests (`v1` populated with active/paused resolutions -> migrate to `v2` -> assert 100% of Resolution rows, schedules, milestones, pauses, audits, and target logs survive intact).

> **Phase 5.1 Implementation Note:** Both Daily Accountability (`daily_tasks`, `activity_logs`) and Habits (`habits`, `habit_pause_history`) tables plus all 7 `v2` indexes were implemented together in `AppDatabase` (`schemaVersion => 2`), with `daily_tasks.completed_at` and `activity_logs.event_type`/`quantity_unit` added for deterministic completion timestamps and unit-preserving logs. Because `drift_dev 2.34.0` has an upstream `drift3_preview` `GeneratedDatabase.schema` compile mismatch against `drift 2.34.4` blocking `dart run drift_dev schema dump` / `SchemaVerifier`, `v1 -> v2` migration is verified using a genuine `v1` DDL snapshot ([v1_schema_snapshot.dart](../test/core/database/v1_schema_snapshot.dart)) and temp-file SQLite `onUpgrade` tests ([app_database_migration_test.dart](../test/core/database/app_database_migration_test.dart)). See [09-phase5-1-implementation-report.md](09-phase5-1-implementation-report.md).

---

## 8. Daily Accountability Calculation Rules

All metrics apply:
$$\text{Completion Rate (\%)} = \frac{\text{Completed Eligible Scheduled Activities}}{\text{Total Eligible Scheduled Activities}} \times 100$$

1. **Today Counts (`local_date == today`):**
   - `scheduledToday`: count of active `daily_tasks` for `today` (excludes paused/archived/completed sources).
   - `completedToday`: tasks with `status == completed`.
   - `partialToday`: tasks with `status == partiallyCompleted` (reported separately; **never** weighted `0.5`).
   - `skippedToday`: tasks with `status == intentionallySkipped` (reported separately).
   - `remainingToday`: tasks with `status IN (notStarted, inProgress)`.
   - `missedToday`: **always `0`** (`BR-08`: today is not over).
   - `dailyCompletionPercent`: `scheduledToday == 0 ? null : (completedToday / scheduledToday) * 100`.
2. **Historical Date / Weekly / Monthly Summary (`dateRange` in past or up to `today`):**
   - Eligible tasks = tasks in `dateRange` belonging to active (non-paused) intervals; unresolved `today` tasks (`notStarted` / `inProgress` on `today`) are excluded from historical consistency denominators (matching `ActivityConsistencyCalculator` `BR-08`), while all past scheduled tasks (`< today`) remain in the denominator (`completed + partial + skipped + missed`).
   - **Never** treat `intentionallySkipped` or `partiallyCompleted` as `completed` in the headline percentage.
   - Surface breakdown counts cleanly: `Completed`, `Partial`, `Skipped`, `Missed`.

---

## 9. Today Screen — Product & UI Blueprint (Android-First)

Built with existing Liquid Glass tokens (`AmbientGlassScaffold`, `LiquidGlassCard`, `GlassProgressBar`, `GlassStatusBadge`, `GlassPillButton`, `48dp` minimum touch targets, `AppErrorMapper`):

### 9.1 Screen Hierarchy
1. **Top Selective-Blur Header:** `"Today"` + formatted date (`Thu, Dec 3`), theme toggle, and calendar date-selector button (allowing inspection/correction of recent past dates without allowing future completions).
2. **Daily Progress Overview Card (`useGradientBorder: true`):**
   - Headline completion readout (`"3 of 5 completed • 60%"` or `"Rest day — no tasks scheduled"`).
   - `GlassProgressBar` for today's strict completion + non-judgmental breakdown chips (`Partial`, `Skipped`, `Remaining`).
3. **Grouped / Chronological Checklist:**
   - Each `DailyTaskCard` (`LiquidGlassCard` with neutral hairline border) shows:
     - Title (`title_snapshot`), optional duration/quantity (`45 min` / `5 km`), preferred time.
     - Source badge (`GlassStatusBadge` distinguishing **Resolution** vs. **Habit**).
     - Primary `48×48 dp` completion toggle + overflow/quick action menu (`Log Partial`, `Skip Intentionally`, `Undo` / `Correct`).
4. **Partial Progress Sheet:** Bottom sheet accepting numeric quantity/minutes + optional note; warns cleanly if quantity >= planned (offering `"Mark Completed"` instead!).
5. **States:**
   - **Empty State:** Non-guilty rest-day / onboarding card with CTA to `"View Resolutions"` (and `"Add Habit"` once Phase 5.4 lands).
   - **Loading / Error State:** Skeleton or `CircularProgressIndicator` + `AppErrorMapper` retry card (never exposing raw DB errors).
   - **Offline Banner:** Not needed as an error because 100% of Today flows execute locally offline.

### 9.2 Navigation Integration
- Add `AppRoutes.today = '/today'` in `AppRouter` (with a clean bottom navigation bar or top switch between **Today** and **Resolutions** in Phase 5.5, leaving existing Resolution List/Wizard/Detail visual styling intact).

---

## 10. Offline, Reliability & Security Considerations

- **100% Offline-First:** All task generation, completions, skips, partial logs, and historical edits commit locally to Drift SQLite inside `db.transaction(...)`.
- **Idempotency & Concurrency:** Unique index `uq_daily_task_source_slot` prevents duplicate tasks on rapid app restarts or concurrent syncs; `uq_activity_log_current_task` prevents duplicate current completion logs.
- **Privacy & Error Handling:** `AppErrorMapper` masks unexpected DB errors; personal notes (`activity_logs.note`) and resolution motivations stay on-device (`android:allowBackup="false"`).
- **Future Sync Compatibility:** UUIDv7 primary keys, `updated_at` UTC timestamps, and `deleted_at` tombstones on `daily_tasks` prepare for Phase 6+ sync without adding cloud/Firebase/AI dependencies now.

---

## 11. Complete Test Matrix

| Category | Test Scenarios |
|---|---|
| **Schedule Generation** | Daily; Selected Weekdays; Weekly fixed day; Every N days (`customInterval` anchor); Ongoing (`endDate == null`); Past `startDate` (`Edge Case #1` no backfill); Future `startDate` (`Edge Case #2` zero premature tasks); End-date boundary stop |
| **Schedule Versioning & Pauses** | Mid-month schedule edit preserves past tasks and replaces future unstarted tasks (`BR-18`); Future `effectiveFrom` preserves `[today, effectiveFrom)` under old schedule; Pause cancels future tasks (`BR-04`); Resume generates from `today` forward with zero paused-window backfill |
| **Habits (Phase 5.4)** | Daily habit; Selected weekdays; Custom interval; Paused/Archived habit stops future tasks |
| **Task Lifecycle & Idempotency** | Repeated sync on same day yields zero duplicates (`BR-17`); Duplicate completion tap is idempotent; `notStarted -> completed -> partial -> undone` reversibility; `notStarted -> intentionallySkipped` keeps `missed == 0`; Past `notStarted` rolls over to `missed` while `today` stays open (`BR-08`); Historical past-day correction updates `is_current` log and keeps superseded log |
| **Target Attribution** | Completing/partially completing/undoing a resolution task atomically updates `target_progress_logs` (`uq_progress_activity_source`) and `resolutions.achieved_value` |
| **Timezone & Dates** | `YYYY-MM-DD` date-only preservation across timezone changes (`BR-16`); Same-day travel doesn't duplicate tasks (`Edge Case #12`) |
| **Persistence, Migration & UI** | Drift `v1 -> v2` `SchemaVerifier` preserves all `v1` Resolution data; App restart preserves state; Today Screen widget tests on `360×800` at `1.5x`–`2.0x` font scaling |

---

## 12. Phase-by-Phase Implementation Roadmap

### Phase 5.1 — Domain & Data Foundation
- **Objective:** Define `DailyTask` & `ActivityLog` domain entities, lifecycle policy, repository contracts, `v1 -> v2` Drift migration, and data sources.
- **Modules:** `lib/core/database/`, `lib/features/daily_accountability/{domain,data}/`.
- **Acceptance Criteria:** `SchemaVerifier` `v1 -> v2` migration passes; unique constraints & transactions verified in tests.

### Phase 5.2 — Task Generation Engine
- **Objective:** Implement deterministic rolling-horizon generator (`SyncDailyTasks`), midnight/resume `RolloverMissedTasks`, and idempotent cleanup.
- **Dependencies:** Phase 5.1.
- **Acceptance Criteria:** All schedule types, pause intervals, effective-dated versions, and boundary tests pass with controllable `AppClock`.

### Phase 5.3 — Activity Logging & State Transitions
- **Objective:** Implement `CompleteTask`, `LogPartialTask`, `SkipTask`, `UndoOrCorrectTask` UseCases with `activity_logs` superseding and `TargetAttributionPort`.
- **Dependencies:** Phase 5.1–5.2.
- **Acceptance Criteria:** Atomic `target_progress_logs` attribution/reversal and historical correction tests pass.

### Phase 5.4 — Resolution & Habit Integration
- **Objective:** Replace `_NoopDailyScheduleSyncPort` with real `DriftDailyScheduleSyncAdapter` + build minimal `features/habits/` domain/data CRUD (`active/paused/archived` + recurrence) feeding the generator.
- **Dependencies:** Phase 5.1–5.3.
- **Acceptance Criteria:** Resolution Detail Screen's Activity History & Consistency populate live from `DailyTask`/`ActivityLog` records; Habit tasks generate & log alongside Resolution tasks.

### Phase 5.5 — Today Screen UI & Navigation Shell
- **Objective:** Implement `TodayScreen`, `DailyTaskCard`, partial-log bottom sheet, date switcher, and shell navigation between **Today** and **Resolutions** in Liquid Glass theme.
- **Dependencies:** Phase 5.2–5.4.
- **Acceptance Criteria:** Phone viewport (`360×800`) + `2.0x` text scale + Light/Dark widget tests pass with `0` analyzer issues.

### Phase 5.6 — Historical Tracking & End-to-End Integration Testing
- **Objective:** Implement weekly/monthly summary calculators, historical correction flows, and full Resolution → Schedule → Today Task → Activity Log → Target Progress integration tests.
- **Dependencies:** Phase 5.1–5.5.
- **Acceptance Criteria:** Complete Phase 5 test matrix green (`dart format`, `flutter analyze`, `flutter test`).

---

## 13. Open Decisions & Unresolved Risks (Require Approval Before Phase 5.1)

1. **Open Decision #1 — Flexible Weekly Target (`weeklyTargetCount`):** When a Resolution uses *"3 times per week"* without fixed weekdays, should Daily Accountability:
   - *(Option A — Recommended)* Surface a `"Flexible this week (X/3 done)"` task on Today whenever weekly completions `< weeklyTargetCount` (and not yet done today), OR
   - *(Option B)* Require the user to choose default preferred days during creation?
2. **Open Decision #2 — Habits Scope in Phase 5:** Should Phase 5.4 include a full Habits UI (create/edit/pause/archive habits), or only the Habits domain/data layer + quick-add sheet from Today while keeping full Habit management for Phase 6?
3. **Open Decision #3 — Historical Correction Window:** Should users be allowed to log/correct past unresolved or missed tasks for **any** past date, or within a sensible window (e.g., last 7 or 30 days) with an explicit edit indicator?
4. **Open Decision #4 — Primary App Landing Tab:** Once Today Screen ships in Phase 5.5, should the app open on **Today** (recommended for daily use) or **Resolutions**?
5. **Unresolved Technical Risk — IANA Timezone Detection:** `SystemAppClock.currentTimezoneName()` currently uses Dart's `DateTime.now().timeZoneName` (OS-dependent label). Confirm whether to add `flutter_timezone` in Phase 5.2 for reliable IANA timezone detection across travel.
6. **Unresolved Performance Risk — `filteredResolutionsProvider` N+1 Queries:** Currently fetches `getPauseHistory` per resolution row in `ResolutionListScreen`; should be batched alongside Phase 5.4 integration.
