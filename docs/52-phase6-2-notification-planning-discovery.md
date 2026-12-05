# Phase 6.2 — Notification Planning & Reconciliation Discovery

**Status:** Discovery complete; implementation deliberately not started.
**Authorization:** Discovery only. Owner approval is required before changing
source, test, persistence, schema, manifest, dependency, or startup code.
**Date:** 2026-12-05

## 1. Scope and evidence reviewed

The following were read and checked against the current working tree:

- `docs/50-phase6-notification-engine-architecture-discovery.md`
- `docs/51-phase6-1-notification-foundation-implementation-report.md`
- `docs/43-master-project-task-register.md`
- Every file under `lib/features/notifications/`
- `lib/core/preferences/app_preferences.dart` and
  `test/core/preferences/app_preferences_and_theme_test.dart`
- Existing notification tests under `test/features/notifications/`
- `flutter_local_notifications` 22.3.3 source, Android implementation, and
  platform-interface types from the local pub cache

The working tree was already dirty before this discovery: 28 tracked files are
modified and 55 paths are untracked. Phase 6.1 files, `pubspec.yaml`/lockfile,
Android configuration, preferences, app startup, and notification tests are
part of that existing change set. This document is the only new file created by
this discovery.

## 2. Phase 6.1 verification

The current implementation still preserves the Phase 6.1 boundary:

- `NotificationInitializer` initializes timezone data, the notification
  adapter, and channels, but never requests permission or schedules a reminder
  (`lib/features/notifications/application/notification_initializer.dart:40-45,82-106`).
- The adapter uses `AndroidScheduleMode.inexactAllowWhileIdle` and private
  lock-screen visibility (`lib/features/notifications/data/services/flutter_local_notifications_adapter.dart:65-83,306-345`).
- `NotificationPreferences` defaults global notifications to `false`, quiet
  hours to enabled `22:00–07:00`, and visibility to `private`
  (`lib/features/notifications/domain/entities/notification_preferences.dart:22-35,63-70`).
- Permission requests are exposed only through the explicit permission service;
  startup does not call them (`lib/features/notifications/data/services/notification_permission_service.dart:1-23`).
- Startup invokes initialization asynchronously after the app is mounted and
  does not add scheduling (`lib/app/app.dart:27-37`).
- `AppDatabase.schemaVersion` remains `4` and there are no notification tables
  or migrations (`lib/core/database/app_database.dart:18,47-51`).
- Current preference keys are the five Phase 6.1 notification keys only:
  `app.notifications.enabled`, quiet-hours enabled/start/end, and lock-screen
  visibility (`lib/core/preferences/app_preferences.dart:49-57`).

Focused verification was run:

```text
flutter test --no-pub test/features/notifications/ test/core/preferences/ test/features/onboarding/
00:24 +33: All tests passed! (exit 0)
```

This is host-side verification only; no Android device or emulator was used.

## 3. Persistence investigation — STOP GATE

### 3.1 Answers to the required questions

