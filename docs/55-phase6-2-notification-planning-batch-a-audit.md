# Phase 6.2 Batch A — Independent Technical Audit Report

**Audit Date:** 2026-12-06  
**Audit Mode:** Strict read-only technical audit (zero edits to source, tests, dependencies, config, schema, or preferences)  
**Target Scope:** `lib/features/notifications/domain/**` (Batch A additions), `test/features/notifications/domain/**` (Batch A additions), `docs/52`, `docs/53`, `docs/54`  
**Verdict:** **ACCEPTED WITH CONDITIONS**

Batch A is technically sound, deterministic, privacy-safe, and within approved scope. No Critical or High blockers were found; Batch B may proceed subject to the non-blocking conditions in Section 8 (in particular, enforcing a fail-closed check on `!planResult.isSuccess` in Batch C reconciliation and tightening the minor boundary tests noted below).

---

## 1. SHA-256 Implementation Audit (`notification_digest.dart`)

**Result:** **PASS — 0 discrepancies**

### Code Inspection (`lib/features/notifications/domain/services/notification_digest.dart:1-205`)
- **Constants (`lines 8-84`):** All 8 `_initialHash` words and 64 `_roundConstants` match FIPS 180-4 SHA-256 exactly.
- **Padding & Length Encoding (`lines 100-113`):** Appends `0x80`, pads to `56 mod 64` bytes via `((input.length + 9 + 63) ~/ 64) * 64`, and writes 64-bit big-endian bit length (`(bitLength ~/ 0x100000000) & 0xffffffff`, `bitLength & 0xffffffff`).
- **Overflow & Masking (`lines 120-179, 203-204`):** `_rotr` uses unsigned right shift (`>>>`) and masks with `& 0xffffffff`; message schedule expansion (`16..63`), compression rounds (`0..63`), and state accumulation mask every sum with `& 0xffffffff` into `Uint32List`, preventing Dart 64-bit VM sign/overflow drift and keeping intermediate sums within 35 bits (`<= 5 * 0xffffffff < 2^53`).
- **Canonical Tuple Framing (`lines 88-97`):** Encodes each field with explicit UTF-8 byte length (`'${bytes.length}:' + utf8Bytes + '|'`), preventing delimiter ambiguity.

### Independent Verification Against `.NET` `System.Security.Cryptography.SHA256`
Executed `NotificationDigest.sha256Hex` in Dart VM and compared byte-for-byte against `.NET` `SHA256.ComputeHash` in PowerShell across 13 vectors:

