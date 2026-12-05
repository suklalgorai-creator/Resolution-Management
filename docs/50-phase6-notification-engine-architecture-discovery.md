# Phase 6.0 — Notification Engine Architecture Discovery & Blueprint

**Date:** 2026-12-05  
**Status:** Architecture Discovery Complete (Zero code, test, schema, dependency, or manifest changes made)  
**Platform Strategy:** Android-first (Flutter 3.41.5 / Dart 3.11.3)  
**Target Tasks:** `T-029` (`PARTIALLY COMPLETE`), `T-030` (`NOT STARTED`), `T-055` (`NOT STARTED`); Post-MVP `T-031` (`NOT STARTED`)

---

## 1. Executive Summary

Resolution Assistant has a deterministic, well-tested offline-first foundation (Drift/SQLite `schemaVersion => 4`, Riverpod 3.3.2, GoRouter 17.5.0, `flutter_timezone: ^5.1.1`, and `AppPreferencesStore` backed by `shared_preferences: ^2.5.6`), **but zero runtime notification infrastructure exists today**. All Resolution reminder hooks point to `_NoopResolutionReminderPort`, Habits have schema/UI reminder toggles with no notification port or lifecycle cancellation hooks, and `AndroidManifest.xml` declares no notification, boot-recovery, or exact-alarm permissions.

This blueprint recommends a **bounded-window (`<= 14` days), deterministic, privacy-minimized Local Notification Engine** built behind clean domain ports (`ResolutionReminderPort` + a parallel `HabitReminderPort` and global `NotificationReconciler`), backed by `flutter_local_notifications` + `timezone`, reconciled automatically at startup, app resume, timezone changes, and domain mutations, and kept strictly decoupled from future cloud sync (`Supabase`), AI, and the later full-screen In-App Alarm Engine (`T-031`).

**Smallest Safe MVP Recommendation:** Per-item Resolution & Habit schedule reminders, Resolution deadline lead reminders (`deadlineReminderDaysBefore`), optional Pause resume nudge (`resumeNudgeAtUtcMillis`), global quiet hours + enable/disable controls in `Profile`, Android 13+ `POST_NOTIFICATIONS` + channel management, inexact Doze-safe fallback (`inexactAllowWhileIdle`) with optional exact-alarm escalation where granted, reboot/timezone/lifecycle reconciliation, and deep-link routing into `/today` or `/resolutions/:id`. Missed-task follow-ups, daily summary digests, snooze/actions, and full-screen alarms (`T-031`) should follow in later phases.

---

## 2. Actual Current-State Architecture (Verified Against Code)

