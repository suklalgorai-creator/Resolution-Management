# Phase 5.4 — Batch 0 Implementation & Verification Report
## Schema v4 Foundation (`habits.archived_local_date`)

**Project:** Resolution Assistant  
**Phase / Batch:** Phase 5.4 — Batch 0 (Schema `v4` Foundation Only)  
**Database Schema Version:** **`4`** *(upgraded from `3`)*  
**New Dependencies:** None  
**Final Status:** **`PASS WITH LIMITATIONS`** *(all host unit/database/habit/full-suite tests, build_runner, analyzer, and formatter pass cleanly; dedicated `v3_schema_snapshot.dart` / `v4_migration_test.dart` belong to Batch 5, and Android runtime + Drift `SchemaVerifier` remain `NOT VERIFIED` on Windows host)*

---

## 1. Files Changed (Strictly Batch 0 Scope)

| File | Change Summary | Line Count |
| --- | --- | ---: |
| `lib/core/database/tables/habits_table.dart` | Added nullable `archivedLocalDate` column + strengthened SQLite `CHECK` (`GLOB` + `strftime('%Y-%m-%d', ...) IS archived_local_date`) | `53` |
| `lib/core/database/app_database.dart` | Bumped `schemaVersion => 4`; added `_migrateV3ToV4()` inside `onUpgrade`'s transaction with identical `CHECK` | `369` |
| `lib/core/database/app_database.g.dart` | Regenerated via `dart run build_runner build --delete-conflicting-outputs` (`archivedLocalDate` column, `HabitRow`, `HabitsCompanion`) | Generated |
| `lib/core/utils/local_date.dart` | Added strict `^\d{4}-\d{2}-\d{2}$` `RegExp` guard in `LocalDate.parse` before calendar round-trip check | `86` |
| `lib/features/habits/domain/entities/habit.dart` | Added nullable `LocalDate? archivedLocalDate` (default `null`) and `_habitSentinel` `copyWith` clearing support | `201` |
| `lib/features/habits/data/mappers/habit_mappers.dart` | Mapped `archivedLocalDate` (`LocalDate.parse` / `.toIsoString()`) | `96` |
| `lib/features/habits/domain/validators/habit_validator.dart` | Rejected `archivedLocalDate != null` on non-archived Habits while preserving `NULL` compatibility for archived rows | `97` |
| `test/core/database/app_database_migration_test.dart` | Updated the `5` existing `PRAGMA user_version` assertions (`lines 59, 119, 446, 518, 654`) from `3` to `4` | `663` |
| `test/features/habits/data/drift_habit_repository_test.dart` | Added Batch 0 test verifying legacy `NULL`, leap-day round-trip, `copyWith(archivedLocalDate: null)`, `HabitValidator`, and SQLite `CHECK` rejections | `391` |
| `test/core/utils/local_date_test.dart` | Expanded strict `LocalDate.parse` test covering non-leap Feb 29, century non-leap `2100-02-29`, Feb 30, Apr 31, month 13/00, `+YYYY`, non-padded, and non-digit inputs | `48` |

---

## 2. Schema `v4` Changes & Migration Details

- **Column Added (`habits_table.dart`):**
  - `TextColumn get archivedLocalDate => text().nullable()();` (`archived_local_date TEXT NULL`)
  - Table constraint:
    ```sql
    CHECK (archived_local_date IS NULL OR (archived_local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' AND strftime('%Y-%m-%d', archived_local_date) IS archived_local_date))
    ```
- **Migration (`AppDatabase._migrateV3ToV4()` in `app_database.dart`):**
  - Incremented `schemaVersion` from `3` to `4`.
  - Runs `if (from < 4 && to >= 4) await _migrateV3ToV4();` inside `onUpgrade`'s existing `await transaction(() async { ... })` block.
  - Executes:
    ```sql
    ALTER TABLE "habits" ADD COLUMN "archived_local_date" TEXT NULL
    CHECK (archived_local_date IS NULL OR (archived_local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' AND strftime('%Y-%m-%d', archived_local_date) IS archived_local_date));
    ```
  - **Preservation:** `habits` is altered in-place without dropping/recreating tables, preserving existing rows (`archived_local_date` defaults to `NULL` on pre-`v4` records), existing `idx_habits_status` / `uq_habit_open_pause` indexes, and `habit_pause_history` `ON DELETE CASCADE` foreign keys.