| Question | Finding | Code/API evidence |
|---|---|---|
| Can pending schedules be retrieved after restart? | Yes, on supported platforms, the plugin exposes `pendingNotificationRequests()`. On Android 22.3.3, scheduled notification details are serialized in plugin-owned Android `SharedPreferences`; the boot receiver reloads and reschedules them. This is recovery of plugin state, not a delivery guarantee. | `flutter_local_notifications-22.3.3/lib/src/flutter_local_notifications_plugin.dart:665-666`; Android `FlutterLocalNotificationsPlugin.java:540-572,1629-1645`; `ScheduledNotificationBootReceiver.java:10-21`; package README Android setup. |
| What does a pending request expose? | Only `id`, nullable `title`, nullable `body`, and nullable `payload`. It does not expose the scheduled instant, IANA zone, schedule mode, channel, or a complete notification fingerprint. | `flutter_local_notifications_platform_interface-12.2.0/lib/src/types.dart:17-42`; plugin method-channel mapping at `flutter_local_notifications-22.3.3/lib/src/platform_flutter_local_notifications.dart:86-101`; Android mapping at `FlutterLocalNotificationsPlugin.java:1629-1645`. |
| Can pending requests identify obsolete schedules? | Not with the current adapter: it reduces requests to integer IDs only (`flutter_local_notifications_adapter.dart:91-95,358-360`). IDs alone cannot prove feature ownership, distinguish an unrelated feature, or identify a changed scheduled instant. With a Phase 6.2 adapter extension returning validated payload metadata, feature-owned requests can be identified safely. |
| Can desired state be reconstructed? | Yes. Existing Drift records and preferences contain the source data needed for planner inputs: Resolution schedule recurrence, selected days, preferred time, reminder flags/offsets, deadline lead days, timezone, and status; Habit recurrence, selected days, preferred time, reminder flags/offsets, timezone, and status; plus generated `DailyTask` date/slot/status snapshots. | `lib/core/database/tables/resolutions_table.dart:5-31`; `resolution_schedules_table.dart:7-24`; `habits_table.dart:5-31`; `lib/features/daily_accountability/domain/services/resolution_task_generator.dart:35-115`; `lib/core/preferences/app_preferences.dart:158-182`. |
| What if scheduling partially succeeds and reconciliation fails? | The OS/plugin can contain a mixed subset while the source of truth remains unchanged. The next reconciliation can reconstruct the same desired set. Per-item outcomes and a failed overall result are required; a failed read or write must never be reported as success. The plugin changelog also documents a short-lived pending-list visibility issue because Android cache persistence is asynchronous. | Adapter scheduling call at `flutter_local_notifications_adapter.dart:306-345`; plugin Android save path at `FlutterLocalNotificationsPlugin.java:580-633,844-855`; package `CHANGELOG.md` entries concerning pending-list persistence. |
| Can stale notifications be cancelled without a separate registry? | Yes, but only when the pending descriptor has a validated feature-owned marker. Unknown, malformed, or ownerless requests must be preserved. The current ID-only port cannot safely do this, so it must be widened before reconciliation. |
| Would persisted IDs/fingerprints create another source of truth? | Yes if treated as authoritative. A registry can become stale after OS cancellation, force-stop, reboot failure, app restore, or partial writes. It should not duplicate Drift/preferences as the desired-state source. |

### 3.2 Plugin limitations relevant to recovery

- `pendingNotificationRequests()` reports the plugin's saved future requests; it
  does not query a complete Android `AlarmManager` schedule with delivery time
  and channel metadata.
- Android boot recovery is provided by the plugin's persisted details and boot
  receiver, but force-stop, OEM background restrictions, denied notification
  permission, channel changes, and Doze can still prevent delivery.
- `zonedSchedule` validates that the requested time is in the future. A planner
  must explicitly handle a past deferred target before calling the adapter.
- The current wrapper hard-codes inexact scheduling and private visibility, which
  matches the approved product decisions and must remain unchanged.
- The current wrapper's `cancelAll()` is intentionally too broad for Phase 6.2
  reconciliation and must not be used by the reconciler.

## 4. Persistence strategy comparison

### A. Reconstruct desired state and reconcile against OS pending requests

**Restart recovery:** Rebuild desired occurrences from Drift and preferences;
read pending plugin requests after initialization; compare stable feature-owned
IDs and payload fingerprints.

**Partial failures:** Keep successful OS operations, return a failed/partial
result, and retry from reconstructed desired state. A pending retrieval failure
must fail closed: do not cancel unknown requests and do not claim a successful
reconciliation.

**Stale cancellation:** Safe when ownership is established by a validated
payload marker. Unknown or malformed payloads remain untouched.

**Consistency:** Drift and Phase 6.1 preferences remain the only desired-state
sources. OS pending requests are observed execution state. No new preference
keys, database columns, tables, migrations, or registry writes are required.

**Complexity:** Requires widening the platform port from `List<int>` to a
  pending-request descriptor and adding payload validation, but avoids a second
  durable state machine.

### B. Persist a compact notification registry

**Restart recovery:** The registry can describe intended IDs/fingerprints even
if the plugin query is unavailable.

**Partial failures:** The registry itself needs a transaction/order protocol
around OS calls. A crash between schedule, registry write, cancellation, or
registry cleanup creates another reconciliation problem.

**Stale cancellation:** A registry can identify IDs previously owned by the
  feature, but it cannot prove that the OS still owns them or that an ID was not
  reused after corruption/restore. It also cannot inspect an OS request created
  by an older app version unless migration rules are added.

