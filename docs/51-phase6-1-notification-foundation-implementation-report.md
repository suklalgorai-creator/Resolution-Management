# Phase 6.1 — Notification Foundation & Platform Infrastructure Implementation Report

**Status:** COMPLETE WITH CONDITIONS (host verification passed `200/200` tests, `0` analyzer issues, `0` formatting diffs; physical Android device/emulator build & runtime execution remain `UNVERIFIED`)  
**Date:** 2026-12-05  
**Scope:** Foundational Notification Engine infrastructure only (`flutter_local_notifications`, `timezone`, Android manifest & desugaring, channels, permission service, `NotificationPreferences`, and startup initialization). Zero scheduling engine, lifecycle wiring, or Profile UI added.

---

## 1. Executive Summary

Phase 6.1 delivers the foundational local notification layer cleanly separated across Domain, Data, and Application layers under `lib/features/notifications/` and integrated safely with `AppPreferencesStore` and app startup (`ResolutionAssistantApp`). All owner-approved product defaults are enforced at both preference and OS-adapter levels: global notifications default to disabled (`false`), quiet hours default to `22:00–07:00` (`true`), lock-screen visibility strictly enforces `Private`, no permission prompt or reminder scheduling runs at startup, and future scheduling uses `AndroidScheduleMode.inexactAllowWhileIdle` with zero exact-alarm permissions.

---

## 2. Implemented Architecture

- **Domain (`lib/features/notifications/domain/`):**
  - `NotificationPreferences` & `NotificationLockScreenVisibility` (strictly `private`; validates `0..1439` minute bounds and sanitizes corrupted values).
  - `NotificationChannelSpec` & `AppNotificationChannels` (static MVP channel catalog).
  - `NotificationPlatformStatus`, `NotificationPermissionState`, & `NotificationScheduleCommand`.
  - `NotificationPlatformAdapter` (abstract mockable port isolating all plugin/OS calls).
- **Data (`lib/features/notifications/data/services/`):**
  - `NotificationTimezoneInitializer` (idempotent tzdb loading via `package:timezone`, `AppTimezoneService` resolution, `SystemAppClock` alignment, and explicit `isFallback` reporting).
  - `FlutterLocalNotificationsAdapter` (Android-first adapter with injectable `NotificationPluginClient`, explicit non-Android `unsupported` handling, and `inexactAllowWhileIdle` + `NotificationVisibility.private` enforcement).
  - `NotificationPermissionService` (check/request/OS-enabled status delegation).
- **Application (`lib/features/notifications/application/`):**
  - `NotificationInitializer` (single-flight idempotent coordinator running tzdb + plugin/channel initialization safely with retry on failure).
  - `notification_providers.dart` (Riverpod wiring: `notificationTimezoneInitializerProvider`, `notificationPlatformAdapterProvider`, `notificationPermissionServiceProvider`, `notificationInitStateProvider`, `notificationInitializerProvider`, `notificationPreferencesProvider`).

---

## 3. Dependency Versions & Compatibility

- Added in `pubspec.yaml`:
  - `flutter_local_notifications: 22.3.3` (requires Dart `^3.10.0`, Flutter `>=3.38.1`, Android `minSdkVersion 24`, `compileSdk 35+`, Java 17 + core library desugaring; chosen because `22.3.3` resolved cleanly against Flutter `3.41.5` / Dart `3.11.3` and existing packages with **zero upgrades** to existing dependencies, unlike `23.0.4`).
  - `timezone: 0.11.2` (IANA tzdb version `2026e` bundled cleanly with zero conflicts).
- Reused existing `flutter_timezone: ^5.1.1` and `shared_preferences: ^2.5.6`.
- Added zero `WorkManager`, exact-alarm, AI, or Supabase dependencies.

---

## 4. Platform Adapter Design

- `NotificationPlatformAdapter` shields Domain/Application layers from `flutter_local_notifications` and `timezone`.
- `FlutterLocalNotificationsAdapter` checks `!kIsWeb && defaultTargetPlatform == TargetPlatform.android` before touching plugin channels, explicitly returning `NotificationPlatformStatus.unsupported()` on desktop/web hosts.
- Startup calls `initialize()`, which configures `AndroidInitializationSettings('@mipmap/ic_launcher')`, creates MVP channels, and reads `areNotificationsEnabled()` **without** invoking `requestPermission()` or scheduling any notification.
- `MissingPluginException` and runtime exceptions are caught cleanly via non-PII error codes (`notification_plugin_unavailable`, `notification_init_rejected`, `notification_init_failed`) without exposing titles or DB IDs in logs.

---

## 5. Timezone Initialization