---

## 3. `LocalDate` & Domain Validation Behavior

- `LocalDate.parse` (`local_date.dart`) enforces `RegExp(r'^\d{4}-\d{2}-\d{2}$')` prior to parsing integers and verifying exact `DateTime.utc(year, month, day)` year/month/day round-trip identity.
- Verified rejection of `'2026-02-29'`, `'2100-02-29'`, `'2026-02-30'`, `'2026-04-31'`, `'2026-13-01'`, `'2026-00-10'`, `'2026/01/01'`, `'2026-6-1'`, `'+2026-06-01'`, `' 2026-06-01'`, and `'abcd-ef-gh'`; verified acceptance of leap `'2024-02-29'`.
- `HabitValidator.validateHabit` rejects `status != HabitStatus.archived && archivedLocalDate != null` (`DomainValidationException`), while allowing `status == HabitStatus.archived && archivedLocalDate == null` for legacy `v3` archived rows.

---

## 4. Generated Code & SQL `CHECK` Parity Details

- Executed `dart run build_runner build --delete-conflicting-outputs` cleanly (`Exit 0`, `Built with build_runner/aot in 25s; wrote 255 outputs`).
- Inspected regenerated `lib/core/database/app_database.g.dart` (`$HabitsTable`, lines `6895`–`6945`, `HabitRow`, `HabitsCompanion`):
  - `archivedLocalDate` maps to column `'archived_local_date'` (`DriftSqlType.string`, `requiredDuringInsert: false`).
  - `onCreate` consumes `Habits.customConstraints` (`habits_table.dart:51`), matching `_migrateV3ToV4()` character-for-character (`GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' AND strftime('%Y-%m-%d', archived_local_date) IS archived_local_date`).

---

## 5. Verification Commands & Observed Results

| Check | Command | Observed Result |
| --- | --- | --- |
| Build Runner | `dart run build_runner build --delete-conflicting-outputs` | Exit `0` — `Built with build_runner/aot in 25s; wrote 255 outputs.` |
| Formatting | `dart format .` | Exit `0` — `Formatted 156 files (0 changed) in 2.08 seconds.` |
| Format Check | `dart format --output=none --set-exit-if-changed .` | Exit `0` — zero formatting diffs |
| Static Analysis | `flutter analyze --no-pub` | Exit `0` — `No issues found! (ran in 10.1s)` |
| Targeted Batch 0 Tests | `flutter test --timeout 30s --no-pub test/core/database/ test/features/habits/ test/core/utils/local_date_test.dart` | Exit `0` — `00:06 +25: All tests passed!` (`25` passed, `0` failed, `0` skipped) |
| Full Test Suite | `flutter test --timeout 30s --no-pub` | Exit `0` — `00:45 +116: All tests passed!` (`116` passed, `0` failed, `0` skipped) |

---

## 6. Known Limitations

1. **Batch 5 Migration Suite Deferred:** Genuine `test/core/database/v3_schema_snapshot.dart` and `test/core/database/v4_migration_test.dart` (`v3 -> v4` and forced `_migrateV3ToV4` rollback tests) belong to **Batch 5** and were intentionally not implemented in Batch 0.
2. **Host-Environment Limitations:** Android physical/emulator runtime (including bundled `sqlite3_flutter_libs` SQLite behavior of `strftime` in `CHECK` constraints) and Drift `SchemaVerifier` (`drift_dev 2.34.0` vs. `drift 2.34.4` mismatch) remain `NOT VERIFIED` on this Windows host.

---

## 7. Explicit Scope Boundary Confirmation

Confirmed that **zero Batch 1+ work was performed**:
- No Habit lifecycle use cases exist (`lib/features/habits/domain/usecases/` absent).
- No changes made to `TaskGenerationCoordinator`, `RolloverMissedTasks`, composition-root providers, or Flutter UI.
- No `v3_schema_snapshot.dart` or `v4_migration_test.dart` created.
- No changes made to `pubspec.yaml` or dependencies.

Stopping after Batch 0 and awaiting explicit user approval before starting Batch 1.
