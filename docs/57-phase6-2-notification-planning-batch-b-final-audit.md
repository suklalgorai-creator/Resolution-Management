# Phase 6.2 Batch B — Final Independent Audit

**Audit Date:** 2026-12-06  
**Audit Mode:** Strict read-only technical audit (zero edits to application code, tests, dependencies, Android config, preferences, or Drift schema)  
**Plugin Baseline Verified:** `flutter_local_notifications: 22.3.3` (`pubspec.lock:281-288`), `flutter_local_notifications_platform_interface: 12.2.0`  
**Verdict:** **ACCEPTED WITH CONDITIONS**

---

## 1. Audit Scope and Inspected Files

- **Documents:** `docs/53`, `docs/54`, `docs/55`, `docs/56`, `docs/43`
- **Batch B Domain & Port Files:**
  - `lib/features/notifications/domain/entities/pending_notification_descriptor.dart` (`92` lines)
  - `lib/features/notifications/domain/entities/notification_platform_operation_result.dart` (`68` lines)
  - `lib/features/notifications/domain/ports/notification_platform_adapter.dart` (`58` lines)
- **Batch B Data Files:**
  - `lib/features/notifications/data/services/notification_plugin_client.dart` (`87` lines)
  - `lib/features/notifications/data/services/notification_platform_mapper.dart` (`171` lines)
  - `lib/features/notifications/data/services/flutter_local_notifications_adapter.dart` (`391` lines)
- **Installed Plugin Source Verified:**
  - `flutter_local_notifications_platform_interface-12.2.0/lib/src/types.dart:17-37` (`PendingNotificationRequest`)
  - `flutter_local_notifications-22.3.3/lib/src/platform_flutter_local_notifications.dart:86-100, 247-273` (`pendingNotificationRequests`, `zonedSchedule`)
  - `flutter_local_notifications-22.3.3/lib/src/helpers.dart:8-22` (`validateDateIsInTheFuture`)
- **Tests & Fakes:**
  - `test/features/notifications/domain/pending_notification_descriptor_test.dart` (`132` lines)
  - `test/features/notifications/data/flutter_local_notifications_pending_test.dart` (`268` lines)
  - `test/features/notifications/data/flutter_local_notifications_ops_test.dart` (`307` lines)
  - `test/features/notifications/data/flutter_local_notifications_adapter_test.dart` (`208` lines)
  - `test/features/notifications/application/notification_initializer_test.dart` (`236` lines)

---

## 2. Actual Adapter Behavior

`FlutterLocalNotificationsAdapter` (`flutter_local_notifications_adapter.dart:18-391`) isolates `flutter_local_notifications` behind `NotificationPlatformAdapter` and `NotificationPluginClient`:

- Platform support is gated by `!_isWebResolver() && _platformResolver() == TargetPlatform.android`; unsupported hosts fail explicitly with `unsupportedPlatform` (`'notification_platform_unsupported'`).
- `DefaultNotificationPluginClient` (`notification_plugin_client.dart:25-87`) delegates directly to `FlutterLocalNotificationsPlugin` and `AndroidFlutterLocalNotificationsPlugin` using `AndroidScheduleMode.inexactAllowWhileIdle` exclusively (`line 73`).
- Domain types (`PendingNotificationDescriptor`, `PendingNotificationsReadResult`, `NotificationPlatformOpResult`) contain zero imports of `flutter_local_notifications`, `PendingNotificationRequest`, or Android plugin classes.
- Batch B reads only `request.id` and `request.payload` from `PendingNotificationRequest` (`notification_platform_mapper.dart:98-103`) and never fabricates scheduled timestamps, timezones, channels, or source records outside `NotificationPayloadCodec.tryDecode(payload)`.

---

## 3. Ownership Mapping Table

`PendingNotificationDescriptor.fromRaw` (`pending_notification_descriptor.dart:28-56`) delegates exclusively to `NotificationPayloadCodec.tryDecode(payload)`:

| `NotificationPayloadParseStatus` | `PendingNotificationOwnership` | `isOwned` | `validatedPayload` / Derived Metadata | Preserved / Never Cancelled by Inspection |
| :--- | :--- | :---: | :--- | :---: |
| `valid` | `owned` | `true` | Non-null `NotificationPayload` (`logicalKey`, `fingerprint`, `category`, `disposition`) | Preserved during read |
| `foreignOwner` | `foreignOwner` | `false` | `null` | Preserved |
| `unsupportedVersion` | `unsupportedVersion` | `false` | `null` | Preserved |
| `missingOrEmpty` | `malformedOrUnrelated` | `false` | `null` | Preserved |
| `oversized` | `malformedOrUnrelated` | `false` | `null` | Preserved |
| `containsControlCharacters` | `malformedOrUnrelated` | `false` | `null` | Preserved |
| `malformedJson` | `malformedOrUnrelated` | `false` | `null` | Preserved |
| `invalidSchema` | `malformedOrUnrelated` | `false` | `null` | Preserved |