- `NotificationTimezoneInitializer` uses `timezone/data/latest_all.dart` (`tz_data.initializeTimeZones`) idempotently, resolves the local IANA zone via `AppTimezoneService` (`FlutterTimezoneService`), maps `tz.getLocation(...)` -> `tz.setLocalLocation(...)`, and updates `SystemAppClock`.
- Missing, blank, empty, or unknown identifiers safely map `tz.UTC` for runtime stability while preserving `isFallback = true` and recording `timezone_fallback_used` / `timezone_location_not_found`, ensuring fallback UTC is never disguised as a genuine device timezone.
- Uses single-flight `.whenComplete(...)` cleanup so synchronous or async DB-init failures cleanly recover on retry.

---

## 6. Android Configuration Changes

- **`android/app/build.gradle.kts`:**
  - Enabled `isCoreLibraryDesugaringEnabled = true` in `compileOptions` (preserving `JavaVersion.VERSION_17`).
  - Added `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")` matching `flutter_local_notifications` 22.3.3.
  - Preserved `flutter.minSdkVersion` (`24`), `flutter.compileSdkVersion` (`36`), `flutter.targetSdkVersion` (`36`), AGP `8.11.1`, Gradle `8.14`, Kotlin `2.2.20`, and debug signing config.
- **`android/app/src/main/AndroidManifest.xml`:**
  - Added `<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>`.
  - Did **not** duplicate `POST_NOTIFICATIONS` or `VIBRATE` (already merged via `flutter_local_notifications-22.3.3/android/src/main/AndroidManifest.xml`).
  - Registered `com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver` and `com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver` (`BOOT_COMPLETED`, `MY_PACKAGE_REPLACED`, `QUICKBOOT_POWERON`, `android:exported="false"`).
  - Zero `SCHEDULE_EXACT_ALARM`, zero `USE_EXACT_ALARM`, zero custom Kotlin code, and preserved `android:allowBackup="false"`.

---

## 7. Notification Channels

Created idempotently on Android initialization via `AppNotificationChannels.mvpChannels`:

| Channel ID | Display Name | Importance | Visibility | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `accountability_reminders` | Accountability Reminders | `defaultImportance` | `private` | Daily check-in prompts & pause resume nudges |
| `resolution_reminders` | Resolution Reminders | `defaultImportance` | `private` | Active resolution schedule & deadline lead reminders |
| `habit_reminders` | Habit Reminders | `defaultImportance` | `private` | Active habit schedule reminders |

---

## 8. Preferences & Approved Defaults

Extended `AppPreferencesStore`, `SharedPreferencesAppPreferencesStore`, and `InMemoryAppPreferencesStore` in `lib/core/preferences/app_preferences.dart` with:
- `app.notifications.enabled` → default `false`
- `app.notifications.quiet_hours_enabled` → default `true`
- `app.notifications.quiet_hours_start_minutes` → default `1320` (`22:00`)
- `app.notifications.quiet_hours_end_minutes` → default `420` (`07:00`)
- `app.notifications.lock_screen_visibility` → default `'private'` (enforces `NotificationLockScreenVisibility.private` even if tampered)

All reads sanitize corrupted types or out-of-range values back to defaults; writes validate `0..1439` via `DomainValidationException` and surface failed writes cleanly via `StateError`.

---

## 9. Startup Integration

- **Timing Model:** **Deferred microtask (eager non-blocking) + retryable on error.**
- `_ResolutionAssistantAppState.initState()` in `lib/app/app.dart` launches `unawaited(ref.read(notificationInitializerProvider).initializeIfNeeded())` in the same post-first-frame microtask as `AppSyncController.triggerStartupSync()`.
- Initialization never blocks `runApp()` or `/today`, never triggers permission dialogs, never schedules notifications, never writes to Drift, and exposes results via `notificationInitStateProvider`.

---

## 10. Test Coverage & Exact Verification Results

All checks ran sequentially after the final code/test edit:

| Check | Scope / Command | Exact Result |
| :--- | :--- | :--- |
| Formatting | `dart format --output=none --set-exit-if-changed .` | `Formatted 262 files (0 changed) in 3.08 seconds.` (exit `0`) |
| Static Analysis | `flutter analyze --no-pub` | `No issues found! (ran in 9.0s)` (exit `0`) |
| Focused Regression | `flutter test --timeout 30s --no-pub test/features/notifications/ test/core/preferences/ test/features/onboarding/` | `00:22 +33: All tests passed!` (exit `0`) |
| Full Suite | `flutter test --timeout 30s --no-pub` | `01:51 +200: All tests passed!` (exit `0`, 0 failures, 0 skipped assertions) |

Added test suites:
- `test/features/notifications/domain/notification_preferences_test.dart` (`183` lines)
- `test/features/notifications/data/flutter_local_notifications_adapter_test.dart` (`206` lines)
- `test/features/notifications/data/notification_timezone_initializer_test.dart` (`152` lines)
- `test/features/notifications/application/notification_initializer_test.dart` (`213` lines)