| Area | Prompt Baseline | Verified Repository State | Discrepancies / Notes |
| :--- | :--- | :--- | :--- |
| Flutter / Dart SDK | Flutter/Dart app | **Flutter 3.41.5**, **Dart 3.11.3** (`pubspec.yaml`: `sdk: ^3.11.3`) | None |
| State & Routing | Riverpod + GoRouter | `flutter_riverpod: ^3.3.2`, `go_router: ^17.5.0` ([app_router.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/app/router/app_router.dart)) | None |
| Database & Schema | Drift/SQLite `v4` | `drift: ^2.34.4`, `drift_flutter: ^0.3.1`, `AppDatabase.schemaVersion => 4` ([app_database.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/core/database/app_database.dart#L47)) | Reminder columns already exist in `v1` (`resolutions`, `resolution_schedules`, `resolution_pause_history`) and `v2`/`v3` (`habits`) |
| Cloud Sync Boundary | Supabase reserved/deferred | Nullable `ownerId` fields only (`resolutions`, `habits`); zero network/auth plugins | None |
| Navigation & Landing | 5 tabs, `/today` default | `Home`, `Goals`, `Today`, `Progress`, `Profile` via `StatefulShellRoute.indexedStack`; `initialLocation` is `/today` when onboarded ([app_router.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/app/router/app_router.dart#L43-L111)) | `AppRoutes.isValidResolutionId` already validates `/resolutions/:id` (`^[A-Za-z0-9_-]{1,64}$`) |
| Timezone Support | Existing IANA support | `FlutterTimezoneService` (`flutter_timezone: ^5.1.1`) + `SystemAppClock` + `AppTimezoneCoordinator` ([timezone_service.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/core/utils/timezone_service.dart), [clock.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/core/utils/clock.dart)) | Resolves IANA string only; **`package:timezone` (tzdb) is NOT in `pubspec.yaml` or `pubspec.lock`** yet |
| Preferences Store | `AppPreferencesStore` | 4 keys: `app.theme_mode`, `app.onboarding_completed`, `app.onboarding_draft_resolution_id`, `app.onboarding_draft_habit_id` ([app_preferences.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/core/preferences/app_preferences.dart#L38-L43)) | Zero notification keys exist |
| Lifecycle & Sync | App startup & resume | `main()` resolves timezone + prefs pre-`runApp`; `ResolutionAssistantApp` (`AppLifecycleListener(onResume: ...)`) triggers `AppSyncController` single-flight `initializeIfNeeded`/`refresh` + `RolloverMissedTasks` + `TaskGenerationCoordinator.synchronizeWindow()` ([main.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/main.dart), [app.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/app/app.dart), [app_sync_controller.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/app/sync/app_sync_controller.dart)) | Ideal hook for post-sync notification reconciliation |
| Onboarding | Completion & drafts | 7-step flow (`OnboardingTimezoneNotificationsStep` shows read-only IANA timezone & states notifications arrive in future update) ([onboarding_schedule_complete_steps.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/features/onboarding/presentation/widgets/onboarding_schedule_complete_steps.dart#L67-L165)) | No reminder switches in onboarding (must stay untouched) |
| Resolution Reminders | `ResolutionReminderPort` | Called by 9 Resolution use cases (`CreateOrSaveDraft`, `ActivateResolution`, `EditResolution`, `PauseResolution`, `ResumeResolution`, `ExtendDeadline`, `CompleteResolution`, `CloseNotAchieved`, `ArchiveResolution`), bound to `_NoopResolutionReminderPort` ([resolution_providers.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/features/resolutions/presentation/providers/resolution_providers.dart#L37-L147)) | **`EditResolutionSheet`** exposes `_remindersEnabled` when `_editSchedule` is checked, **but drops `preferredTimeMinutes` (`null`) and does not expose `deadlineReminderDaysBefore`, `reminderDaysMask`, or `reminderOffsetMinutes`** ([edit_resolution_sheet.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/features/resolutions/presentation/widgets/edit_resolution_sheet.dart#L336-L350)) |
| Habit Reminders | Not yet wired | `Habit` / `Habits` table & `showHabitFormSheet` expose `remindersEnabled` + `preferredTimeMinutes` ([habit_form_sheet.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/features/habits/presentation/widgets/habit_form_sheet.dart#L236-L266)) | **Zero `HabitReminderPort` or lifecycle reminder cancellation exists** in `PauseHabit`, `ArchiveHabit`, `ResumeHabit`, `UnarchiveHabit`, or `HabitActionController` |
| Pause Resume Nudge | Domain/port support | `PauseResolutionCommand.resumeNudgeAtUtcMillis` & `ResolutionReminderPort.scheduleResumeNudge` exist ([pause_resolution.dart](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/lib/features/resolutions/domain/usecases/pause_resolution.dart#L19-L114)) | No UI in `ResolutionDetailActions` collects `resumeNudgeAtUtcMillis` yet |

---

## 3. Existing Notification & Technical Inventory

### A. Packages & SDK Configuration (`pubspec.yaml` & `android/`)
- **Notification / Background / TZ Packages Installed:** None for notifications or background work (`flutter_local_notifications`, `timezone`, `workmanager` are **not** in `pubspec.yaml` or `pubspec.lock`). Only `flutter_timezone: ^5.1.1` is installed.
- **Android Build Config ([android/app/build.gradle.kts](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/android/app/build.gradle.kts)):**
  - `applicationId = "com.resolutionassistant.resolution_assistant"`
  - `compileSdk = flutter.compileSdkVersion`, `minSdk = flutter.minSdkVersion`, `targetSdk = flutter.targetSdkVersion` (Flutter 3.41 defaults; exact resolved integers depend on local Android SDK/AGP — **`UNVERIFIED` via Gradle build on this host**)
  - Java/Kotlin target: `JavaVersion.VERSION_17`
  - Gradle: wrapper `gradle-8.14-all.zip`, AGP `8.11.1`, Kotlin `2.2.20` ([settings.gradle.kts](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/android/settings.gradle.kts))
  - **`isCoreLibraryDesugaringEnabled`** is **NOT** enabled yet (required later by `flutter_local_notifications` due to `java.time` APIs).
  - `MainActivity.kt`: plain `FlutterActivity` with zero custom `MethodChannel`/`EventChannel` ([MainActivity.kt](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/android/app/src/main/kotlin/com/resolutionassistant/resolution_assistant/MainActivity.kt)).
- **Android Manifest ([AndroidManifest.xml](file:///f:/Desktop/Sukal%20Projects/Resolution%20Management/android/app/src/main/AndroidManifest.xml)):**
  - `android:allowBackup="false"`, `.MainActivity` (`launchMode="singleTop"`, `exported="true"`).
  - **Permissions declared:** None in `main/AndroidManifest.xml` (`POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `SCHEDULE_EXACT_ALARM`, `WAKE_LOCK` are all absent; `debug/` and `profile/` manifests only add `INTERNET`).
  - **Receivers declared:** None.

### B. Existing Domain Contracts & Persistence Columns
1. **`Resolutions` / `Resolution`:** `deadlineReminderDaysBefore` (`int?`), `timezone`, `startDate`, `endDate`, `status` (`draft`, `active`, `paused`, `completed`, `not_achieved`, `archived`).
2. **`ResolutionSchedules` / `ResolutionSchedule`:** Effective-dated versions (`effectiveFrom`, `effectiveTo`) with `recurrenceType` (`daily`, `selected_weekdays`, `weekly`, `custom_interval`), `selectedDaysMask`, `intervalDays`, `intervalAnchorDate`, `weeklyTargetCount`, `preferredTimeMinutes` (`0..1439`), `remindersEnabled` (`bool`), `reminderDaysMask` (`int?`), `reminderOffsetMinutes` (`int`, default `0`). Note: `weekly` with `weeklyTargetCount != null` uses `FlexibleWeeklyProgressGenerator` and intentionally creates zero fixed `daily_tasks` rows.
3. **`ResolutionPauseHistory`:** `resumeNudgeAt` (`int?` UTC millis).
4. **`Habits` / `Habit`:** Completely independent of Resolutions (`Decision 2`). Has `status` (`active`, `paused`, `archived`), `startDate`, `recurrenceType` (`daily`, `selected_weekdays`, `custom_interval`), `selectedDaysMask`, `intervalDays`, `intervalAnchorDate`, `preferredTimeMinutes`, `remindersEnabled`, `reminderDaysMask`, `reminderOffsetMinutes`, `timezone`, `archivedLocalDate`.
5. **`DailyTasks` (`daily_tasks`):** Materialized `14`-day rolling window (`GenerationWindowPolicy.defaultHorizonDays = 14`, `today .. today + 13`) reconciled by `TaskGenerationCoordinator`. Stores `status` (`not_started`, `in_progress`, `completed`, `partially_completed`, `missed`, `intentionally_skipped`), `localDate`, `preferredTimeMinutes`, `titleSnapshot`, `deletedAt`.
6. **Historical Corrections (`CorrectHistoricalActivity`):** Edits only `<= 30` days in `[today - 30, today]` via append-only superseding `ActivityLog`; today's completion/skip/undo transitions (`DailyTask` row changes) **can** suppress today's still-pending reminder for that task, whereas past-day corrections (`localDate < today`) must **never** trigger reminder mutations.

### C. Existing Tests
- `184/184` automated tests pass on host (`test/`), including `_NoopReminderPort` in `task_generation_coordinator_test.dart` and `_SpyReminderPort` in `resolution_usecases_test.dart`.
- **Android Runtime Verification:** `UNVERIFIED` (`flutter devices` has no Android device/AVD attached).

---

## 4. Capability Classification: MVP / Later / Deferred

### A. Capability Matrix

| Capability | User Value | Required Data | Trigger Conditions | Scheduling Strategy | Cancellation Strategy | Failure Behavior | Stage |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Notification enable/disable controls** | Master control & trust | `app.notifications_enabled` pref | User toggle in Profile Settings | Gate planner; cancel all pending when turned off | `cancelAll()` on plugin adapter | Keep pref honest; retry cancel on next reconcile | **MVP** |
| **Notification permission handling** | Required on Android 13+ (`POST_NOTIFICATIONS`) | Runtime OS status + exact alarm capability | Contextual prompt on enabling reminder or in Profile | Never spam system dialog; show rationale / Settings link if permanent | If OS denied, skip OS calls & show Settings banner | Degrade gracefully; app & DB never fail | **MVP** |
| **Notification channel management** | Android 8+ mute/importance UX | Static channel specs (`schedule_reminders`, `deadline_alerts`) | App startup / before first schedule | Idempotent `createNotificationChannel` | OS manages user channel edits; never recreate-delete | Log non-PII diagnostic; fallback to default channel | **MVP** |
| **Resolution scheduled reminders** | Timely prompt for dated/recurring goals | `Resolution`, `ResolutionSchedule` (`remindersEnabled`, `preferredTimeMinutes`, `reminderOffsetMinutes`), active pauses, today's task status | Fixed days matching `reminderDaysMask ?? selectedDaysMask` over bounded horizon (`7–14` days); flexible weekly (`weeklyTargetCount != null`) uses `reminderDaysMask` or remaining-week check if enabled | Deterministic IDs + `zonedSchedule` per occurrence in `[today, today+H]` | Cancel by deterministic occurrence IDs on edit/pause/complete/close/archive/disable & on today's task completion/skip | Partial failure isolated per item; reconcile retries cleanly | **MVP** |
| **Habit scheduled reminders** | Daily routine consistency | `Habit` (`status == active`, `remindersEnabled`, `preferredTimeMinutes`, `reminderOffsetMinutes`), today's task status | Occurrence days (`matchesRecurrenceOn`) inside `[today, today+H]` | Same deterministic planner via new `HabitReminderPort` | Cancel on Pause, Archive, Edit-off, or today's task done/skip | Independent of Resolution scheduling | **MVP** |
| **Upcoming target-date reminders** | Prevents surprise goal deadlines | `Resolution` (`active`, `endDate != null`, `deadlineReminderDaysBefore != null`) | Date `endDate - deadlineReminderDaysBefore` at resolution's reminder time (or default `09:00` if null) | Single bounded occurrence inside horizon `[today, today+H]` | Cancel on `ExtendDeadline`, `Pause`, `Complete`, `CloseNotAchieved`, `Archive`, or setting cleared | Recomputed cleanly on full reconciliation | **MVP** (data & UI chip already exist in Wizard!) |
| **Pause resume nudge reminder** | Brings user back after pause | `ResolutionPauseRecord.resumeNudgeAt` | When paused user opted into `resumeNudgeAtUtcMillis > nowUtc` | Single `zonedSchedule` from UTC instant converted to current TZ | Cancel on `Resume`, `Archive`, or `Complete` | Non-fatal if missed while app/device off | **MVP** (port & command exist; UI prompt optional or quick follow-up) |
| **User-configurable reminder times** | Personal timing | Per-Resolution & Per-Habit `preferredTimeMinutes` (`0..1439`), plus `EditResolutionSheet` fix | User saves/edits Resolution or Habit | Re-run source plan + cancel removed slots + upsert changed slots | Cancel previous occurrences not in new plan | Reject out-of-range (`<0 || >1439`) in domain validator | **MVP** |
| **Quiet hours** | Prevents night/DND disturbance | Global `quiet_start_minutes`, `quiet_end_minutes`, `quiet_enabled` (`AppPreferencesStore`) | Computed candidate local minute falls inside `[start, end)` (supports midnight wrap) | **MVP rule:** Suppress (or shift post-quiet — owner decision `#4`) during planning | Cancelled/omitted occurrences simply excluded from planned batch | Invalid range falls back to quiet hours disabled | **MVP** (required by `03-technical-spec` §4 / `ResolutionReminderPort` doc) |
| **Timezone-aware scheduling** | Accuracy across travel & DST | `AppClock.currentTimezoneName()` + `tz.Location` + `FlutterTimezone` | Startup, resume, or TZ change | Resolve `tz.TZDateTime` from local wall-clock `(LocalDate, minutes)` in `tz.local`; reconcile on TZ change | Replace stale UTC triggers on full reconcile | If `'UTC'` fallback, mark degraded TZ & avoid shifting until valid IANA or schedule deterministically in resolved zone | **MVP** |
| **Rescheduling after device restart / app updates** | Restores `AlarmManager` schedule | Drift DB + prefs | `BOOT_COMPLETED`, `MY_PACKAGE_REPLACED` | Plugin `ScheduledNotificationBootReceiver` **plus** full Drift-backed reconciliation on next app start | Clean obsolete pending notifications on reconcile | If force-stopped, waits for manual app open (`AppSyncController`) | **MVP** |
| **Rescheduling on TZ / date change (app closed)** | Handles midnight & TZ shift | Drift DB + current OS date/TZ | Android `TIMEZONE_CHANGED` / `DATE_CHANGED` or next startup/resume | `AppSyncController` + lightweight native receiver / `WorkManager` periodic catch-up (`Later` if native receiver deferred; startup/resume for MVP) | Stale notifications cleared on reconcile | Startup/resume reconciles all active items | **MVP (startup/resume + plugin boot)**; **`Later` (closed-app TZ/date broadcast)** |
| **Lifecycle & schedule mutation sync** | Zero ghost alerts | Lifecycle usecases (`Pause`, `Archive`, `Complete`, `Close`, `Edit`) & `Today` task completion | After DB transaction commits | Reconcile modified source + clear obsolete occurrences | Immediate cancellation via ports; stale IDs pruned via registry | Reconcile queue retries on next trigger | **MVP** |
| **Daily accountability / optional summary digest** | Single morning/evening overview ("3 tasks today") | `DailyTask` counts for `today` + user-configured summary time | Fixed daily time, gated by `hasRemainingTasks` or user toggle | Separate `daily_summary` channel; scheduled over rolling `7–14` day window (refreshable titles on app open/sync) | Cancel when summary disabled or quiet hours block | Falls back silently if count stale while app closed | **Later (Phase 6.2)** |
| **Missed-task follow-up reminders** | End-of-day catch-up nudge | Unfinished `today` tasks | Late afternoon/evening check while app active or WorkManager | Requires background DB inspection right before firing (`WorkManager` / `Exact` trigger) | Cancel if tasks already completed/skipped | Skipped if WorkManager deferred by Doze | **Later (Phase 6.2)** |
| **Snooze / Action buttons (`Complete` / `Start`)** | 1-tap action from shade | Notification action intents + payload | User taps action button | Background isolate or `MainActivity` handler | Dismiss notification on action | Fall back to opening `/today` | **Later (Phase 6.2)** |
| **In-App Full-Screen Alarm Engine (`T-031`)** | Wake-up alarm ring UI + audio | `fullScreenIntent`, `USE_EXACT_ALARM`, alarm mode flag | Alarm-mode items | Dedicated native alarm service + Activity | Explicit dismiss/pause/archive | Fallback to high-priority notification | **Deferred (`T-031`)** |
| **Adaptive / AI smart reminder timing (`T-032`/`T-033`)** | Suggests better times | Activity history telemetry | Weekly analysis | Deterministic heuristics first (`T-032`), AI later (`T-033`) | N/A | N/A | **Deferred** |

### B. Clear Separation of Execution Stages (Reliability Boundaries)
1. **Notification Scheduling:** Registering future `PendingIntent`s with `AlarmManager` (via `flutter_local_notifications.zonedSchedule`). **Can be verified deterministically** in code & integration tests; fails if `SCHEDULE_EXACT_ALARM` is required-but-revoked (`PlatformException`) or pending-alarm quota is exceeded (Android caps per-app alarms around ~50–500 depending on OS/OEM — hence our bounded horizon & global cap!).
2. **Notification Delivery:** OS waking the receiver at/near the target instant. **Cannot be 100% guaranteed on Android**: Doze batches `inexactAllowWhileIdle`, OEM battery killers (Xiaomi MIUI, Samsung Sleeping Apps, Oppo/Vivo/OnePlus) kill alarms, and user **Force Stop (`FLAG_STOPPED`) cancels ALL pending alarms and blocks ALL broadcasts including `BOOT_COMPLETED`**.
3. **Notification Display:** OS posting the notification in the shade. **Cannot occur if `POST_NOTIFICATIONS` is denied, app notifications are blocked in OS Settings, the notification channel is muted/disabled by the user, or system DND suppresses it.**
4. **Notification Tap Handling:** Launching or resuming `MainActivity` via `launchMode="singleTop"` and dispatching payload via `onDidReceiveNotificationResponse` (foreground/background) or `getNotificationAppLaunchDetails()` (cold start). Must strictly validate payloads before passing to `GoRouter`.

---

## 5. Recommended Modular Architecture

Keep domain logic independent of Flutter UI and plugins (`Standards` §A & §B), keeping every file cohesive (`< 300` lines target; `< 400` lines hard threshold).

```
lib/features/notifications/
├── domain/
│   ├── entities/          # ScheduledNotificationSpec, NotificationPreferences, PermissionStatusSnapshot, ReminderPlanResult
│   ├── enums/             # NotificationKind, NotificationChannelType, NotificationPermissionState
│   ├── services/          # NotificationPlanner (pure deterministic calendar/quiet-hours/cap computation)
│   │                      # NotificationIdGenerator (collision-free 31-bit deterministic int IDs)
│   └── ports/             # HabitReminderPort, NotificationPlatformAdapter, NotificationScheduleStore
├── application/
│   ├── notification_reconciler.dart        # Diff-based idempotent planner <-> OS sync + stale cleanup
│   ├── notification_startup_coordinator.dart # Startup init, channel setup, cold-start launch intent
│   ├── notification_tap_handler.dart       # Strict payload validation -> GoRouter deep-link target
│   ├── resolution_reminder_adapter.dart    # Implements existing ResolutionReminderPort
│   └── habit_reminder_adapter.dart         # Implements HabitReminderPort
├── data/
│   ├── flutter_local_notifications_adapter.dart # Thin wrapper over FlutterLocalNotificationsPlugin
│   ├── timezone_mapper.dart                # Maps AppTimezoneService / tzdb tz.Location <-> TZDateTime
│   └── prefs_notification_schedule_store.dart   # Persists preferences + compact scheduled-ID index & fingerprint
└── presentation/
    ├── providers/notification_providers.dart    # Riverpod DI wiring & Settings state notifier
    └── widgets/profile_notifications_card.dart  # Profile UI controls (enable, quiet hours, permission banner)
```

### Component Breakdown

| Component | Layer | Responsibility | Inputs | Outputs | Dependencies | Error Handling & Testability |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Domain Models** (`ScheduledNotificationSpec`, `NotificationPreferences`) | Domain | Pure value objects for planned occurrences (`id`, `kind`, `sourceType`, `sourceId`, `localDate`, `triggerInstantUtc` or wall-clock `TZDateTime` fields, sanitized title/body, route payload) | Raw config / domain records | Immutable value objects | Pure Dart (`LocalDate`, enums) | 100% unit-testable, zero Flutter/IO |
| **`NotificationIdGenerator`** | Domain | Deterministic 31-bit positive `int` IDs (`1 .. 0x7FFFFFFF`) + collision verification | `(NotificationKind, sourceType, sourceId, LocalDate, slotIndex)` | `int` notification ID | Pure Dart (`FNV-1a` / stable hash + slot namespace or local map fallback) | Pure unit tests across 10k IDs for collisions & stability |
| **`NotificationPlanner`** | Domain | Pure rules engine computing desired `List<ScheduledNotificationSpec>` for `[today, today + horizon]` honoring `remindersEnabled`, `preferredTimeMinutes`, `reminderOffsetMinutes`, `reminderDaysMask`, `deadlineReminderDaysBefore`, `Pause` status, `today`'s already-completed/skipped `DailyTask` suppression, quiet hours, and global max pending cap (e.g. `<= 64` or `<= 128`) | Active Resolutions + Schedules + Habits + Today's `DailyTask` statuses + `NotificationPreferences` + `LocalDate today` + `tzName` | `List<ScheduledNotificationSpec>` sorted chronologically & capped | Domain entities + `TimezoneConverter` abstraction | **100% pure unit tests** (DST spring-forward/fall-back, quiet hours wrap, archived/paused exclusion, cap) |
| **`NotificationPlatformAdapter`** | Domain Port / Data (`FlutterLocalNotificationsAdapter`) | Isolates `flutter_local_notifications` + Android `POST_NOTIFICATIONS` / `canScheduleExactAlarms()` / channel creation / `zonedSchedule` / `cancel` / `pendingNotificationRequests` | `ScheduledNotificationSpec` / IDs / `NotificationDetails` | Scheduled / cancelled side effects, permission snapshot, tap stream | `flutter_local_notifications`, `timezone` | Mock/Fake adapter (`FakeNotificationPlatformAdapter`) enables 100% host integration tests |
| **`NotificationScheduleStore`** (`NotificationRepository` / `PrefsNotificationScheduleStore`) | Domain Port / Data | Reads/writes user notification preferences (`enabled`, `quietHours`) and compact reconciliation metadata (`activeIdsBySource`, `lastFingerprint`, `lastReconciledAt`) | Preferences & reconciled ID map | Persisted settings & tracked IDs | `AppPreferencesStore` (or dedicated wrapper over `SharedPreferences`) | In-memory fake for tests; JSON decode hardened against corruption |
| **`NotificationReconciler`** | Application | Serialized, single-flight diff-and-apply engine: computes desired specs, diffs against tracked + OS `pendingNotificationRequests()`, cancels stale/removed/orphaned IDs first, schedules missing/changed specs, updates store. Supports `reconcileAll()` and scoped `reconcileSource()` | Repositories + `DailyAccountabilityRepository` + `NotificationScheduleStore` + `NotificationPlanner` + `NotificationPlatformAdapter` | `ReconciliationResult` (scheduled, cancelled, failed count, permission state) | Ports only | Single-flight queue (like `TaskGenerationCoordinator`) prevents race conditions; **partial failures caught per notification** |
| **`ResolutionReminderAdapter`** & **`HabitReminderAdapter`** | Application | Implement `ResolutionReminderPort` and `HabitReminderPort`, delegating to `NotificationReconciler` after DB commits (never failing domain DB writes if OS scheduling fails!) | `Resolution`/`Schedule` / `Habit` / `resumeNudgeAtUtc` | `Future<void>` (swallows/records OS errors non-fatally) | `NotificationReconciler` | Unit & integration tests replacing `_NoopResolutionReminderPort` |
| **`NotificationStartupCoordinator`** | Application | Runs plugin initialization, creates Android channels, initializes `tzdb`, inspects cold-start `getNotificationAppLaunchDetails()`, subscribes to foreground tap stream, and triggers initial reconcile via `AppSyncController` | `main()` / `ResolutionAssistantApp` lifecycle | Initial route override or queued navigation + initialized engine | `NotificationPlatformAdapter`, `NotificationReconciler`, `NotificationTapHandler` | Integration tests for cold start & resume |
| **`NotificationTapHandler`** | Application / Presentation | Parses & strictly validates payload (`type`, `targetRoute`, optional `id` checked with `AppRoutes.isValidResolutionId`), verifies record still exists & non-deleted if needed, and navigates safely (falling back to `/today`) | Raw payload string | Safe `GoRouter.go(...)` target | `AppRoutes`, `ResolutionRepository` / `HabitRepository` | Unit + widget tests for malformed/tampered/missing-ID payloads |
| **`AppSyncController` Integration** | App Sync (`lib/app/sync/`) | After `AppTimezoneCoordinator` + `RolloverMissedTasks` + `TaskGenerationCoordinator.synchronizeWindow()` succeed on startup/resume, triggers `notificationReconciler.reconcileAll()` (especially on date/TZ change) | Startup / `onResume` | Synchronized tasks + synchronized notifications | Existing `AppSyncController` | Verified in `app_sync_controller_test.dart` |
| **`notification_providers.dart` & `ProfileNotificationsCard`** | Presentation | Riverpod `Notifier` exposing permission status, OS/exact-alarm diagnostics, enable toggle, quiet hours pickers, and "Open Settings" action | User input & OS status | Reconcile trigger & honest UI status | `AppPreferencesStore`, `NotificationReconciler` | Widget tests in `profile_screen_test.dart` |

> **Architectural note:** Notice how `NotificationPlanner` + `NotificationReconciler` eliminate the need for a separate heavy repository + datasource layer over SQLite in MVP; existing `ResolutionRepository`, `HabitRepository`, and `DailyAccountabilityRepository` remain the **single source of truth**.

---

## 6. Scheduling Strategy Comparison

| Approach | What It Reliably Does | What It Cannot Guarantee | Android Limitations | Battery & Exact-Alarm Implications | Reboot & Timezone Behavior | Maintenance & Test Complexity | Recommendation |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **`flutter_local_notifications` + `timezone` (`zonedSchedule`)** | Schedules `AlarmManager` intents mapped to IANA `tz.TZDateTime`; creates channels; requests `POST_NOTIFICATIONS` & `SCHEDULE_EXACT_ALARM`; reads launch payload; handles `BOOT_COMPLETED` via built-in `ScheduledNotificationBootReceiver` | Delivery under OEM force-kill or after user **Force Stop**; exact minute under `inexactAllowWhileIdle` during deep Doze | Requires `coreLibraryDesugaring` (`java.time`); `pendingRequests` per-app slot limits (~500 Android max, keep app `<= 64–128`); cannot evaluate DB right before firing | **Best battery/compliance balance** using `inexactAllowWhileIdle` by default (zero `SCHEDULE_EXACT_ALARM` dialog friction on Android 14+!) and optional `exactAllowWhileIdle` only if granted | Built-in boot receiver replays plugin's persisted schedules; **however**, DST/TZ changes while closed require full app-level re-computation using `tzdb` + `flutter_timezone` on next open (or optional native receiver) | **Low maintenance** (widely maintained Flutter plugin, single adapter interface, easy to mock in Dart tests) | **RECOMMENDED FOR MVP** |
| **Raw Android `AlarmManager` (Custom Kotlin Plugin)** | Direct `setExactAndAllowWhileIdle`, `setAlarmClock`, custom `BroadcastReceiver`, handling `TIMEZONE_CHANGED` / `DATE_CHANGED` in background | Still wiped by user **Force Stop**; requires `SCHEDULE_EXACT_ALARM` (Android 14+ denied by default) or `USE_EXACT_ALARM` (strict Play review) | High boilerplate for `PendingIntent` persistence, Android 12 `FLAG_IMMUTABLE`, Android 14 permission revocation broadcast (`ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED`), OEM testing | High battery/compliance scrutiny if using `setExactAndAllowWhileIdle` or `setAlarmClock` for gentle reminders | Can listen to `BOOT_COMPLETED` and `TIMEZONE_CHANGED` natively, **but** calling Dart/Drift from headless Kotlin still requires starting a headless FlutterEngine or native SQLite reads | **High maintenance** (custom Kotlin serialization, dual DB/prefs risk, Robolectric/Espresso needed) | **Deferred to `T-031` (In-App Full-Screen Alarm Engine)**; optional tiny Kotlin receiver later if closed-app TZ change becomes critical |
| **Android `WorkManager` (`workmanager` package)** | Survives reboot **and** runs periodic/deferred background tasks (`>= 15 min`) even if app process died | **Cannot fire at user-selected reminder times**; deferred arbitrarily during Doze & App Standby Buckets | Clamps periodic frequency to `>= 15 min`; spawns headless Flutter isolate with heavy cold-start memory/Drift lock risk if concurrent with foreground UI | Very battery-friendly (system-batched), no exact alarm permission needed | Auto-persisted across reboots via WorkManager's internal SQLite; useless for 07:30 AM timely reminders | Moderate-high (headless isolate `@pragma('vm:entry-point')`, `AppDatabase` multi-isolate SQLite contention risk) | **Do NOT use as primary scheduler**; optionally evaluate later *only* as daily reconciliation catch-up if needed |
| **Hybrid (`flutter_local_notifications` + optional native Kotlin receiver)** | Combines reliable UI notification plugin with a minimal Kotlin `BroadcastReceiver` only if closed-app `TIMEZONE_CHANGED` / `MY_PACKAGE_REPLACED` proves insufficient | Same OS force-stop limit | Adds Kotlin maintenance only if proven necessary | Same as plugin | Handles TZ/reboot proactively | Low-to-moderate if kept minimal | **Start pure `flutter_local_notifications`; add minimal Kotlin receiver only if Phase 6.x Android QA finds gap** |

### Exact Scheduling Mode Strategy (Android 12–15+)
- **Default Mode (`AndroidScheduleMode.inexactAllowWhileIdle`):** Requires **no** `SCHEDULE_EXACT_ALARM` or `USE_EXACT_ALARM` Play Store declaration! Fires in Doze maintenance/allow-while-idle windows (typically within a few minutes of target time), ideal for daily accountability reminders without intrusive special-access Settings redirects.
- **Optional Precision Mode (`AndroidScheduleMode.exactAllowWhileIdle`):** Only if `canScheduleExactAlarms()` is already `true` (or later explicitly opted into by the user in Settings for time-critical reminders/alarms `T-031`), catching `PlatformException` (`exact_alarms_not_permitted`) and falling back cleanly to `inexactAllowWhileIdle`. **Do NOT request `USE_EXACT_ALARM`** in MVP (Google Play restricts `USE_EXACT_ALARM` strictly to alarm clock & calendar apps).

---

## 7. Data & Persistence Design

### Persistent State Evaluation
**Is persistent notification state necessary for reliable reconciliation?**  
**Yes — minimal compact state (in `AppPreferencesStore` / `SharedPreferences`), NOT full notification history tables in Drift for MVP.** Why:
1. If a user pauses, archives, deletes, or edits a Resolution/Habit — or turns off quiet hours/notifications — `NotificationReconciler` must know **which exact `int` notification IDs belong to which `sourceId` (or orphaned schedule version)** so it can cancel stale pending alarms deterministically, even if the OS `pendingNotificationRequests()` metadata differs or schedule version IDs changed.
2. Storing a lightweight `app.notification_state` index (or compact `activeIds` + `lastFingerprint` + `lastReconciledTimezone` + `lastFailure`) allows fast O(1) idempotent no-op detection on app resume (`skip OS churn if fingerprint unchanged` unless date/TZ changed!).
3. **Database Schema Preservation:** No Drift schema migration (`schemaVersion => 4` preserved) is required for MVP. Notification schedule metadata is **device-local OS alarm state** and **must remain strictly separate from future Supabase sync** (`ownerId` entities sync source rules; each device reconciles its own local OS notifications independently).

### Classification of All 10 Proposed Data Items

| Data Item | Classification | Storage / Details | Notes |
| :--- | :--- | :--- | :--- |
| **Per-resolution / per-habit reminder configuration** | **1. Existing Reusable Data** | Drift `resolutions` (`deadlineReminderDaysBefore`), `resolution_schedules` (`remindersEnabled`, `preferredTimeMinutes`, `reminderDaysMask`, `reminderOffsetMinutes`), `habits` (`remindersEnabled`, `preferredTimeMinutes`, `reminderDaysMask`, `reminderOffsetMinutes`), `resolution_pause_history` (`resumeNudgeAt`) | Already persisted in Drift `v4`; fix `EditResolutionSheet` gap so `preferredTimeMinutes` & deadline lead days aren't lost on edit |
| **Notification preferences (global master toggle)** | **2. `SharedPreferences` / `AppPreferencesStore` candidate** | Future `app.notifications_enabled` (`bool`, default `true` or `false` per owner decision) | Device-local preference; decoupled from cloud sync |
| **Quiet hours (`enabled`, `startMinutes`, `endMinutes`)** | **2. `SharedPreferences` / `AppPreferencesStore` candidate** | Future `app.notification_quiet_hours` (compact JSON or 3 keys) | Device-local preference (`0..1439` validated) |
| **Stable notification identifiers** | **4. Runtime deterministic computation + 2. Tracked ID index (`SharedPreferences`)** | Deterministic 31-bit hash of `(kind, sourceType, sourceId, yyyymmdd, slotIndex)` **plus** tracked active ID list in prefs for guaranteed stale cleanup | Never expose raw UUIDs to Android UI; allows cancelling even if item deleted |
| **Schedule fingerprints** | **2. `SharedPreferences` / `AppPreferencesStore` candidate** | Hash of `(planner inputs: sorted active specs + timezone + today + prefs)` stored in compact local state JSON | Enables fast idempotent skip when resuming on same day/timezone with no mutations |
| **Last successful reconciliation timestamp & timezone** | **2. `SharedPreferences` / `AppPreferencesStore` candidate** | Part of compact local `app.notification_reconcile_meta` JSON | Helps detect midnight crossings, stale schedules, and diagnostic health in Profile UI |
| **Pending schedule state** | **4. Runtime-only + OS query (`pendingNotificationRequests`)** | Queried from `FlutterLocalNotificationsPlugin.pendingNotificationRequests()` and compared against `NotificationPlanner` output + tracked ID list | Avoids duplicating Drift `DailyTasks` in a second DB table |
| **Scheduling failure state** | **4. Runtime-only (`Riverpod` state) + 2. Optional last-error code in `reconcile_meta`** | Sanitized error category (`permission_denied`, `exact_alarm_restricted`, `scheduler_error`) — zero PII | Surfaced honestly in Profile Settings banner with Retry button |
| **Notification history** | **5. Deferred feature** | Do not store in MVP | Avoid bloat & Drift migration |
| **User interaction history** | **5. Deferred feature** | Do not store in MVP | Existing `ActivityLog` already tracks actual task actions |

*(Reminder: Zero new keys or tables are created in Phase 6.0.)*

---

## 8. User Experience & Permission Strategy

*(All UX recommendations below are marked **[RECOMMENDATION — REQUIRES OWNER APPROVAL]**; existing Batch 7 onboarding remains completely untouched.)*

### Recommended Placement in Existing 5-Tab Architecture
- **Primary Notification Controls (`Profile` Tab — `ProfileScreen`):** Add a dedicated `ProfileNotificationsCard` between Appearance and Timezone cards displaying:
  - Master **"Reminders"** switch (`On` / `Off`).
  - Honest OS status badge (`Allowed`, `Blocked in Android Settings`, or `Inexact Mode Active`).
  - **Quiet Hours** toggle + Start/End time pickers (e.g., `22:00 – 07:00`).
  - Deep-link button **"Open Notification Settings"** when OS permission or channel is disabled.
- **Contextual Inline Prompt (`Goals` Tab — `WizardRemindersStep` / `EditResolutionSheet` / `HabitFormSheet`):**
  - Only when the user actively enables `"Enable schedule reminders"` or `"Local Reminder"` on a Resolution or Habit **for the first time** (and `POST_NOTIFICATIONS` is not yet granted), explain in a calm glass sheet/dialog *why* notifications help daily consistency, then invoke `requestNotificationsPermission()`.
- **Onboarding Preservation:** Existing Batch 7 `OnboardingTimezoneNotificationsStep` stays untouched until/unless owner explicitly approves revisiting onboarding copy in a future release.

### 11 Permission & State UX Flows

1. **First notification permission request:** Triggered contextually when user turns on first reminder or enables Notifications in `Profile` (never cold-ambushed on launch). Show brief rationale → OS `POST_NOTIFICATIONS` prompt → if granted, run `reconcileAll()`.
2. **Permission denied (first time / retryable):** Show inline warning badge (`"Notifications blocked — reminders saved in your plan but won't appear"`) + **"Allow Notifications"** retry action. Never block saving a Resolution or Habit.
3. **Permission permanently denied (Android 13+ after 2 denials / "Don't ask again"):** Detect via `areNotificationsEnabled()` returning `false` after request (or checking rationale state); replace retry with **"Open App Settings"** button routing to Android app notification settings.
4. **Notifications disabled in app settings:** Immediately clear all scheduled OS notifications (`cancelAll()`), keep per-item DB flags untouched so re-enabling restores them cleanly, and show `"Paused globally in Profile"` subtitle in Goal/Habit forms.
5. **Android notification settings / channel disabled (`areNotificationsEnabled == false` or channel importance `none`):** Check OS status on `AppLifecycleListener.onResume`; surface honest warning banner in `Profile` with **"Open Android Settings"**. Reconcile can either skip scheduling or re-sync silently once re-enabled.
6. **Exact alarm access unavailable:** Default to `AndroidScheduleMode.inexactAllowWhileIdle` with zero blocking modal. In `Profile`, optionally note `"Battery-friendly timing (within a few minutes)"` rather than alarming the user with Android exact-alarm warnings unless `T-031` Alarm Mode is introduced.
7. **User changes reminder time:** Domain use case updates schedule/habit → `NotificationReconciler.reconcileSource(...)` cancels prior time's occurrences in `[today, today+H]` and schedules the new time cleanly.
8. **User changes timezone:** `AppSyncController.triggerResumeSync()` refreshes `AppTimezoneCoordinator` → detects timezone delta → triggers `NotificationReconciler.reconcileAll(force: true)` to cancel old-zone timestamps and re-schedule in the new `tz.local`.
9. **User archives or completes (or pauses / closes) a Resolution:** `ArchiveResolution` / `CompleteResolution` / `CloseNotAchieved` / `PauseResolution` already call `ResolutionReminderPort.cancelAllReminders(id)` → reconciler cancels all pending scheduled, deadline, and resume-nudge IDs for that Resolution.
10. **User archives (or pauses) a Habit:** `ArchiveHabit` / `PauseHabit` call new `HabitReminderPort.cancelAllReminders(id)` → reconciler immediately cancels all pending Habit notification IDs for that Habit; `ResumeHabit` / `UnarchiveHabit` call `rescheduleRemindersForHabit(...)`.
11. **User skips or completes a daily task (`TodayScreen`):** `TodayTaskActionController` / `TaskTransitionExecutor` (or reactive post-action hook in app sync layer) notifies `NotificationReconciler.cancelOccurrenceForTask(sourceType, sourceId, localDate)` so **today's** pending reminder for that already-completed/skipped task is suppressed without touching tomorrow's occurrences. (Undoing back to `not_started` before the scheduled time re-schedules today's reminder if still in the future!)

---

## 9. Security, Privacy & Abuse Prevention

1. **Lock-Screen Privacy & Content Minimization (`Standards` §E, §G):**
   - **NEVER** include `resolution.motivation`, `resolution.description`, `pause.reason`, `closureReason`, numeric financial/health `targetValue` / `dailyQuantity`, or internal UUIDs in notification titles, bodies, or logs.
   - Default notification body should be concise and non-revealing, e.g., Title: truncated sanitized task/resolution title (or generic `"Daily Check-in"` if user enables future `"Hide details on lock screen"` option — recommended `[OWNER DECISION]`), Body: generic prompt (`"Scheduled for today"` / `"Approaching target date"`).
   - Set `AndroidNotificationDetails.visibility = NotificationVisibility.private` (hides sensitive details on secure lock screens while showing generic app placeholder).
2. **Deep-Link & Payload Validation (`T-045`):**
   - Payload format: strict compact JSON (`{"v":1,"kind":"schedule","route":"/resolutions/<id>"}` or `{"v":1,"kind":"today","route":"/today"}`), strictly capped in length (`<= 256` bytes), containing **only** routing intent — never raw SQL, URLs, or personal text.
   - `NotificationTapHandler` validates:
     - JSON object structure & version `v == 1`.
     - Explicit route allow-list (`/today` or `/resolutions/:id` where `AppRoutes.isValidResolutionId(id)` matches `^[A-Za-z0-9_-]{1,64}$`).
     - Rejects arbitrary schemes (`http://`, `file://`), path traversal (`..`), and query injection; falls back silently to `/today` (`GoRouter`).
     - If target Resolution is missing, deleted, or archived on tap, navigates safely to `/today` (or `/resolutions` list) without throwing unhandled errors.
3. **ID Collision & Manipulation Protection:**
   - Namespace IDs with explicit `kind` (`0`=schedule, `1`=deadline, `2`=resumeNudge, `3`=summary) and deterministic 31-bit hash + tracked `(id -> key)` collision guard inside `NotificationReconciler`. On hash collision during planning, deterministic linear probing resolves collision within the active horizon while still staying deterministic across runs over the sorted plan.
4. **Notification Spam Prevention & Caps:**
   - **Global Pending Cap:** Strictly cap planned OS notifications at **`<= 48` (or `<= 64`)** total across the horizon (earliest chronological occurrences first, prioritized by Resolution `ResolutionPriority` then chronological trigger time), safely below Android's per-app `AlarmManager` limits (`500` on recent Android; lower on some OEMs).
   - **Per-Source / Per-Day Cap:** Maximum 1 reminder per source per local day (plus deadline lead if configured); no rapid-fire retry loops (`minCooldown` between failures / single-flight lock).
5. **Corrupted Database / Missing Record Safety:**
   - If DB read throws or returns missing records during tap/reconcile, catch via `AppErrorMapper`, cancel stale pending IDs if source confirmed absent, never crash app startup, and never log titles, motivations, or DB rows.

---

## 10. Android-Specific Limitations (Honest Boundaries)

1. **Android 13+ (`API 33+`) `POST_NOTIFICATIONS`:** Notifications are silently dropped by the OS unless runtime permission is granted.
2. **Android 12+ / 14+ (`API 31`/`34+`) Exact Alarms:** `SCHEDULE_EXACT_ALARM` is **denied by default on fresh Android 14+ installs** for non-clock/non-calendar apps; scheduling exact without checking `AlarmManager.canScheduleExactAlarms()` throws `SecurityException`, and revoking the permission in OS Settings **immediately deletes all scheduled exact alarms** (without sending a revocation broadcast!). Defaulting MVP to `AndroidScheduleMode.inexactAllowWhileIdle` eliminates this failure mode while accepting ~1–15 min OS batching jitter in Doze.
3. **Doze Mode & App Standby Buckets:** In deep Doze, even `allowWhileIdle` alarms are rate-limited per app (roughly ~9–15 minutes apart), and `WorkManager` tasks defer until maintenance windows.
4. **OEM Aggressive Battery Management:** Xiaomi (MIUI/HyperOS), Samsung (Deep Sleeping Apps), Oppo/Realme (ColorOS), Vivo, OnePlus, and Huawei frequently kill background receivers and require manual user whitelisting; no app code can bypass OS OEM restrictions cleanly without violating Play Store guidelines.
5. **App Force-Stop (`FLAG_STOPPED`):** When a user taps **Force Stop** in Android Settings, Android clears **all** `AlarmManager` alarms and ignores **all** manifest broadcasts (including `BOOT_COMPLETED`, `MY_PACKAGE_REPLACED`, and `TIMEZONE_CHANGED`) until the user manually opens the app again.
6. **Reboot & Package Replacement:** Android drops all `AlarmManager` alarms on reboot; `RECEIVE_BOOT_COMPLETED` + `ScheduledNotificationBootReceiver` restore previously registered plugin alarms, **unless** the app was force-stopped. Direct Boot (`LOCKED_BOOT_COMPLETED`) is NOT recommended because Drift DB & `SharedPreferences` are in Credential-Encrypted storage (unavailable until first unlock).
7. **Daylight Saving Time (DST) & Timezone Shifts:** Scheduling `zonedSchedule` against `tz.Location` handles scheduled DST transitions **for the zone active when scheduled**, *provided* `flutter_timezone` resolves a valid IANA zone and `tz` database is initialized. If the user travels across timezones *without* opening the app, old-zone `AlarmManager` epoch triggers remain until next reconcile (or optional native `TIMEZONE_CHANGED` receiver).
8. **Core Library Desugaring & Gradle Impact:** Future implementation must enable `isCoreLibraryDesugaringEnabled = true` and `desugar_jdk_libs` in `android/app/build.gradle.kts` (`UNVERIFIED` build impact until Android Gradle build is actually run).

---

## 11. Reliability & Failure Scenarios Matrix

| Failure Scenario | Detection | User Impact | Recovery Strategy | User Intervention Required? |
| :--- | :--- | :--- | :--- | :--- |
| **Permission denied (`POST_NOTIFICATIONS`)** | `areNotificationsEnabled() == false` or `requestNotificationsPermission() == false` | Notifications saved in DB/preferences will not appear | Persist user intent; skip OS scheduling noise; show honest status banner in Profile | **Yes** (grant in retry dialog or OS Settings) |
| **Scheduling API failure (`PlatformException`)** | Try/catch around `adapter.zonedSchedule(...)` per occurrence | Individual occurrence skipped; other items still schedule | Isolate per-item errors inside `NotificationReconciler`; record non-PII status; retry on next startup/resume/edit | **No** (unless permission/OS limit issue) |
| **Invalid / `'UTC'` fallback timezone** | `SystemAppClock.isUsingFallbackTimezone == true` or `tz.getLocation` throws | Times may drift from wall-clock if OS zone lookup failed | Catch invalid `tz.Location`, fall back cleanly to `tz.UTC` matching `SystemAppClock.todayLocal()`, mark Profile warning badge, re-sync when valid IANA resolves on resume | **Rarely** (only if device TZ broken) |
| **Database unavailable during reconcile** | Catch repository/SQLite error in `AppSyncController` / reconciler | Reconciliation skipped; existing OS alarms left untouched | Never wipe existing OS alarms blindly on DB read error! Report via `AppErrorMapper` (`AppSyncState`) and retry on next sync | **No** (tap Retry or reopen) |
| **App killed mid-reconciliation** | Partial tracked state vs OS `pendingNotificationRequests()` | Some stale or missing notifications until next open | Make scheduling **idempotent** (`cancel obsolete -> schedule target`); single-flight lock + next startup `reconcileAll()` self-heals completely | **No** |
| **Device reboot** | `BOOT_COMPLETED` (if not force-stopped) + next app open | OS drops `AlarmManager` alarms during shutdown | Plugin `ScheduledNotificationBootReceiver` restores registered plugin alarms; next app open reconciles fresh `14`-day horizon | **No** (unless previously force-stopped) |
| **Timezone changed** | `AppTimezoneCoordinator.refresh()` returns changed zone or `lastReconciledTimezone != currentTz` | Pending alarms still point to old timezone instants | `AppSyncController` detects TZ change → forces full `NotificationReconciler.reconcileAll()` | **No** (when app reopened; immediate only if optional native `TIMEZONE_CHANGED` receiver added) |
| **Duplicate scheduled IDs** | Hash collision check inside `NotificationPlanner` / `NotificationIdGenerator` | Two sources could overwrite each other | Sort items deterministically and resolve collisions via deterministic open-addressing probe within active set + namespace IDs by kind | **No** |
| **Stale notification (after edit/archive/complete)** | `pendingIds` minus `plannedIds` diff in `NotificationReconciler` | Phantom reminder for inactive/done goal | Immediate targeted cancel on lifecycle hook **plus** startup diff cleanup against `pendingNotificationRequests()` | **No** |
| **Notification tapped for deleted/missing record** | `NotificationTapHandler` queries repo (or route redirect checks ID) | Would open empty detail error screen | Catch missing/archived target; route cleanly to `/today` (or `/resolutions`) with safe message | **No** |
| **User disables Android notifications in OS** | `areNotificationsEnabled() == false` on `onResume` | Reminders suppressed silently by OS | Show non-intrusive warning badge in `ProfileScreen` with **"Open Settings"** button | **Yes** (re-enable in Android Settings) |
| **Exact alarm access revoked** | `PlatformException` (`exact_alarms_not_permitted`) or `canScheduleExactAlarms() == false` | OS drops pending exact alarms | Automatic fallback to `AndroidScheduleMode.inexactAllowWhileIdle` and full re-schedule on next reconcile | **No** (unless user explicitly wants Exact mode) |
| **Partial scheduling success (quota/error mid-batch)** | Per-spec try/catch collects `succeededIds` & `failedCount` | Subset of future days scheduled | Persist only actually succeeded IDs in store; never treat failed item as cleanly scheduled; retry on next resume | **No** |

---

## 12. Comprehensive Testing Matrix

| Layer | Test Scope | Specific Scenarios | Runs Where? |
| :--- | :--- | :--- | :--- |
| **Unit Tests** (`test/features/notifications/domain/`) | Pure Dart planning & IDs | 1. Stable 31-bit IDs & zero collisions across Resolutions/Habits/Deadlines/14 days<br>2. Quiet hours blocking (normal e.g. `13:00–15:00` & overnight `22:00–07:00`)<br>3. `TimezoneMapper`: DST spring-forward (non-existent `02:30`!), DST fall-back (ambiguous hour), `'UTC'` fallback<br>4. Lifecycle exclusion (`paused`, `archived`, `completed`, `not_achieved`, `draft`)<br>5. Today task suppression (completed/skipped `today` omitted; `undo` restores if time > now)<br>6. Deadline lead reminders (`endDate - daysBefore`) & Pause `resumeNudge`<br>7. Global cap (`<= 64`) priority & chronological ordering<br>8. Payload parser rejecting malformed JSON, bad IDs, external URLs | **Automated `flutter test` (Host)** |
| **Application & Integration Tests** (`test/features/notifications/application/` & `test/app/`) | Drift in-memory DB + `FakeNotificationPlatformAdapter` + Riverpod | 1. DB mutations (`Create`, `Edit` time/schedule, `Pause`, `Resume`, `ExtendDeadline`, `Complete`, `Archive`) reschedule/cancel accurately<br>2. Habit lifecycle (`saveHabit`, `PauseHabit`, `ArchiveHabit`, `ResumeHabit`, `UnarchiveHabit`) cancels/restores notifications<br>3. Startup & resume (`AppSyncController`): TZ change triggers full reconcile; same-day unchanged resume no-ops via fingerprint<br>4. Stale cleanup: orphan IDs in OS fake adapter removed after app restart<br>5. Partial OS scheduling failures never break DB transactions & recover on retry<br>6. Permission state transitions (`denied` -> `granted`, app global switch `off` -> `on`)<br>7. Tap routing (`NotificationTapHandler` -> `GoRouter` to `/today` or `/resolutions/:id`, missing record fallback) | **Automated `flutter test` (Host)** |
| **Widget Tests** (`test/features/profile/`, `test/features/resolutions/`, `test/features/habits/`) | UI & Accessibility | 1. `ProfileNotificationsCard`: toggle, quiet-hours picker, denied permission banner, Settings action<br>2. `EditResolutionSheet`: editing schedule preserves `preferredTimeMinutes` and `deadlineReminderDaysBefore`<br>3. Contextual permission prompt trigger when enabling reminders | **Automated `flutter test` (Host)** |
| **Android Device / Emulator Verification (`UNVERIFIED` until hardware/AVD attached)** | Real Android Runtime & OS (`integration_test` / manual QA) | 1. Gradle release/debug build with `coreLibraryDesugaring`<br>2. Android 13+ runtime `POST_NOTIFICATIONS` allow / deny once / permanent deny → Settings return<br>3. Channel importance & lock-screen `NotificationVisibility.private` check<br>4. `inexactAllowWhileIdle` delivery in Doze (`adb shell dumpsys deviceidle`)<br>5. Device reboot (`adb reboot`) alarm survival via `ScheduledNotificationBootReceiver`<br>6. Force-stop (`adb shell am force-stop`) clears alarms and recovers on manual relaunch<br>7. Device timezone change via Android Settings + cold-start & warm-start notification tap deep-linking | **Physical Android Device / Android Emulator ONLY** |

---

## 13. Proposed Implementation Phases & Batches (Not Yet Approved)

**Recommended Smallest Safe MVP (Batches 6.1 – 6.4 + Mandatory 6.5):**

| Batch | Objective | Scope | Likely Files Affected | Dependencies | DB/Schema | Tests | Acceptance Criteria | Risks | Owner Approval Needed? |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Phase 6.1: Foundation, Android Config & Platform Adapter** | Add plugin dependencies, Gradle desugaring, manifest permissions/receivers, channels, and mockable adapter | Add `flutter_local_notifications` & `timezone`; enable `coreLibraryDesugaring` in `build.gradle.kts`; declare `POST_NOTIFICATIONS` + `RECEIVE_BOOT_COMPLETED` + plugin receivers; implement `NotificationPlatformAdapter`, `FlutterLocalNotificationsAdapter`, `TimezoneMapper`, `PrefsNotificationScheduleStore` | `pubspec.yaml`, `android/app/build.gradle.kts`, `AndroidManifest.xml`, `lib/features/notifications/data/*`, `domain/ports/*`, `core/preferences/app_preferences.dart` | None | **None** (`v4` kept) | Adapter unit tests + Android build check (`UNVERIFIED` until AVD/JDK check) | `flutter test` passes; adapter mockable; no runtime side effects without planner | Gradle desugaring / `compileSdk` mismatch | **Yes** (approve deps, manifest permissions, new pref keys) |
| **Phase 6.2: Deterministic Planner, Stable IDs & Reconciler** | Build pure schedule/quiet-hours planner, 31-bit IDs, diff reconciler & privacy-safe payloads | Implement `NotificationPlanner`, `NotificationIdGenerator`, `NotificationReconciler`, `NotificationStartupCoordinator`, `NotificationTapHandler`; unit tests for DST/quiet hours/caps/payload validation | `lib/features/notifications/domain/*`, `lib/features/notifications/application/notification_*` | Phase 6.1 | **None** | Pure unit & reconciler fake-adapter tests (`>= 20` cases) | Deterministic idempotent plans; zero PII in payloads; single-flight reconcile | DST edge cases & hash collision bounds | **Yes** (approve quiet-hours & lock-screen behavior Decisions #3, #4) |
| **Phase 6.3: Lifecycle, Sync & Edit Gap Remediation** | Wire real adapters into Resolutions, Habits, `Today` actions & `AppSyncController` | Implement `ResolutionReminderAdapter` (replacing `_NoopResolutionReminderPort`), `HabitReminderPort` + `HabitReminderAdapter`, wire `Pause/Resume/Archive/UnarchiveHabit` + `HabitActionController` + `TodayTaskActionController` + `AppSyncController`; fix `EditResolutionSheet` preserving `preferredTimeMinutes` & `deadlineReminderDaysBefore` | `resolution_providers.dart`, `habit_lifecycle_providers.dart`, `habit_*` usecases, `app_sync_controller.dart`, `edit_resolution_sheet.dart`, `main.dart`, `app.dart` | Phase 6.2 | **None** | Integration tests covering full lifecycle + TZ resume + Task completion suppression | Pausing/archiving/completing any Resolution or Habit cancels OS alerts cleanly; OS errors never roll back DB writes | Re-entrancy or lock ordering between `TaskGenerationCoordinator` & `NotificationReconciler` | **Yes** (approve `EditResolutionSheet` fix & Habit port addition) |
| **Phase 6.4: Permission UX, Profile Controls & Contextual Prompts** | Surface honest settings & contextual Android 13+ permission prompts | Add `ProfileNotificationsCard` (`ProfileScreen`), contextual permission dialog on Goals/Habit reminder toggles, OS-disabled warning banner & Settings intent | `lib/features/profile/*`, `lib/features/notifications/presentation/*`, `wizard_review_steps.dart`, `habit_form_sheet.dart` | Phase 6.3 | **None** | Widget tests for Profile controls, permission states, quiet-hours pickers | Zero permission ambush on cold launch; honest error/disabled states | OEM Settings intents variance | **Yes** (approve UI placement & defaults) |
| **Phase 6.5: Android Device & Reboot Validation** | End-to-end verification on real Android device / emulator | Run `integration_test` & manual QA matrix (API 33+, Doze, reboot, force-stop, TZ change, cold/warm notification taps, TalkBack) | `integration_test/` (new), physical Android/AVD | Phase 6.4 | **None** | Real Android device / AVD test execution | Every Android matrix scenario passes & recorded with evidence | Needs provisioned AVD/device (`T-056`) | **Yes** (hardware/emulator availability) |
| **Future Phase 6.6+ (Post-MVP)** | Daily summary digest, missed-task follow-ups, actions, & In-App Alarm Engine (`T-031`) | Separate scoped batches after MVP ships cleanly | TBD | Phase 6.5 | Possible Drift table if `T-031` alarm state requires it | Separate QA | Separate acceptance | Play Store `USE_EXACT_ALARM` / battery policy | Deferred |

---

## 14. Open Product Decisions Requiring Owner Approval

1. **Decision #1 — Scheduling Mode Default (`inexactAllowWhileIdle` vs `exactAllowWhileIdle`):** Recommend defaulting MVP to **`inexactAllowWhileIdle`** (zero `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` Play Store policy risk; saves battery), reserving `SCHEDULE_EXACT_ALARM` / `AlarmManager` for future Phase `T-031` Alarm Engine.
2. **Decision #2 — Global Notification Opt-In Default & Quiet Hours Default:** Confirm whether global notifications toggle starts `Enabled` (notifications only fire once user toggles on per-Resolution/per-Habit reminders) and whether Quiet Hours default to `Off` or e.g. `22:00 – 07:00` until configured.
3. **Decision #3 — Lock-Screen Title Privacy:** Confirm whether notifications show sanitized short Resolution/Habit titles on unlocked notifications with `NotificationVisibility.private` on lock screen, vs an explicit `"Hide goal titles in notifications"` privacy toggle in `Profile`.
4. **Decision #4 — Quiet Hours Conflict Policy:** Confirm whether an occurrence scheduled during quiet hours should be **Suppressed (skipped for that day)** or **Deferred to quiet-hours end time** (e.g., `07:00`). Suppression is simpler and avoids morning bursts; deferral ensures delivery after quiet hours.
5. **Decision #5 — `EditResolutionSheet` & Pause Resume Nudge Scope:** Approve fixing `EditResolutionSheet` to preserve/edit `preferredTimeMinutes` & `deadlineReminderDaysBefore` in Phase 6.3, and decide whether Pause Resume Nudge UI dialog is included in MVP or deferred to `6.6`.
6. **Decision #6 — Daily Summary Digest & Missed-Task Follow-ups:** Confirm keeping both **out of MVP (`Phase 6.6+`)** to ensure smallest safe MVP launch.
7. **Decision #7 — Exact `AppPreferencesStore` Keys & Profile UI Placement:** Approve adding bounded local preference keys (e.g., `app.notifications_enabled`, `app.notification_quiet_hours`, `app.notification_reconcile_meta`) and placing controls in `ProfileScreen`.

---

## 15. Risks & Unresolved Questions

- **Unresolved Technical Environment (`UNVERIFIED`):** Exact resolved `compileSdk`/`minSdk`/`targetSdk` integers in Gradle on this machine and `flutter_local_notifications` + `coreLibraryDesugaring` Android build compatibility remain `UNVERIFIED` until Phase 6.1 builds on an Android toolchain with an Android emulator/device (`T-056`).
- **Habit Lock Ordering Risk:** `HabitActionController.saveHabit` and `Pause/Archive/Resume/UnarchiveHabit` execute inside `TaskGenerationCoordinator.runSerialized -> DB transaction`. All `NotificationReconciler` OS calls must run **strictly after** the Drift transaction commits and inside non-fatal `try/catch` blocks so OS plugin failures never roll back user data (`Standards` §D & §H).
- **Closed-App Timezone/Date Change Gap:** If the user changes device timezone and never opens the app, `flutter_local_notifications` alone will not rewrite pending `AlarmManager` epochs until next launch/resume (unless a tiny Kotlin `BroadcastReceiver` or WorkManager periodic check is later approved).
- **Preference Corruption Handling:** Compact JSON state in `SharedPreferences` must defensively fall back to empty state and force a clean reconcile if malformed.

---

## 16. Official Documentation References (Accessed 2026-12-05)

1. **`flutter_local_notifications` package (`pub.dev`)** — `zonedSchedule`, `AndroidScheduleMode` (`inexactAllowWhileIdle`, `exactAllowWhileIdle`), `AndroidNotificationChannel`, `getNotificationAppLaunchDetails`, `ScheduledNotificationBootReceiver`, and Gradle `coreLibraryDesugaring`:  
   https://pub.dev/packages/flutter_local_notifications *(Accessed 2026-12-05)*
2. **`timezone` package (`pub.dev`)** — IANA `tz.TZDateTime` and `tz.Location` initialization:  
   https://pub.dev/packages/timezone *(Accessed 2026-12-05)*
3. **Android Developers — Notifications runtime permission (`POST_NOTIFICATIONS` on Android 13+):**  
   https://developer.android.com/develop/ui/views/notifications/notification-permission *(Accessed 2026-12-05)*
4. **Android Developers — Schedule alarms (`AlarmManager`, `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `canScheduleExactAlarms()`, `ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED`, Doze rate limits):**  
   https://developer.android.com/develop/background-work/services/alarms/schedule *(Accessed 2026-12-05)*
5. **Android Developers — Optimize for Doze and App Standby:**  
   https://developer.android.com/training/monitoring-device-state/doze-standby *(Accessed 2026-12-05)*
6. **Android Developers — Background work overview / `WorkManager` vs `AlarmManager` & App Force-Stop (`FLAG_STOPPED`) behavior:**  
   https://developer.android.com/develop/background-work/background-tasks *(Accessed 2026-12-05)*  
   https://developer.android.com/reference/android/app/AlarmManager *(Accessed 2026-12-05)*