Unknown, malformed, unsupported-version, or foreign payloads are never classified as `owned` and never cancelled by inspection.

---

## 4. Scheduling and Cancellation Behavior

### Scheduling (`scheduleDesiredNotification`, `flutter_local_notifications_adapter.dart:236-308`)
- Uses `NotificationPlatformMapper.resolveLocation(notification.ianaTimezone)` (`tz.UTC` or `tz.getLocation(...)` initialized by `NotificationTimezoneInitializer`), converting `intendedFireAtUtcMillis` via `tz.TZDateTime.fromMillisecondsSinceEpoch`.
- Looks up the channel strictly in `AppNotificationChannels.mvpChannels` (`findMvpChannel`), failing with `invalidInput` (`'notification_unknown_channel'`) if absent instead of substituting a fallback channel.
- Enforces `NotificationVisibility.private`, `Importance.defaultImportance`, `Priority.defaultPriority` (`notification_platform_mapper.dart:74-85`), and `AndroidScheduleMode.inexactAllowWhileIdle` (`notification_plugin_client.dart:73`).
- Passes only `notification.title` and `notification.body` (validated generic constants on `DesiredNotification`) and opaque `notification.encodedPayload`.
- Checks `_client.areAndroidNotificationsEnabled()` before scheduling; never invokes `requestAndroidNotificationsPermission()`.

### Cancellation (`cancelNotificationById`, `flutter_local_notifications_adapter.dart:311-339`)
- Validates `NotificationIdGenerator.isValidPlatformId(notificationId)` (`1..2147483647`).
- Calls `_client.cancel(notificationId)` for that single exact ID only; never calls `cancelAll()` and never cancels unrelated, foreign, malformed, or unknown requests.
- Does not require scheduling/post-notification permission to cancel an already-registered alarm ID.

---

## 5. Failure Semantics Table

| Operation | Preconditions | Success Result | Failure Result | Retryable | Possible Prior Side Effect | Mistakable for Success? |
| :--- | :--- | :--- | :--- | :---: | :--- | :---: |
| `getPendingNotificationDescriptors()` | Android (`!kIsWeb`); `_status.isInitialized == true` | `PendingNotificationsReadResult.success(descriptors, hasDuplicateIds)` (`isSuccess == true`) | `PendingNotificationsReadResult.failure(reason, errorCode)` (`isSuccess == false`, `descriptors == []`) | Yes (`platformError`, `pluginUnavailable`); after init (`notInitialized`) | None (read-only) | **No** — `isSuccess` is `false`; failed reads never return `success([])` |
| `scheduleDesiredNotification(notification)` | Valid `DesiredNotification`; Android; initialized; valid MVP channel; `areAndroidNotificationsEnabled() == true`; valid `tz.Location`; future timestamp | `NotificationPlatformOpResult.success(id)` (`isSuccess == true`) | `NotificationPlatformOpResult.failure(notificationId: id, reason, errorCode)` (`isSuccess == false`) | Yes (transient `platformError`, `pluginUnavailable`, or after permission grant / init) | No if precondition/permission fails; if plugin throws after native registration, possible partial OS write (next read observes it) | **No** — `isSuccess` is `false` with explicit `failureReason` |
| `cancelNotificationById(notificationId)` | `notificationId` in `1..2147483647`; Android; initialized | `NotificationPlatformOpResult.success(id)` (`isSuccess == true`) | `NotificationPlatformOpResult.failure(notificationId: id, reason, errorCode)` (`isSuccess == false`) | Yes (`platformError`, `pluginUnavailable`, or after init) | No on precondition failure; if plugin throws after native cancel, OS entry may already be gone (idempotent retry) | **No** — `isSuccess` is `false` with explicit `failureReason` |

---

## 6. Duplicate-ID Handling

`NotificationPlatformMapper.mapPendingRequests` (`notification_platform_mapper.dart:87-110`) tracks `seenIds` across all returned `PendingNotificationRequest` records. If any duplicate `request.id` appears:

- `hasDuplicateIds` is set to `true` on `PendingNotificationsReadResult.success(descriptors, hasDuplicateIds: true)`.
- Neither entry is dropped or crashed on, preserving complete visibility of raw OS state for Batch C reconciliation.