---

## 11. Files Created & Modified (Line-Count Audit)

| File | Action | Lines |
| :--- | :--- | :---: |
| `lib/features/notifications/domain/entities/notification_preferences.dart` | Created | 123 |
| `lib/features/notifications/domain/entities/notification_channel_spec.dart` | Created | 80 |
| `lib/features/notifications/domain/entities/notification_platform_status.dart` | Created | 107 |
| `lib/features/notifications/domain/ports/notification_platform_adapter.dart` | Created | 39 |
| `lib/features/notifications/data/services/notification_timezone_initializer.dart` | Created | 172 |
| `lib/features/notifications/data/services/flutter_local_notifications_adapter.dart` | Created | 362 |
| `lib/features/notifications/data/services/notification_permission_service.dart` | Created | 23 |
| `lib/features/notifications/application/notification_initializer.dart` | Created | 111 |
| `lib/features/notifications/application/notification_providers.dart` | Created | 82 |
| `lib/core/preferences/app_preferences.dart` | Modified | 323 |
| `lib/app/app.dart` | Modified | 65 |
| `pubspec.yaml` | Modified | 118 |
| `android/app/build.gradle.kts` | Modified | 49 |
| `android/app/src/main/AndroidManifest.xml` | Modified | 63 |
| `test/features/notifications/domain/notification_preferences_test.dart` | Created | 183 |
| `test/features/notifications/data/flutter_local_notifications_adapter_test.dart` | Created | 206 |
| `test/features/notifications/data/notification_timezone_initializer_test.dart` | Created | 152 |
| `test/features/notifications/application/notification_initializer_test.dart` | Created | 213 |
| `test/core/preferences/app_preferences_and_theme_test.dart` | Modified | 361 |
| `test/features/onboarding/presentation/providers/first_launch_gate_test.dart` | Modified | 341 |
| `test/features/onboarding/presentation/providers/onboarding_cleanup_test.dart` | Modified | 253 |
| `test/features/onboarding/presentation/providers/onboarding_restoration_test.dart` | Modified | 395 |

All created and modified files are strictly `< 400` lines.

---

## 12. Git Diff Summary

- **`lib/core/database/`:** Empty diff (`AppDatabase.schemaVersion => 4` unchanged; zero Drift migrations).
- **`android/`:** `+5` lines in `android/app/build.gradle.kts`, `+17` lines in `android/app/src/main/AndroidManifest.xml`.
- **`pubspec.yaml` / `pubspec.lock`:** Added `flutter_local_notifications: 22.3.3` (+ platform/transitive packages) and `timezone: 0.11.2`.
- **`lib/app/app.dart`:** `+4` lines triggering non-blocking microtask `initializeIfNeeded()`.
- *(Pre-existing uncommitted changes from Batches 1–7.3.2 on the working branch remain untouched.)*

---

## 13. Android Device / Emulator Verification Status

- **`UNVERIFIED`:** `flutter devices --no-version-check` detects `Windows`, `Chrome`, and `Edge` only; no physical Android device or AVD is attached on this host.
- Android Gradle compilation (`coreLibraryDesugaring`), runtime `POST_NOTIFICATIONS` behavior, channel creation on Android 8+, and `ScheduledNotificationBootReceiver` registration must be verified on a real Android device/AVD (`T-056` / Phase 6.5).

---

## 14. Remaining Limitations & Deferred Functionality

- **Deferred to Phase 6.2–6.5:** `NotificationPlanner`, `NotificationIdGenerator`, `NotificationReconciler`, `ResolutionReminderAdapter` / `HabitReminderPort`, lifecycle & `Today` task suppression hooks, `EditResolutionSheet` time-preservation fix, TZ-change/resume reconciliation, tap deep-link routing, and `ProfileNotificationsCard` + contextual permission prompt.
- **Deferred to Phase 6.6+:** Daily summary digest, missed-task follow-up reminders, notification action buttons/snooze, In-App Full-Screen Alarm Engine (`T-031`), AI timing, and Supabase sync.

---

## 15. Risks & Recommendations for Phase 6.2

1. Ensure `NotificationPlanner` implements **defer-once quiet-hours resolution** (`22:00–07:00`) cleanly without duplicate notifications across midnight transitions (`00:00`) or overlapping next-day occurrences.
2. Keep tracked active notification IDs + schedule fingerprints in compact `SharedPreferences` keys (`AppPreferencesStore`) independent of Drift `schemaVersion => 4` so orphaned OS notifications cancel cleanly after edits/archives/deletions.
3. Add R8 keep rules (`res/raw/keep.xml` retaining notification icon resources) alongside `T-047` before release shrinking is enabled.
