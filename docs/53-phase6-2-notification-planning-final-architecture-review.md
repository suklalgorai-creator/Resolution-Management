# Phase 6.2 - Notification Planning & Reconciliation Final Architecture Review

**Review date:** 2026-12-06
**Review type:** Architecture review and approval recommendation only
**Implementation status:** Not started
**Verdict:** **APPROVED — architecture is ready for implementation**

This document approves the architecture for implementation, but it does not
authorize source changes. The owner must separately approve Batch A, and the
controlled batch process in `docs/52` remains mandatory.

## 1. Review scope and evidence

The review cross-checked:

- `docs/50-phase6-notification-engine-architecture-discovery.md`
- `docs/51-phase6-1-notification-foundation-implementation-report.md`
- `docs/52-phase6-2-notification-planning-discovery.md`
- All current files under `lib/features/notifications/`
- `lib/core/preferences/app_preferences.dart`
- `lib/core/database/app_database.dart`
- `lib/core/database/tables/resolutions_table.dart`
- `lib/core/database/tables/resolution_schedules_table.dart`
- `lib/core/database/tables/resolution_pause_history_table.dart`
- `lib/core/database/tables/habits_table.dart`
- `lib/core/database/tables/daily_tasks_table.dart`
- Current notification tests under `test/features/notifications/`
- `lib/core/utils/clock.dart` and `lib/core/utils/timezone_service.dart`
- `pubspec.yaml` and `pubspec.lock`
- Installed package source for `flutter_local_notifications` `22.3.3` and
  `flutter_local_notifications_platform_interface` `12.2.0`

The current Git state was also checked. `main` and `origin/main` point to
`58dea390bda1170f7c6f54406474b1c4a20b9c2d`. The only working-tree entries are
the seven intentionally excluded untracked design files/archive from the
checkpoint; no application source or tracked file is unexpectedly modified.

## 2. Current Phase 6.1 boundary

Phase 6.1 supplies initialization, channels, permission delegation, timezone
database setup, preferences, and an injectable platform adapter. It does not
yet provide a planner, pending-request metadata, reconciliation, lifecycle
wiring, or notification registry.

The current adapter preserves the approved platform constraints:

- Android-first support with safe unsupported-platform behavior.
- `AndroidScheduleMode.inexactAllowWhileIdle` only.
- Private lock-screen visibility.
- No exact-alarm permission, WorkManager, custom Kotlin scheduler, or startup
  permission prompt.
- Startup initialization is single-flight and does not schedule reminders.

`docs/51` contains an earlier risk recommendation to persist compact active IDs
and fingerprints. The later Phase 6.2 discovery in `docs/52` explicitly
evaluates and rejects that registry as an authoritative source. This review
resolves the difference in favor of `docs/52`: no notification registry is
needed for correctness and none is approved here.

## 3. Installed plugin API evidence

The resolved dependency is `flutter_local_notifications: 22.3.3`. The installed
package source confirms:

- `FlutterLocalNotificationsPlugin.pendingNotificationRequests()` returns
  `Future<List<PendingNotificationRequest>>` in
  `lib/src/flutter_local_notifications_plugin.dart:664-666`.
- `PendingNotificationRequest` in
  `flutter_local_notifications_platform_interface-12.2.0/lib/src/types.dart`
  exposes exactly four fields: `id`, nullable `title`, nullable `body`, and
  nullable `payload`.
- The Android implementation loads plugin-owned scheduled details from its
  `notification_plugin_cache` and maps only `id`, `title`, `body`, and
  `payload` at `FlutterLocalNotificationsPlugin.java:1629-1643`.
- The Dart platform mapping constructs the same four-field object at
  `platform_flutter_local_notifications.dart:86-96`.
- No pending-request API field exposes scheduled timestamp, IANA timezone,
  channel ID, notification category, source record ID, schedule version, or
  fingerprint.

Therefore, the installed API is insufficient by itself to identify whether a
pending request represents a current logical notification or an outdated
schedule. The current adapter further reduces the result to `List<int>` in
`flutter_local_notifications_adapter.dart`; Phase 6.2 must widen the port to a
small application-owned pending descriptor carrying the validated opaque
payload, without leaking the plugin type into domain logic.