---

## 7. Permission-Denied / Revoked Behavior

- When `areAndroidNotificationsEnabled()` returns `false` (or `null`), `scheduleDesiredNotification` updates `_status` (`permissionState: denied` or `unknown`, `areNotificationsEnabled: false`) and returns `NotificationPlatformOpResult.failure(..., reason: permissionDenied, errorCode: 'notification_permission_denied')` without calling `zonedScheduleInexactAndroid`.
- If the plugin throws a `PlatformException` whose lowercase `code` contains `'permission'` or `'denied'`, `mapOpException` (`notification_platform_mapper.dart:151-164`) classifies it as `permissionDenied`.
- `cancelNotificationById` does not gate on `areAndroidNotificationsEnabled()`, permitting cleanup of obsolete owned schedules even after permission revocation.

---

## 8. Privacy and Payload Safety

- No raw exception message (`PlatformException.message`, `ArgumentError.message`), `rawPayload`, `title`, `body`, `sourceId`, or personal text is ever placed in `errorCode` or `NotificationPlatformFailureReason`.
- Verified in `flutter_local_notifications_pending_test.dart:250-264` and `flutter_local_notifications_ops_test.dart:252-286` with simulated `PlatformException` messages containing sensitive strings.
- Scheduled copy comes strictly from `DesiredNotification.title` / `body` (enforced to match `category.genericTitle` / `category.genericBody`).

---

## 9. Test Evidence (Re-Run Directly During Audit)

All checks ran sequentially in read-only mode during this audit and exited with code `0`:

| Check | Exact Command | Exact Result |
| :--- | :--- | :--- |
| Formatting | `dart format --output=none --set-exit-if-changed .` | `Formatted 285 files (0 changed) in 5.41 seconds.` (exit `0`) |
| Static Analysis | `flutter analyze --no-pub` | `No issues found! (ran in 11.3s)` (exit `0`) |
| Focused Batch B Tests | `flutter test --timeout 30s --no-pub test/features/notifications/domain/pending_notification_descriptor_test.dart test/features/notifications/data/flutter_local_notifications_pending_test.dart test/features/notifications/data/flutter_local_notifications_ops_test.dart test/features/notifications/data/flutter_local_notifications_adapter_test.dart` | `00:03 +13: All tests passed!` (exit `0`) |
| Full Notification Suite | `flutter test --timeout 30s --no-pub test/features/notifications/` | `00:13 +51: All tests passed!` (exit `0`) |
| Full Flutter Suite | `flutter test --timeout 30s --no-pub` | `02:02 +235: All tests passed!` (exit `0`) |

---

## 10. File-Size and Modularity Findings

- All Batch B files are `< 400` lines: `pending_notification_descriptor.dart` (`92`), `notification_platform_operation_result.dart` (`68`), `notification_platform_adapter.dart` (`58`), `notification_plugin_client.dart` (`87`), `notification_platform_mapper.dart` (`171`), and `flutter_local_notifications_adapter.dart` (`391`).
- **Review-threshold note (`flutter_local_notifications_adapter.dart` = `391` lines):** It approaches the `400`-line review threshold largely because it retains both Batch B structured operations (`lines 210-339`) and the 4 unvalidated Phase 6.1 methods (`lines 341-390`). **Batch C must NOT add any code or responsibility to this file.** If future phases expand the adapter, extract initialization/permission management into a dedicated delegate or retire the legacy unvalidated methods (`scheduleInexactZoned`, `cancel`, `getPendingNotificationIds`).

---

## 11. Git and Scope Verification

- `HEAD`: `58dea390bda1170f7c6f54406474b1c4a20b9c2d` (`main`), zero staged changes (`git diff --cached --stat` empty), zero commits or pushes.
- `git diff --stat` on `pubspec.yaml`, `pubspec.lock`, `android/`, `lib/core/preferences/`, `lib/core/database/`, `lib/features/notifications/application/`, `lib/features/notifications/domain/services/`, and `lib/features/onboarding/` is completely empty.
- No reconciliation, lifecycle hooks, Profile UI, tap routing, daily summaries, or dependency/schema/preference changes exist.

---

## 12. Audit Findings

