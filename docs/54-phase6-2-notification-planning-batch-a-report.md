# Phase 6.2 Batch A — Notification Domain Foundation Implementation Report

**Date:** 2026-12-06  
**Status:** Batch A Complete — Stopped for Owner Review (Batch B not started)  
**Scope:** Notification Domain Foundation only (`NotificationCategory`, `DesiredNotification`, deterministic 31-bit IDs, versioned fingerprints and opaque payload codec, pure `NotificationPlanner`, `NotificationQuietHoursPolicy`, and focused domain unit tests).

---

## 1. Implemented Domain Components

1. **Categories & Enums (`notification_category.dart`):**
   - `NotificationCategory`: `resolutionReminder` (`resolution_reminder`), `resolutionDeadline` (`resolution_deadline`), `habitReminder` (`habit_reminder`), and `pauseResumeNudge` (`pause_resume_nudge`), each paired with its default MVP channel ID, expected `NotificationSourceType`, and privacy-safe generic title/body copy.
   - `NotificationSourceType`: `resolution`, `habit`.
   - `NotificationDeliveryDisposition`: `scheduled`, `deferredOnce` (`deferred_once`).
2. **Desired Notification & Planning Models (`desired_notification.dart`, `notification_plan_models.dart`):**
   - Immutable `DesiredNotification` descriptor validated via `DomainValidationException` for ID range (`1..2147483647`), `logicalKey` format, category/source/channel compatibility, positive UTC timestamps, plausible IANA timezones, bounded schedule signatures, payload consistency (`<= 256` UTF-8 bytes), and generic sanitized copy.
   - Sealed `NotificationPlanCandidate` hierarchy (`ResolutionReminderPlanCandidate`, `ResolutionDeadlinePlanCandidate`, `HabitReminderPlanCandidate`, `PauseResumeNudgePlanCandidate`), sanitized `NotificationPlanDiagnostic` / `NotificationPlanDiagnosticCode`, and `NotificationPlanResult`.
3. **Pure-Dart SHA-256 Digest & Length-Prefixed Canonical Framing (`notification_digest.dart`):**
   - Implemented standard FIPS 180-4 SHA-256 directly using `dart:convert` and `dart:typed_data` (`encodeCanonicalTuple`, `sha256Bytes`, `sha256Hex`, `containsControlCharacters`), requiring zero external hashing dependencies and zero changes to `pubspec.yaml` / `pubspec.lock`.
4. **Deterministic Notification ID Generator (`notification_id_generator.dart`):**
   - `NotificationLogicalIdentity` + `NotificationIdGenerator` hashing length-prefixed UTF-8 tuples (`id_v1 | category | sourceType | sourceId | logicalOccurrenceDate | slotIndex | logicalVariant`) into `[1, 0x7FFFFFFF]` (reserving `0`) plus opaque `logicalKey` (`lk1:<32 hex>`).
5. **Versioned Fingerprint & Opaque Payload Codec (`notification_fingerprint.dart`, `notification_payload_codec.dart`):**
   - `NotificationFingerprint` generating `fp1:<32 hex>` over `(fp_v1 | category | sourceType | sourceId | logicalOccurrenceDate | slotIndex | intendedFireAtUtcMillis | ianaTimezone | scheduleSignature | disposition)`.
   - `NotificationPayload` & `NotificationPayloadCodec` encoding/decoding strict `v1` JSON (`version`, `owner`, `kind`, `logical_key`, `disposition`, `fingerprint`, `<= 256` bytes) with non-throwing defensive parsing (`tryDecode`) rejecting unknown versions, foreign owners, extra keys, control characters, oversized inputs, and malformed fields.
6. **Quiet-Hours Defer-Once Policy (`notification_quiet_hours_policy.dart`):**
   - `NotificationTimezoneResolver` / `TzNotificationTimezoneResolver` backed by `package:timezone`.
   - `NotificationQuietHoursPolicy` evaluating half-open `[start, end)` intervals in the candidate's IANA zone (supporting cross-midnight `22:00–07:00`, same-day windows, empty `start == end` windows, exact boundary rules, and DST transitions), deferring conflicting original occurrences **at most once** (`deferredOnce`) without deferral loops.
7. **Candidate Validation & Pure Planner (`notification_candidate_resolver.dart`, `notification_planner.dart`):**
   - `NotificationCandidateResolver` validating source status, reminder flags, task suppression, minute bounds (`0..1439`), offset bounds (`-1440..1440`), deadline lead days (`>= 0`), pause state, and IANA timezone resolution.
   - `NotificationPlanner` using injectable `AppClock`, handling global disablement, filtering inactive/disabled/suppressed/invalid/past/`expiredDeferredOccurrence` inputs, deduplicating identical logical identities, failing safely on distinct-identity 31-bit ID collisions (`hasCollisionError = true`, `isSuccess = false`), and sorting deterministically.