The existing `zonedSchedule` call and Android implementation confirm that
Phase 6.2 must continue using inexact scheduling and must not claim guaranteed
delivery.

## 4. Existing source-of-truth data

Drift remains at schema version 4. The existing reminder-relevant fields are
sufficient to reconstruct desired notification occurrences:

| Source | Relevant fields |
| --- | --- |
| `resolutions` | `id`, `status`, `startDate`, `endDate`, `timezone`, `deadlineReminderDaysBefore` |
| `resolution_schedules` | effective dates, recurrence type, selected-day mask, interval data, preferred time, reminder enabled, reminder-day mask, reminder offset |
| `resolution_pause_history` | pause/resume state and `resumeNudgeAt` |
| `habits` | `id`, `status`, recurrence data, preferred time, reminder enabled, reminder-day mask, reminder offset, timezone |
| `daily_tasks` | source type/id, schedule version, local date, slot index, preferred time, timezone, completion status |

The current `AppPreferencesStore` contains only the five Phase 6.1 notification
keys:

- `app.notifications.enabled`
- `app.notifications.quiet_hours_enabled`
- `app.notifications.quiet_hours_start_minutes`
- `app.notifications.quiet_hours_end_minutes`
- `app.notifications.lock_screen_visibility`

No additional preference key, database column, table, migration, or durable
notification registry is required by this review.

## 5. Persistence strategy evaluation

### Strategy A - Reconstruct desired state and reconcile against OS pending requests

**Correctness:** Drift records and the existing notification preferences remain
the only desired-state sources. The OS/plugin pending list is observed
execution state. A plan can be rebuilt after every restart or source mutation.

**Recovery:** Partial scheduling or cancellation leaves a mixed OS state, but a
later reconciliation recomputes the same desired set and retries only the
remaining differences. A failed pending read fails closed: no cancellation or
success claim is allowed.

**Duplicate prevention:** Stable logical IDs and validated fingerprints preserve
correct requests and prevent a repeated reconciliation from scheduling another
logical request. Duplicate IDs in one plan are a validation failure.

**Complexity:** Requires one adapter/port enhancement for pending descriptors,
payload validation, and per-operation results. It does not add another durable
state machine.

### Strategy B - Persist a separate notification registry

**Correctness:** A registry can remember intended IDs, but it duplicates data
already derivable from Drift and preferences. It can become stale after OS
cancellation, restore, force-stop, reboot recovery failure, partial writes, or
ID reuse.

**Recovery:** The registry would require its own transaction/order protocol
around every OS operation. A crash between an OS call and registry write creates
another reconciliation problem rather than solving one.

**Duplicate prevention:** It can record prior IDs but cannot prove current OS
ownership or validate an old request's schedule metadata without the payload.

**Complexity:** It requires new persistence keys or a new store, versioning,
corruption handling, and migration behavior. None is needed for the observed
plugin API or current schema.

### Strategy C - Hybrid diagnostic/ownership cache

**Correctness:** A non-authoritative cache could help diagnostics, but it cannot
replace the pending query or reconstruct desired state after cache loss.

**Recovery:** It still needs Strategy A's safe pending-read and retry behavior.
The cache introduces additional crash and corruption cases without improving
convergence.

**Duplicate prevention:** It may provide hints but cannot safely override the
validated payload and current desired plan.

**Complexity:** It adds persistence and versioning for no correctness benefit.
It is not justified in Phase 6.2.

### Recommendation

**Strategy A is approved.** Reconstruct desired state from Drift and existing
preferences, inspect OS pending requests through an application-owned adapter
descriptor, and reconcile by stable ID plus fingerprint. A separate registry is
unnecessary because the desired plan is deterministic and the OS pending list
already supplies the execution-state observation needed for convergence. The
validated payload supplies the ownership and schedule metadata missing from the
plugin's pending API.

No additional persistence and no new preference keys are approved.

## 6. Privacy-safe metadata and fingerprint design

The adapter payload should be a bounded, versioned, privacy-safe record such as
the following logical fields:

```text
version: 1
owner: resolution_assistant
kind: resolution_reminder | resolution_deadline | habit_reminder | pause_resume_nudge
logical_key: opaque app-generated logical identity
disposition: scheduled | deferred_once
fingerprint: versioned schedule fingerprint
```