**Consistency:** It duplicates desired information already derivable from Drift,
  schedule records, and preferences. It would require new `AppPreferencesStore`
  keys or a new store, neither of which is approved for this gate.

**Complexity:** More code, corruption/versioning cases, and tests. It does not
  solve the plugin's missing scheduled-time metadata by itself.

### C. Minimal hybrid

A hybrid could persist only a last-reconcile diagnostic or a compact ownership
index while still treating Drift plus OS pending requests as authoritative. It
would help telemetry, but not correctness: after a registry write failure or OS
restore it would still need the same safe pending-query path. It is therefore
not justified for Phase 6.2. A future diagnostic cache must not be introduced as
an authoritative registry without owner approval.

### Recommendation

**Recommend A: reconstruct desired state and reconcile against OS pending
requests, with one necessary adapter enhancement.** The adapter should expose a
small pending descriptor containing `id` and the opaque payload (optionally
title/body for test diagnostics), while the domain remains independent of the
plugin's `PendingNotificationRequest` type.

The payload should carry only a versioned ownership marker, stable logical
identity, delivery disposition, and a schedule fingerprint. It must not carry a
Resolution or Habit title, description, motivation, or other personal text.
The deterministic ID is an optimization and identity aid; payload ownership
validation is the safety boundary. No notification registry should be added to
`AppPreferencesStore` in Phase 6.2.

## 5. Proposed Phase 6.2 design

### NotificationPlanner

Pure Dart input:

- validated desired occurrences supplied by application orchestration;
- `NotificationPreferences`;
- current UTC instant, local calendar date, IANA timezone, and timezone
  location abstraction;
- selected weekdays, configured preferred minutes, source status, and task
  eligibility already projected into each desired occurrence.

Pure output:

- immutable planned occurrence containing logical key, stable ID, UTC delivery
  instant, IANA zone, channel, sanitized display copy, opaque payload, and a
  fingerprint;
- deterministic rejection/diagnostic for invalid, obsolete, duplicate, or past
  occurrences.

The planner should sort by delivery instant and logical key, deduplicate by
logical identity, reject minute values outside `0..1439`, and use `tz.TZDateTime`
with the initialized IANA database rather than host `DateTime` local behavior.
It should not import Flutter plugin classes.

### NotificationIdGenerator

Use a documented canonical identity tuple such as:

```text
engine-version | kind | source-type | source-id | local-date | slot-index | disposition
```

Hash the canonical UTF-8 representation with a stable algorithm (not Dart
`hashCode`) into the positive plugin-supported 31-bit range. Reserve a feature
namespace in the canonical input, validate generated IDs at the adapter
boundary, and detect duplicate IDs within one plan. A duplicate collision must
produce a validation failure rather than schedule two ambiguous occurrences.
Tests must include repeatability, delimiter-sensitive inputs, empty/long IDs,
near-boundary values, and a large collision-sensitive sample.

### NotificationReconciler

The application service should be serialized and idempotent:

1. If global notifications are disabled, discover and cancel only validated
   feature-owned pending requests; never call `cancelAll()`.
2. Otherwise, read pending descriptors. If the read fails, return a failed
   result without cancellation or scheduling.
3. Validate the ownership marker and payload schema. Preserve unknown or
   malformed requests.
4. Compare desired IDs plus fingerprints with owned pending requests. Leave
   unchanged matches untouched; schedule missing/changed plans; cancel owned
   stale plans.
5. Apply each operation independently, collect exact successes/failures, and
   return a non-success result when any requested operation fails.
6. On a later run, reconstruct from Drift/preferences and repeat the same diff.
   This recovers from restart, partial scheduling, partial cancellation, and
   plugin cache loss without durable notification metadata.

The platform port should remain the only place that knows about plugin request
types, channels, `tz.TZDateTime`, and Android details. The reconciler should
depend on the port and domain entities only.

### Quiet-hours defer-once policy

- Defaults remain enabled `22:00–07:00`; the interval is interpreted as
  `[start, end)` in the occurrence's IANA timezone.
- Midnight crossing is detected when `start > end`; a candidate at or after
  `22:00` belongs to that night's interval, and a candidate before `07:00`
  belongs to the interval that began on the previous local date.