| ID | Severity | File & Line Range | Evidence | Required Action / Responsible Batch |
| :--- | :---: | :--- | :--- | :--- |
| **B-F01** | **Medium** | `flutter_local_notifications_adapter.dart:210-233`, `notification_platform_mapper.dart:87-110`, `pending_notification_descriptor.dart:28-56` | `getPendingNotificationDescriptors()` flags `hasDuplicateIds == true` when duplicate IDs are returned, and `fromRaw` does not filter `notificationId <= 0`. If Batch C iterates descriptors without checking `hasDuplicateIds` or `isValidPlatformId`, duplicate or invalid-ID descriptors could confuse diff/cancel accounting. | **Batch C:** Guard `NotificationReconciler` on `!readResult.isSuccess`, deduplicate/handle `hasDuplicateIds` safely, and check `NotificationIdGenerator.isValidPlatformId(descriptor.notificationId)` before calling `cancelNotificationById`. |
| **B-F02** | **Medium** | `notification_planner.dart:124-141, 195-199` (carried from Batch A F-01) | `NotificationPlanner` retains non-colliding entries in `desiredNotifications` when `hasCollisionError = true` (`isSuccess = false`). | **Batch C (mandatory):** Fail closed in `NotificationReconciler` whenever `!planResult.isSuccess` (zero schedules, zero cancellations). |
| **B-F03** | **Low** | `notification_platform_mapper.dart:144-150` | `mapOpException` maps any `ArgumentError` (including if `_client.cancel` ever threw one) to `NotificationPlatformFailureReason.invalidScheduleTime` (`'notification_invalid_schedule_time'`). `cancelNotificationById` pre-checks `isValidPlatformId`, so normal calls cannot hit this. | Optional post-Batch B/pre-closure polish: parameterize or omit `invalidScheduleTime` mapping for cancel ops. |
| **B-F04** | **Low** | `flutter_local_notifications_adapter.dart:1-391` | File stands at `391` lines due to retaining Phase 6.1 legacy methods alongside Batch B operations. | **Batch C & later:** Add zero responsibilities to this file in Batch C; extract permission/init or retire legacy Phase 6.1 methods before adding new adapter features. |
| **B-F05** | **Low** | `test/features/notifications/data/flutter_local_notifications_ops_test.dart:1-307` | Missing explicit unit assertions for `areAndroidNotificationsEnabled() == null`, `PlatformException(code: 'PERMISSION_DENIED')` during schedule, and `invalidTimezone` resolution failure on schedule. | Add alongside pre-closure test cleanup (`F-04`). |

---

## 13. Explicit Batch A Conditions Carry-Forward (`docs/55`)

- **F-01:** Preserved unchanged — mandatory fail-closed check in Batch C `NotificationReconciler` when `planResult.isSuccess == false`.
- **F-02:** Preserved unchanged — `logicalVariant` omission from `NotificationFingerprintInput` remains documented; fingerprint format untouched in Batch B.
- **F-03:** Preserved unchanged — transitive `dart:ui` import via `NotificationPreferences` (`package:flutter/foundation.dart`) remains documented.
- **F-04:** Preserved unchanged — Batch A domain boundary regression tests remain documented for pre-closure cleanup.
- Verified zero Batch B modifications to Batch A planner, ID generator, fingerprint, payload codec, or quiet-hours semantics.

---

## 14. Recommended Batch C Safeguards

1. **Fail closed on read failure:** If `!readResult.isSuccess`, `NotificationReconciler` must abort immediately without cancelling or scheduling.
2. **Fail closed on plan collision (`F-01` / `B-F02`):** If `!planResult.isSuccess`, `NotificationReconciler` must abort immediately without cancelling or scheduling.
3. **Never cancel non-owned requests:** Cancel only when `descriptor.isOwned && NotificationIdGenerator.isValidPlatformId(descriptor.notificationId)` and the ID is absent from the desired plan (or when global notifications are disabled, cancel only owned valid-ID descriptors — never `cancelAll()`).
4. **Handle `readResult.hasDuplicateIds` explicitly:** If duplicate owned IDs appear in the pending snapshot, treat that ID conservatively (or fail/cancel-and-reschedule cleanly) rather than assuming a 1:1 map.
5. **Preserve single-flight serialization:** Ensure concurrent `reconcile` calls serialize cleanly and re-read fresh OS pending state on each run, returning structured per-operation results where any single operation failure sets overall success to `false`.

---

## 15. Final Verdict

**ACCEPTED WITH CONDITIONS**

Batch B is technically sound, verified against `flutter_local_notifications: 22.3.3` and all `235/235` tests, and **ready for owner authorization of Batch C** under the conditions above (**B-F01**, **B-F02 / F-01**, **B-F04**, and pre-closure test/cleanup items **B-F03**, **B-F05**, **F-02..F-04**).