The serialized representation must contain no title, description, motivation,
habit text, or other personal notification content. Display title/body remain
generic and are sanitized separately. The parser must reject unknown versions,
unknown owners/kinds/dispositions, missing fields, oversized fields, control
characters, malformed fingerprints, and unsupported source values without
throwing into reconciliation.

The fingerprint is derived from a canonical, versioned tuple containing at
least:

```text
fingerprint-version | kind | source-type | source-id |
logical-occurrence-date | slot-index | intended-fire-UTC-millis |
IANA-timezone | schedule-version-or-relevant-schedule-configuration
```

The fingerprint must change when fire time, timezone, category, source record,
or relevant schedule configuration changes. It must not contain personal text.
The fingerprint algorithm must be stable across processes and releases; Dart's
runtime `hashCode` is not acceptable.

Unknown or malformed payloads are preserved and never cancelled because
ownership cannot be established. Legacy Phase 6.1 requests with no recognized
payload are therefore safe from accidental cancellation.

## 7. Stable notification IDs

The logical ID canonical tuple is separate from the schedule fingerprint:

```text
engine-identity-version | kind | source-type | source-id |
logical-occurrence-date | slot-index | logical-variant
```

It deliberately excludes scheduled time, timezone, quiet-hours disposition,
title, and body. Thus a time edit, timezone change, or defer-once transition
keeps the same logical ID while changing the fingerprint and causing a safe
replacement. Category is part of the tuple, so a resolution reminder cannot
silently collide with a deadline reminder or habit reminder.

The generator must use a stable digest of the canonical UTF-8 tuple, map into a
validated positive 31-bit platform range, and never use random values or Dart
`hashCode`. ID `0` should be reserved. The implementation must detect a
collision whenever one generated ID maps to two different canonical tuples in
the same desired plan and return a structured planning failure; batch-dependent
open addressing is not acceptable because it would make IDs unstable across
reconciliation runs. The adapter must validate the final integer range.

The current lockfile contains `crypto` transitively, but it is not a direct
dependency in `pubspec.yaml`. The implementation must not silently depend on a
transitive package. A small stable in-feature digest or a separately approved
direct dependency may be used; any dependency diff must be reported before
implementation proceeds.

## 8. Quiet-hours policy

The approved policy is:

- Enabled by default.
- Default window `[22:00, 07:00)`.
- Configurable through the existing Phase 6.1 preferences.
- A conflicting occurrence is deferred exactly once to that quiet interval's
  local end.
- The deferred occurrence retains its logical ID and is marked
  `deferred_once`.

The policy must treat the interval as half-open: the start boundary is quiet;
the end boundary is deliverable. Cross-midnight windows use the local date on
which the interval began. The planner must derive the deterministic deferred
instant from the original local occurrence and IANA zone on every run, rather
than repeatedly shifting the already-deferred result.

Timezone changes alter the UTC fingerprint and make the old owned request stale;
the same logical ID is then replaced. DST spring-forward nonexistent local
times and fall-back repeated local times require explicit tests pinned to the
behavior of the initialized `timezone` package. A deferred target already in
the past produces an `expired_deferred_occurrence` diagnostic and is not sent
to the plugin. It must not enter a repeated deferral loop.

## 9. Reconciliation correctness

The application reconciler is a serialized, single-flight service with a
structured result. Its sequence is:

1. Build the current desired plan from source data and preferences.
2. If global notifications are disabled, inspect pending requests and cancel
   only validated, feature-owned requests. Never call `cancelAll()`.
3. Otherwise, read pending descriptors. If inspection fails, return a failed
   result and perform no cancellation or scheduling.
4. Validate ownership and payload metadata. Preserve unknown, malformed, and
   ownerless requests.
5. Preserve owned requests whose logical ID and fingerprint match.
6. Cancel owned stale or outdated requests, then schedule missing/replaced
   desired requests. Each operation is isolated and recorded.
7. Return exact scheduled, preserved, cancelled, failed, skipped, and diagnostic
   outcomes. Any requested operation failure makes the overall result
   non-success.

This converges after scheduling failure, cancellation failure, process
termination, permission revocation, restart, and plugin cache loss because the
next run rebuilds the plan and observes the current OS state. It does not roll
back Drift writes or claim delivery success. Permission denial and platform
unsupported outcomes remain explicit non-success diagnostics.