- A conflicting occurrence produces one planned delivery at that interval's
  local end (`07:00` by default). The original logical key remains stable and
  the payload records `deferred_once`; the planner must not apply quiet-hours
  shifting again to the already-deferred delivery.
- The deferred delivery is computed from the original local occurrence and
  timezone rules on every run, so repeated reconciliation cannot push it from
  `07:00` to a later time.
- If the deterministic deferred instant is already in the past, the planner
  should return an explicit `expired_deferred_occurrence` diagnostic and not
  invoke the plugin with a past date. This is observable in the reconciliation
  result; it must not be silently discarded or repeatedly converted into a new
  notification.
- Spring-forward nonexistent local times and fall-back repeated times must be
  covered by timezone-aware tests and have one documented deterministic mapping
  through the selected `timezone` package behavior. A timezone change causes a
  new UTC fingerprint; the old owned request becomes stale and is replaced.

### Privacy-safe payload and display validation

Payload validation should accept only the versioned feature schema, stable IDs,
known kinds/dispositions, and a bounded fingerprint. It should reject malformed,
oversized, control-character, unknown-version, or unsupported-source payloads.
Titles and bodies should be generic, sanitized reminder copy; personal
resolution/habit descriptions must never be serialized. The adapter continues
to enforce `NotificationVisibility.private` and the private enum value remains
the only accepted lock-screen setting.

## 6. Failure recovery model

The source of truth is reconstructed desired state, not a notification registry.
A successful OS schedule followed by a Dart exception is recovered by the next
run because the same logical ID and payload are generated. A partial batch is
reported as partial failure; successful operations are not undone indiscriminately
and failed operations are retried. A pending-read failure is fail-closed because
safe ownership and stale cancellation cannot be established. Permission denial,
unsupported platform, malformed timezone, and plugin exceptions are returned as
diagnostic outcomes; they do not roll back Drift data or become a false success.

## 7. Test plan after approval

### Planner and timezone tests

- normal candidate scheduling and weekday filtering;
- invalid minutes, obsolete/past occurrences, duplicate logical keys;
- quiet-hours conflict, midnight crossing, exact boundary behavior;
- defer exactly once and repeated planning determinism;
- expired deferred delivery diagnostic;
- IANA timezone, spring-forward, fall-back, and timezone-change replacement;
- privacy-safe display/payload validation.

### ID tests

- repeatability across instances and process runs;
- different kinds, source types, source IDs, dates, slots, and dispositions;
- delimiter/collision-sensitive inputs and 31-bit boundary checks;
- duplicate detection within a planned batch.

### Reconciler and adapter-fake tests

- schedule missing requests;
- preserve unchanged requests;
- cancel stale feature-owned requests only;
- preserve unrelated and malformed requests;
- idempotent repeated reconciliation;
- partial schedule and partial cancellation failures;
- restart recovery with pending requests;
- plugin adapter failure and pending-request retrieval failure;
- global disable cancellation without `cancelAll()`.

No real Android device is required for these unit tests. Android delivery,
reboot, Doze, force-stop, OEM behavior, permission UI, and channel behavior
remain runtime verification items for a later phase.

## 8. Expected implementation files and size impact

Expected Phase 6.2 files, subject to approval:

- new pure domain entities/services for planned occurrences, planner, stable ID
  generation, payload validation, and reconciliation result;
- a new application reconciler service/provider and focused tests;
- `notification_platform_adapter.dart` and
  `flutter_local_notifications_adapter.dart` for pending descriptors;
- focused notification adapter/domain/application tests;
- no changes to Drift tables, schema version, migrations, onboarding, Profile
  UI, lifecycle hooks, tap routing, or unrelated modules.

Current relevant line counts are: adapter 327, preferences 281, initializer
98, provider 71, and notification tests 135–186 lines each. The adapter is
already near the 400-line review threshold. Pending descriptor mapping should
be extracted or the plugin client split if implementation would push it toward
400; no source or test file should exceed 400 lines without owner approval.
The new pure planner/reconciler files should target approximately 200–300 lines
each, with tests split by responsibility.

## 9. Gate decision

Discovery recommendation: **APPROVAL REQUIRED — do not implement yet.**

Approve the A strategy (OS pending reconstruction with deterministic IDs and
validated opaque ownership payloads, no persisted registry) and the necessary
pending-descriptor adapter extension before Phase 6.2 implementation begins.