---

## 2. Exact Files Created / Modified & Line-Count Audit

### Created Source Files (`lib/features/notifications/domain/`)

| File | Lines |
| :--- | :---: |
| `lib/features/notifications/domain/entities/notification_category.dart` | 110 |
| `lib/features/notifications/domain/entities/desired_notification.dart` | 188 |
| `lib/features/notifications/domain/entities/notification_plan_models.dart` | 190 |
| `lib/features/notifications/domain/services/notification_digest.dart` | 205 |
| `lib/features/notifications/domain/services/notification_id_generator.dart` | 187 |
| `lib/features/notifications/domain/services/notification_fingerprint.dart` | 109 |
| `lib/features/notifications/domain/services/notification_payload_codec.dart` | 253 |
| `lib/features/notifications/domain/services/notification_quiet_hours_policy.dart` | 166 |
| `lib/features/notifications/domain/services/notification_candidate_resolver.dart` | 380 |
| `lib/features/notifications/domain/services/notification_planner.dart` | 201 |

### Created Test Files (`test/features/notifications/domain/`)

| File | Lines |
| :--- | :---: |
| `test/features/notifications/domain/notification_descriptor_test.dart` | 188 |
| `test/features/notifications/domain/notification_id_generator_test.dart` | 240 |
| `test/features/notifications/domain/notification_fingerprint_test.dart` | 112 |
| `test/features/notifications/domain/notification_payload_codec_test.dart` | 135 |
| `test/features/notifications/domain/notification_quiet_hours_policy_test.dart` | 275 |
| `test/features/notifications/domain/notification_planner_test.dart` | 369 |

### Documentation Updated / Created

- `docs/54-phase6-2-notification-planning-batch-a-report.md` (created)
- `docs/43-master-project-task-register.md` (updated `T-030` evidence only; status remains `PARTIALLY COMPLETE`)

All created source and test files are strictly `< 400` lines.

---

## 3. ID Generation, Fingerprint & Payload Design Summary

- **ID Generation:** Canonical length-prefixed UTF-8 tuple `(id_v1, category, sourceType, sourceId, logicalOccurrenceDate, slotIndex, logicalVariant)` hashed with pure-Dart SHA-256. The first positive non-zero 31-bit big-endian word (`& 0x7FFFFFFF`, fallback across remaining words to `1`) supplies the platform notification ID (`1..2147483647`). Schedule time, timezone, quiet-hours disposition, title, and body are excluded so schedule edits keep the same logical ID. Collisions within a planned batch are detected explicitly and fail the plan safely (`hasCollisionError = true`) rather than using unstable batch-dependent linear probing.
- **Fingerprint:** Canonical length-prefixed UTF-8 tuple `(fp_v1, category, sourceType, sourceId, logicalOccurrenceDate, slotIndex, intendedFireAtUtcMillis, ianaTimezone, scheduleSignature, disposition)` hashed to `fp1:<32 hex>`. Changes on any timestamp, timezone, category, source, schedule configuration, or disposition change.
- **Payload:** Strict `v1` JSON with `version: 1`, `owner: "resolution_assistant"`, `kind`, `logical_key` (`lk1:<32 hex>`), `disposition`, and `fingerprint`, strictly `<= 256` UTF-8 bytes and containing zero titles, descriptions, motivations, or raw source IDs.

---

## 4. Verification Results

All checks ran sequentially after the final code/test edit:

| Check | Exact Command | Exact Result |
| :--- | :--- | :--- |
| Formatting | `dart format --output=none --set-exit-if-changed .` | `Formatted 278 files (0 changed) in 3.13 seconds.` (exit `0`) |
| Static Analysis | `flutter analyze --no-pub` | `No issues found! (ran in 9.3s)` (exit `0`) |
| Notification Tests | `flutter test --timeout 30s --no-pub test/features/notifications/` | `00:14 +42: All tests passed!` (exit `0`) |
| Full Test Suite | `flutter test --timeout 30s --no-pub` | `02:10 +226: All tests passed!` (exit `0`) |

---

## 5. Strict Exclusions & Known Limitations

- **Strict Exclusions Verified (`git diff --stat`):** Zero changes to `pubspec.yaml`, `pubspec.lock`, `lib/core/preferences/`, `lib/core/database/`, `android/`, `lib/features/onboarding/`, `lib/features/notifications/domain/ports/`, `lib/features/notifications/data/`, or `lib/features/notifications/application/`. Zero scheduling, cancellation, OS pending-request inspection, reconciliation, lifecycle integration, tap routing, or Profile UI was added.
- **Known Limitations (Deferred to Later Batches):**
  - Batch B (platform adapter pending-request descriptors & structured outcomes) and Batch C (single-flight `NotificationReconciler`) are not implemented yet.
  - Android device/emulator execution remains `UNVERIFIED` on this host (`T-056`).