Concurrent calls share one in-flight reconciliation or are serialized behind
it. A later call must inspect current pending state rather than rely on a stale
snapshot. No lifecycle integration is included in Phase 6.2; callers are added
only in later approved batches.

## 10. Concrete implementation file plan

The following is the recommended Phase 6.2 file set. It keeps the existing
feature-first boundaries and targets approximately 200-300 lines per new file;
the existing 362-line adapter must be split or reduced before it approaches the
400-line review threshold.

### Domain

- `lib/features/notifications/domain/entities/notification_category.dart`
- `lib/features/notifications/domain/entities/desired_notification.dart`
- `lib/features/notifications/domain/entities/pending_notification_descriptor.dart`
- `lib/features/notifications/domain/entities/notification_reconciliation_result.dart`
- `lib/features/notifications/domain/services/notification_id_generator.dart`
- `lib/features/notifications/domain/services/notification_fingerprint.dart`
- `lib/features/notifications/domain/services/notification_quiet_hours_policy.dart`
- `lib/features/notifications/domain/services/notification_planner.dart`
- `lib/features/notifications/domain/services/notification_payload_codec.dart`

### Application

- `lib/features/notifications/application/notification_reconciler.dart`
- `lib/features/notifications/application/notification_reconciliation_provider.dart`

### Data and existing boundary changes

- Modify `lib/features/notifications/domain/ports/notification_platform_adapter.dart`
  to expose pending descriptors and structured schedule/cancel outcomes.
- Split the plugin client or pending mapping from
  `lib/features/notifications/data/services/flutter_local_notifications_adapter.dart`
  if needed to keep the adapter below the review threshold.
- Add focused data-side tests for exact pending payload mapping and defensive
  parsing.

### Tests

- `test/features/notifications/domain/notification_planner_test.dart`
- `test/features/notifications/domain/notification_id_generator_test.dart`
- `test/features/notifications/domain/notification_fingerprint_test.dart`
- `test/features/notifications/domain/notification_quiet_hours_policy_test.dart`
- `test/features/notifications/domain/notification_payload_codec_test.dart`
- `test/features/notifications/application/notification_reconciler_test.dart`
- Extend the existing adapter test only for pending-descriptor behavior, or
  split it if it approaches 400 lines.

No lifecycle, Profile UI, tap routing, onboarding, Drift, Android build,
manifest, or preference files belong in these Phase 6.2 batches.

## 11. Verification and acceptance gates

Batch A must verify pure planning, IDs, fingerprints, payload validation,
quiet-hours behavior, invalid/past handling, and duplicate detection with
deterministic clocks and timezone locations. Batch B must verify pending
descriptor mapping and malformed payload preservation with a fake plugin
client. Batch C must verify reconciliation idempotency, stale cleanup,
partial-failure recovery, pending-read failure fail-closed behavior, global
disablement, and concurrent calls.

Each batch must run focused tests, formatting, analysis, staged/working diff
inspection, dependency/schema/preference diff checks, and a file-size audit.
The full suite is required only at final Phase 6.2 completion. Android delivery,
reboot, Doze, force-stop, permission UI, channel behavior, and OEM behavior
remain unverified until a device or emulator is available.

## 12. Explicit exclusions

This review does not approve:

- Resolution or Habit lifecycle integration.
- Notification tap routing or Profile notification UI.
- Daily summaries, missed-task follow-ups, action buttons, or AI behavior.
- New onboarding behavior, database schema/migrations, or preference keys.
- A separate notification registry.
- WorkManager, exact alarms, custom Kotlin scheduling, or guaranteed delivery.
- Any unrelated UI, routing, theme, dependency, or Android configuration work.

## 13. Verdict and remaining owner action

**APPROVED — architecture is ready for implementation.**

The review approves Strategy A, the validated opaque payload extension, stable
logical IDs, versioned fingerprints, defer-once quiet hours, and serialized
reconciliation. It approves no new persistence and no new preference keys.

This is not implementation authorization. The remaining owner action is
explicit approval to begin Batch A under the controlled batch process in
`docs/52`; after Batch A, work must stop for review before Batch B. Any proposed
direct dependency for stable hashing must also be disclosed before changing
`pubspec.yaml` or `pubspec.lock`.