| Vector | Expected / `.NET` SHA-256 | `NotificationDigest` Match |
| :--- | :--- | :---: |
| `empty` (`""`) | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` | Exact match |
| `abc` | `ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad` | Exact match |
| `len55` (`"a" * 55`, 1-block boundary) | `9f4390f8d30c2dd92ec9f095b65e2b9ae9b0a925a5258e241c9f1e910f734318` | Exact match |
| `len56` (`"a" * 56`, 2-block spill) | `b35439a4ac6f0948b6d6f9e3c6af0f5f590ce20f1bde7090ef7970686ec6738a` | Exact match |
| `len63` (`"a" * 63`) | `7d3e74a05d7db15bce4ad9ec0658ea98e3f06eeecf16b4c6fff2da457ddc2f34` | Exact match |
| `len64` (`"a" * 64`, exact block) | `ffe054fe7ae0cb6dc65c3af9b61d5209f439851db43d0ba5997337df154668eb` | Exact match |
| `len119` (`"a" * 119`) | `31eba51c313a5c08226adf18d4a359cfdfd8d2e816b13f4af952f7ea6584dcfb` | Exact match |
| `len120` (`"a" * 120`, 3-block spill) | `2f3d335432c70b580af0e8e1b3674a7c020d683aa5f73aaaedfdc55af904c21c` | Exact match |
| `nist_2block` (56-char NIST vector) | `ce86d27fe0797804c5d3afaf1937fdd0a0ee493636639c1f62c7d20471aa5157` | Exact match |
| `len1000` (`"a" * 1000`, 16 blocks) | `41edece42d63e8d9bf515a9ba6932e1c20cbc9f5a5d134645adb5db1b9737ea3` | Exact match |
| `utf8_multi` (`"🎯🔥 Resolution — 日本語 Café"`) | `c8b065e4b0db5cba74d4a214652ea77cd7fb9a6944a5815f4a3eacb54f96bc96` | Exact match |
| `tuple_a` (`['id_v1', 'res\|a', 'b']`) | `820a2438671a1626b5a43ed45e14ee0f0c919ee0498e35286df2bf329388704a` | Exact match |
| `tuple_b` (`['id_v1', 'res', 'a\|b']`) | `749ba0ea19008e060ee3896237de44931da9f469056a0ca71826f9c8a10e15eb` | Exact match |

---

## 2. Deterministic Notification ID & Fingerprint Audit

**Result:** **PASS WITH CONDITION (Medium collision-handling condition for Batch C)**

- **Identity Stability & Separation (`notification_id_generator.dart:13-187`):**
  - `NotificationLogicalIdentity` hashes `(id_v1, category, sourceType, sourceId, logicalOccurrenceDate, slotIndex, logicalVariant)` into `[1, 0x7FFFFFFF]` (reserving `0`) and emits `lk1:<32 hex>`.
  - Schedule time, timezone, quiet-hours disposition, title, and body are excluded, so schedule/TZ edits preserve logical IDs and `logicalKey`.
  - Categories (`resolution_reminder`, `resolution_deadline`, `habit_reminder`, `pause_resume_nudge`) and source types (`resolution`, `habit`) are strictly separated and enforced (`sourceType == category.expectedSourceType`).
- **Fingerprint Sensitivity (`notification_fingerprint.dart:9-109`):**
  - `NotificationFingerprint` hashes `(fp_v1, category, sourceType, sourceId, logicalOccurrenceDate, slotIndex, intendedFireAtUtcMillis, ianaTimezone, scheduleSignature, disposition)` into `fp1:<32 hex>`.
- **Collision Analysis (`notification_planner.dart:124-141, 195-199`):**
  - **Can two desired notifications with the same ID coexist?** No — `plannedById` is keyed by `int`, and on collision `plannedById.remove(token.notificationId)` evicts the colliding entry and `collidedIds.add(token.notificationId)` blocks subsequent collisions on that ID.
  - **Does the planner fail the entire plan or only affected candidates?** It marks `hasCollisionError = true` (`isSuccess = false`) on the entire `NotificationPlanResult`, while retaining non-colliding items in `desiredNotifications` and removing only the colliding ID.
  - **Can any collision silently overwrite an existing notification?** Not within `NotificationPlanner` (`identityById.containsKey` triggers eviction rather than overwrite). **However (Finding F-01 below):** because non-colliding items remain in `desiredNotifications`, a future reconciler that forgets to abort when `!planResult.isSuccess` could treat an evicted item's existing OS ID as stale and cancel it.
  - **Recoverability:** Explicit (`hasCollisionError == true`, `idCollision` diagnostic) and deterministic across runs; once colliding IDs are resolved or the reconciler fails closed on `!isSuccess`, later reconciliations converge cleanly.

---

## 3. Payload Codec & Descriptor Audit

**Result:** **PASS**

- **Schema Alignment (`notification_payload_codec.dart:10-145`, `desired_notification.dart:14-146`):**
  - Encodes exact `v1` JSON keys approved in `docs/53` §6: `version` (`1`), `owner` (`"resolution_assistant"`), `kind`, `logical_key`, `disposition`, `fingerprint`.
  - Maximum encoded size is bounded at `256` UTF-8 bytes; worst-case valid payload (`resolution_deadline` + `deferred_once`) measures `210` bytes (`<= 256`).
- **Defensive Parsing (`notification_payload_codec.dart:148-252`):**
  - `tryDecode` never throws; rejects `null`/empty, control characters (`0x00..0x1F`, `0x7F`), `> 256` UTF-8 bytes, invalid JSON, non-Map JSON, missing/extra keys, non-`int` `version` (including JSON floats like `1.0`), unknown `version` (`unsupportedVersion`), foreign `owner` (`foreignOwner`), unknown `kind`/`disposition`, and invalid `lk1:`/`fp1:` formats.
  - JSON unicode escapes (e.g., `\u000a`) inside string fields are caught by strict regex/allow-list checks after `jsonDecode`.
- **Privacy Guarantee (`desired_notification.dart:136-145`):**
  - `DesiredNotification.validateOrThrow()` enforces `title == category.genericTitle` and `body == category.genericBody`, structurally preventing resolution titles, habit titles, descriptions, or motivations from appearing in descriptors or payloads.

---

## 4. Quiet-Hours & DST Audit (`notification_quiet_hours_policy.dart`)

**Result:** **PASS**

- **Interval Semantics (`lines 101-165`):**
  - Uses half-open `[start, end)` in the candidate's IANA timezone: `start` is quiet; `end` is deliverable.
  - `start == end` evaluates as an empty window (no deferral).
  - Same-day (`start < end`) defers to `originalDate` at `end`.
  - Cross-midnight (`start > end`, default `[22:00, 07:00)`) defers `>= start` to `originalDate + 1` at `end`, and `< end` to `originalDate` at `end`.
  - Disabled `quietHoursEnabled == false` returns `scheduled` unchanged.
- **Defer-Once & Loop Prevention:**
  - `NotificationQuietHoursPolicy.resolve` always evaluates `originalLocalOccurrence` once and never recurses on `deferredLocal`. `NotificationPlanner` invokes it once per candidate before the past-timestamp check (`fireAtUtcMillis <= nowUtcMillis` -> `expiredDeferredOccurrence` when `wasDeferred == true`), making repeated deferral loops impossible.
- **Exact Verified DST Resolutions (`America/New_York`, `timezone 0.11.2`, tzdb `2026e`):**

| Case | Input Local Wall Clock | Resolved / Deferred Local | Resolved UTC Instant | UTC Millis | Why Deterministic |
| :--- | :--- | :--- | :--- | :---: | :--- |
| Spring-forward overnight (`[22:00, 07:00)`) | `2026-03-07 23:00` EST (`-05:00`) | `2026-03-08 07:00` EDT (`-04:00`) | `2026-03-08T11:00:00.000Z` | `1772967600000` | `TZDateTime(ny, 2026, 3, 8, 7, 0)` resolves post-transition `EDT` (`7h` elapsed from `04:00Z`) |
| Spring-forward gap (`02:30` nonexistent) | `2026-03-08 02:30` (skipped) → `03:30` EDT | `2026-03-08 07:00` EDT (`-04:00`) | `2026-03-08T11:00:00.000Z` | `1772967600000` | `TZDateTime._utcFromLocalDateTime` pushes nonexistent local gap onto `03:30 EDT` (`07:30Z`), then policy defers once to `07:00 EDT` |
| Fall-back overnight (`[22:00, 07:00)`) | `2026-10-31 23:00` EDT (`-04:00`) | `2026-11-01 07:00` EST (`-05:00`) | `2026-11-01T12:00:00.000Z` | `1793534400000` | `TZDateTime(ny, 2026, 11, 1, 7, 0)` resolves post-transition `EST` (`9h` elapsed from `03:00Z`) |
| Fall-back repeated (`01:30` ambiguous) | `2026-11-01 01:30` → `01:30` EDT (`-04:00`) | `2026-11-01 07:00` EST (`-05:00`) | `2026-11-01T12:00:00.000Z` | `1793534400000` | `TZDateTime._utcFromLocalDateTime` maps `01:30` deterministically to first occurrence (`05:30Z`, EDT), then defers once to `07:00 EST` |

---

## 5. Planner & Candidate Resolver Audit

**Result:** **PASS**

- **Determinism & Purity (`notification_planner.dart:13-201`, `notification_candidate_resolver.dart:42-380`):**
  - Uses injectable `AppClock` (`nowUtc()`), never calls `DateTime.now()`, and sorts planned descriptors deterministically by `(intendedFireAtUtcMillis, notificationId, logicalKey)`.
  - Duplicate logical identities (`seenIdentities.add(identity)`) are deduplicated deterministically (first candidate in input list wins) with `duplicateLogicalNotification` diagnostic.
  - Global disablement returns empty `desiredNotifications` + `globallyDisabled`.
  - Inactive, reminder-disabled, task-suppressed, invalid-schedule, unknown-timezone, past, and expired-deferred candidates are rejected individually with non-PII `NotificationPlanDiagnostic` entries without aborting valid siblings.
  - Zero imports of `flutter_local_notifications`, `material.dart`, `widgets.dart`, or UI classes.
- **Modularity Assessment of `notification_candidate_resolver.dart` (`380` lines):**
  - **Cohesive:** Single responsibility (validating `NotificationPlanCandidate` fields and mapping each of the 4 sealed categories into `PreparedNotificationCandidate`).
  - **Safe to remain as-is for Batch B:** At `380` lines (driven mostly by formatted multi-line calls), it is below the `400`-line threshold and has clean boundaries. Split only if future phases add new notification categories.

---

## 6. Test Quality Audit

- **Strengths:** Tests assert observable domain behavior (deterministic ordering, category/source separation, delimiter framing, 31-bit zero fallback, `v1` payload validation, unknown version handling, quiet-hours boundaries, DST elapsed durations, `expired_deferred_occurrence`, TZ-change replacement, and forced ID collision) rather than trivial tautologies.
- **Identified Gaps:** Tracked as non-blocking **Finding F-04** below (no source/test edits performed during this audit).

---

## 7. Scope & Git State Audit

Verified via `git status --porcelain`, `git diff --stat`, and `git log -n 2 --oneline`:
- **`HEAD`:** `58dea390bda1170f7c6f54406474b1c4a20b9c2d` (`main`, up to date with `origin/main`).
- **Staged changes:** None (`git diff --cached --stat` empty).
- **Modified tracked files:** Only `docs/43-master-project-task-register.md`.
- **Untracked Batch A files:**
  - `lib/features/notifications/domain/entities/desired_notification.dart`
  - `lib/features/notifications/domain/entities/notification_category.dart`
  - `lib/features/notifications/domain/entities/notification_plan_models.dart`
  - `lib/features/notifications/domain/services/` (`notification_candidate_resolver.dart`, `notification_digest.dart`, `notification_fingerprint.dart`, `notification_id_generator.dart`, `notification_payload_codec.dart`, `notification_planner.dart`, `notification_quiet_hours_policy.dart`)
  - `test/features/notifications/domain/` (`notification_descriptor_test.dart`, `notification_fingerprint_test.dart`, `notification_id_generator_test.dart`, `notification_payload_codec_test.dart`, `notification_planner_test.dart`, `notification_quiet_hours_policy_test.dart`)
  - `docs/54-phase6-2-notification-planning-batch-a-report.md`
  - *(Plus pre-existing untracked `docs/53-...`, `.vscode/`, and `UI & UX Design/` checkpoint items.)*
- **Exclusions Confirmed:** Zero changes to `pubspec.yaml`, `pubspec.lock`, `lib/core/database/`, `lib/core/preferences/`, `android/`, `lib/features/onboarding/`, `lib/features/notifications/domain/ports/`, `lib/features/notifications/data/`, or `lib/features/notifications/application/`. Zero scheduling, cancellation, reconciliation, lifecycle integration, commit, or push occurred.

---

## 8. Findings & Conditions Summary

| ID | Severity | File & Line Range | Technical & Test Evidence | Required Action |
| :--- | :---: | :--- | :--- | :--- |
| **F-01** | **Medium** | `lib/features/notifications/domain/services/notification_planner.dart:124-141, 195-199` | When two distinct identities collide on a 31-bit ID, `plannedById.remove(token.notificationId)` evicts Candidate A and sets `hasCollisionError = true` (`isSuccess = false`), while keeping non-colliding Candidate C in `desiredNotifications` and emitting `idCollision` only for Candidate B. A reconciler ignoring `isSuccess` could cancel Candidate A's previously scheduled OS notification. | **Mandatory in Batch C (or before):** Enforce fail-closed abort in `NotificationReconciler` when `!planResult.isSuccess` (no schedule/cancel on collision). Optionally emit `idCollision` for evicted Candidate A too and add a mixed colliding + non-colliding batch test. |
| **F-02** | **Low** | `lib/features/notifications/domain/services/notification_fingerprint.dart:9-35, 94-105` | `NotificationFingerprintInput` omits `logicalVariant` (present on `NotificationLogicalIdentity`). Distinct variants already obtain distinct `notificationId`s and `logicalKey`s (both inside `NotificationPayload`), so no overwrite occurs, though including `logicalVariant` in the fingerprint tuple makes metadata self-contained. | Optional cleanup when Batch A/B polish runs; non-blocking because `logicalKey` and `notificationId` already separate variants. |
| **F-03** | **Low** | `lib/features/notifications/domain/entities/notification_preferences.dart:1` (imported by `notification_quiet_hours_policy.dart:5`, `notification_candidate_resolver.dart:5`, `notification_planner.dart:4`) | All 10 new Batch A files have zero Flutter UI or plugin imports, but importing Phase 6.1's `NotificationPreferences` transitively pulls `package:flutter/foundation.dart` → `dart:ui`, preventing pure Dart VM `dart run` execution without Flutter test runner. | Informational / non-blocking (`flutter test` runs cleanly; replace `@immutable` with `package:meta/meta.dart` only if pure-Dart CLI execution is later desired). |
| **F-04** | **Low** | `test/features/notifications/domain/*_test.dart` | Missing edge-case assertions: `maxPlatformId + 1` (`2147483648`), `NotificationLogicalIdentity` bounds, `NotificationFingerprint` date/slot change, exact `256` vs `257` UTF-8 payload byte boundary + float `1.0` version + `\u000a` escape, fall-back `ambiguous` exact UTC offset/millis pin (`notification_quiet_hours_policy_test.dart:259-271`), same-day end boundary, non-zero `reminderOffsetMinutes`, deadline/pause-nudge rejection branches, and mixed-batch collision test. | Add these boundary regression cases before Phase 6.2 final closure (non-blocking for starting Batch B). |

---

## 9. Final Verdict

**ACCEPTED WITH CONDITIONS**

Batch A is ready for owner authorization of **Batch B** (`NotificationPlatformAdapter` pending-descriptor extension and data-side defensive mapping tests), with **F-01** tracked as a mandatory fail-closed requirement for Batch C reconciliation and **F-02..F-04** tracked for pre-closure cleanup.
