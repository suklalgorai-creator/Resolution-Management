# Windows & Android SQLite Disk I/O (`SqliteException(778)`) — Root-Cause Investigation

**Date:** 2026-12-06  
**Investigation Mode:** Strictly read-only (zero modifications to source code, tests, dependencies, preferences, Drift schema/migrations, or database files)  
**Verdicts:**
- **Root Cause (Overall):** **ROOT CAUSE CONFIRMED**
- **Windows:** **CONFIRMED ISSUE**
- **Android:** **UNVERIFIED** (no physical Android device or AVD emulator attached on host; static/codebase findings documented separately in Section 12)

---

## 1. Exact Failing Execution Flow

1. **App Launch & Startup Sync (`lib/main.dart:10-31`, `lib/app/app.dart:25-38`):**
   - `main()` initializes `FlutterTimezoneService` and `SharedPreferencesAppPreferencesStore` (succeeds on Windows, writing `%APPDATA%\com.resolutionassistant\resolution_assistant\shared_preferences.json`), then mounts `ResolutionAssistantApp`.
   - `_ResolutionAssistantAppState.initState()` schedules a microtask calling `appSyncControllerProvider.notifier.triggerStartupSync()`.
   - `AppSyncController._executeSync` (`lib/app/sync/app_sync_controller.dart:74-128`) resolves `rolloverMissedTasksProvider` → `DailyAccountabilityLocalDataSource` → `appDatabaseProvider` (`lib/core/database/database_provider.dart:6-10`) → singleton `AppDatabase()`.
2. **Lazy Database Open (`lib/core/database/app_database.dart:34-77, 375-377`):**
   - `AppDatabase._openConnection()` calls `driftDatabase(name: 'resolution_assistant')` (`drift_flutter: 0.3.1`) with default options (`DriftNativeOptions? native == null`).
   - `driftDatabase` returns `DatabaseConnection.delayed(...)`, resolving `getApplicationDocumentsDirectory()` (`drift_flutter-0.3.1/lib/src/native.dart:38-51`), which on Windows returns `F:\Documents\resolution_assistant.sqlite`, and opens `NativeDatabase.createBackgroundConnection(File('F:\\Documents\\resolution_assistant.sqlite'))`.
3. **First DDL Write Blocked (`lib/core/database/app_database.dart:51-55`, `app_database.g.dart:8585-8586`):**
   - Drift detects `PRAGMA user_version == 0` and invokes `MigrationStrategy.onCreate` → `m.createAll()`.
   - `resolutions` is the first table in `allSchemaEntities`, so SQLite attempts `CREATE TABLE IF NOT EXISTS resolutions (...)` and writes the rollback journal / database pages in `F:\Documents\`.
   - **Windows Defender Controlled Folder Access** (`EnableControlledFolderAccess = 1`) blocks `build\windows\x64\runner\Debug\resolution_assistant.exe` from modifying `F:\Documents\` (logged as **Windows Defender Event ID `1123`** at `2026-12-06 18:45:43` and earlier at `2026-12-04 15:21:21`).
   - Win32 write failure causes SQLite's Windows VFS to return extended error code **`778` (`SQLITE_IOERR_WRITE`)**.
   - `AppSyncController` catches the error (`app_sync_controller.dart:102-125`), reports it to `FlutterError.reportError`, and keeps the app running on `/onboarding` with an uninitialized (`0`-byte) database.
4. **Onboarding Save Failure (`lib/features/onboarding/presentation/providers/onboarding_providers.dart:199-300`):**
   - When the user clicks Save & Continue on the Resolution step, `saveResolutionAndContinue()` first writes `app.onboarding_draft_resolution_id` to `shared_preferences.json` (`%APPDATA%`, **succeeds**).
   - It then calls `persistOnboardingResolution(...)` → `repo.getById(...)` / `createOrSaveDraft(...)` on the same `AppDatabase` singleton.
   - Because `onCreate` failed earlier and `user_version` is still `0`, Drift retries `m.createAll()` (`CREATE TABLE IF NOT EXISTS resolutions (...)`), hits the exact same Controlled Folder Access block on `F:\Documents\`, throws `SqliteException(778)`, swallows the subsequent `repo.getById` retry in `catch`, and sets `resolutionError` at `onboarding_providers.dart:295`:
     `'Could not save your resolution before committing ($error). Please try again.'`

---

## 2. Database Implementation and SQLite Runtime Details

- **Packages (`pubspec.lock`):**
  - `drift: 2.34.4`
  - `drift_flutter: 0.3.1`
  - `sqlite3: 3.5.2` (Dart Native Assets hook `sqlite3-3.5.2/hook/build.dart`, `DynamicLoadingBundled()`)
  - `sqlite3_flutter_libs: 0.6.0+eol` (empty stub package — intentionally a no-op under `sqlite3` `3.x`)
  - `path_provider: 2.1.6` / `path_provider_windows: 2.3.0` / `path_provider_android: 2.3.1`
- **Windows Native SQLite Binary:**
  - Verified present in `build\windows\x64\runner\Debug\sqlite3.dll` (`1,709,056` bytes) and mapped in `build\windows\x64\runner\Debug\native_assets.json` (`"package:sqlite3/src/ffi/libsqlite3.g.dart":["absolute","F:\\Desktop\\Sukal Projects\\Resolution Management\\build\\native_assets\\windows\\sqlite3.dll"]`).
  - SQLite loads cleanly via Dart FFI; the failure is **not** a missing or incompatible DLL.
- **SQLite PRAGMAs & Journal Mode:**
  - `AppDatabase.beforeOpen` runs only `PRAGMA foreign_keys = ON;`.
  - Neither `AppDatabase` nor `driftDatabase` enables `WAL` (`PRAGMA journal_mode = WAL;`) or sets `busy_timeout`, so SQLite runs in default **`DELETE` rollback-journal mode** (confirmed by `F:\Documents\resolution_assistant.sqlite-journal` on disk).
- **Temp Directory:**
  - `drift_flutter` configures `sqlite3.tempDirectory = getTemporaryDirectory().path` (`GetTempPath()` on Windows), not `F:\Documents\`.

---

## 3. Resolved Database Path and Directory Behavior

- `driftDatabase(name: 'resolution_assistant')` resolves `getApplicationDocumentsDirectory()` via `PathProviderWindows.getPath(WindowsKnownFolder.Documents)` (`path_provider_windows-2.3.0/lib/src/path_provider_windows_real.dart:123-157`).
- Observed Windows `MyDocuments` known folder on this host: **`F:\Documents`**.
- Observed files in `F:\Documents` (inspected read-only):
  - `F:\Documents\resolution_assistant.sqlite` — `0` bytes (`Archive`, `LastWriteTime: 04-12-2026 15:21:15`)
  - `F:\Documents\resolution_assistant.sqlite-journal` — `0` bytes (`Archive`, `LastWriteTime: 04-12-2026 15:21:16`)
- Contrast with `shared_preferences_windows` (`2.4.1`), which uses `getApplicationSupportPath()` (`WindowsKnownFolder.RoamingAppData\com.resolutionassistant\resolution_assistant`) and successfully persisted:
  - `C:\Users\Suklal Gorai\AppData\Roaming\com.resolutionassistant\resolution_assistant\shared_preferences.json` (`73` bytes, updated `06-12-2026`).

---

## 4. Windows Permission and File-Access Findings

- **Volume & Disk Space (`Get-Volume`):** `F:` is local fixed `NTFS`, `Healthy`, with `123,076,915,200` bytes (~114.6 GiB) free. Not a full-disk or unmounted-drive failure.
- **NTFS ACLs (`icacls`):** `F:\Documents`, `resolution_assistant.sqlite`, and `resolution_assistant.sqlite-journal` all grant `NT AUTHORITY\Authenticated Users:(I)(M)` (Modify), `Administrators:(F)`, and `SYSTEM:(F)`. (`ReadOnly` on the directory `F:\Documents` is standard Windows shell folder metadata and does not block NTFS writes.)
- **Windows Defender Controlled Folder Access (`Get-MpPreference` & Event Log):**
  - `EnableControlledFolderAccess = 1` (enabled in HKLM and `Get-MpPreference`).
  - `ControlledFolderAccessProtectedFolders` is empty (default Windows protected library folders apply, which include the user's `Documents` folder `F:\Documents\`).
  - **Direct OS Block Evidence (`Microsoft-Windows-Windows Defender/Operational`, Event ID `1123`):**
    - `2026-12-04 15:21:21` (6s after `0`-byte `.sqlite` creation): `F:\Desktop\Sukal Projects\Resolution Management\build\windows\x64\runner\Debug\resolution_assistant.exe has been blocked from modifying F:\Documents\ by Controlled Folder Access.`
    - `2026-12-06 18:45:43`: Identical Event ID `1123` block when `resolution_assistant.exe` attempted to modify `F:\Documents\`.
- **Running Process:** `resolution_assistant.exe` (PID `14588`) was observed running during investigation; even without a second process, Controlled Folder Access alone blocks every write attempt by the debug executable into `F:\Documents\`.

---

## 5. Connection Lifecycle and Initialization Findings

- Only **one** `AppDatabase()` instantiation exists in `lib/` (`lib/core/database/database_provider.dart:7`), managed as a Riverpod singleton `appDatabaseProvider` with `ref.onDispose(db.close)`.
- Because `AppDatabase` uses `DatabaseConnection.delayed(...)` + `NativeDatabase.createBackgroundConnection(...)`, opening is deferred until the first query (`AppSyncController.triggerStartupSync()`).
- Because `onCreate` failed on startup, `PRAGMA user_version` remained `0`; subsequent calls from onboarding retry `onCreate` (`CREATE TABLE IF NOT EXISTS resolutions (...)`) and hit the exact same OS block.
- `AppSyncController` catches the startup error cleanly, whereas `OnboardingController` continues running on `/onboarding` and fails whenever persistence is attempted.

---

## 6. Relevant Error Classification and Handling Findings

- **SQLite Extended Error Code `778`:** Defined in `sqlite3-3.5.2/lib/src/constants.dart:220` as **`SQLITE_IOERR_WRITE`** (`10 | (3 << 8)`): an OS VFS write failure on disk (distinct from `SQLITE_FULL (13)` or `SQLITE_BUSY (5)`).
- **Raw Exception Exposure Defect (Privacy/Security Hygiene):**
  - `AppSyncController` (`app_sync_controller.dart:103-115`) properly reports details to `FlutterError.reportError` and maps UI text via `AppErrorMapper.toUserMessage(error)`.
  - In contrast, `OnboardingController.saveResolutionAndContinue()` (`onboarding_providers.dart:295`) surfaces `'Could not save your resolution before committing ($error). Please try again.'` and `saveHabitAndContinue()` (`onboarding_providers.dart:357`) surfaces `'Could not save your habit: $error'`, exposing raw `SqliteException(778)` and SQL `CREATE TABLE IF NOT EXISTS resolutions (...)` directly to the user.

---

## 7. Confirmed Facts vs. Hypotheses

### Confirmed Facts (Verified Directly)
1. `SqliteException(778)` is `SQLITE_IOERR_WRITE` inside SQLite's Windows VFS.
2. `AppDatabase._openConnection()` passes no `DriftNativeOptions`, causing `drift_flutter` to store `resolution_assistant.sqlite` directly inside `WindowsKnownFolder.Documents` (`F:\Documents\`).
3. `F:\Documents\resolution_assistant.sqlite` and `F:\Documents\resolution_assistant.sqlite-journal` both exist on disk at `0` bytes since `04-12-2026 15:21`.
4. Windows Defender Controlled Folder Access (`EnableControlledFolderAccess = 1`) actively blocked `resolution_assistant.exe` from modifying `F:\Documents\` on both `2026-12-04 15:21:21` and `2026-12-06 18:45:43` (`Event ID 1123`).
5. `shared_preferences.json` writes in `%APPDATA%\com.resolutionassistant\resolution_assistant\` succeed without interference.
6. `onboarding_providers.dart:295, 357` expose raw `$error` strings in user-facing UI state.

### Hypotheses (Secondary / Ruled Out)
- *Ruled out:* Missing `sqlite3.dll` (verified present and mapped in `native_assets.json`), disk full (`114.6 GiB` free), NTFS ACL denial (`Authenticated Users` has Modify), or multiple `AppDatabase()` instances in Dart code (only `database_provider.dart:7`).
- *Secondary non-triggering factor:* Default `DELETE` journal mode and `busy_timeout = 0` did not cause `778` here, though `Documents` placement also exposes the DB to OneDrive sync locks on other Windows machines even when Controlled Folder Access is off.

---

## 8. Root Cause

**ROOT CAUSE CONFIRMED:**  
`AppDatabase._openConnection()` (`lib/core/database/app_database.dart:375-377`) relies on `driftDatabase(name: 'resolution_assistant')`'s default `getApplicationDocumentsDirectory()`, which on Windows resolves to the user's protected `Documents` library folder (`F:\Documents\resolution_assistant.sqlite`). With **Windows Defender Controlled Folder Access enabled (`EnableControlledFolderAccess = 1`)**, Windows blocks the unsigned/untrusted `resolution_assistant.exe` from writing database/journal bytes into `F:\Documents\` (`Event ID 1123`), causing SQLite's Windows VFS write call to fail with **`SQLITE_IOERR_WRITE` (`778`)** during `onCreate` (`CREATE TABLE IF NOT EXISTS resolutions (...)`).

---

## 9. Recommended Minimal Fix (Not Implemented — Awaiting Owner Approval)

1. **Windows/Desktop Database Directory Override (Preserve Android Path Unchanged):**
   - In `AppDatabase._openConnection()`, keep Android using the existing `driftDatabase(name: 'resolution_assistant')` directory (`getApplicationDocumentsDirectory()` → `app_flutter/resolution_assistant.sqlite`), and on Windows (or desktop `Platform.isWindows || Platform.isLinux`) pass `DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory)` so the Windows database lives in `%APPDATA%\com.resolutionassistant\resolution_assistant\resolution_assistant.sqlite` alongside `shared_preferences.json` (outside Controlled Folder Access and OneDrive `Documents` sync).
   - Before opening on Windows, if an existing **non-empty** legacy DB exists in `Documents` and the new support-dir DB does not yet exist, copy it safely with a backup-first check (ignoring `0`-byte orphaned artifacts like the current `0`-byte file).
2. **Sanitize Onboarding Error Messages:**
   - Replace raw `$error` interpolation in `onboarding_providers.dart:295, 357` with `AppErrorMapper.toUserMessage(error, fallback: ...)` and report the raw exception/stack trace only via `FlutterError.reportError` (matching `AppSyncController`).

---

## 10. Data-Loss Risks and Safe Recovery Considerations

- **Current Host Windows DB:** `F:\Documents\resolution_assistant.sqlite` and `F:\Documents\resolution_assistant.sqlite-journal` are both **`0` bytes** (`04-12-2026 15:21`), meaning **zero committed user records exist** in the Windows database. No files were deleted, modified, or reset during this investigation.
- **Recovery / Migration Safeguard:** Any future Windows path migration must **never** delete or overwrite an existing non-empty database (`lengthSync() > 0`). If a non-empty legacy DB were ever found in `Documents`, back it up before copying, verify SQLite header/integrity, and never silently discard user rows.

---

## 11. Platform Scope Summary (Windows vs. Android)

- **Windows:** **CONFIRMED ISSUE** (`Event ID 1123` Controlled Folder Access block on `F:\Documents\`, producing `SqliteException(778)` `SQLITE_IOERR_WRITE`).
- **Android:** **UNVERIFIED** at runtime (no physical Android device or AVD emulator available on this host); static/architectural analysis below.

---

## 12. Android SQLite Runtime Investigation (Separate Section)

1. **Resolved Path (`path_provider_android: 2.3.1`):**
   - `driftDatabase(name: 'resolution_assistant')` calls `getApplicationDocumentsDirectory()`, which on Android calls `Context.getDir("flutter", Context.MODE_PRIVATE)` (`path_provider_android_real.dart:36-46`) → `/data/user/0/com.resolutionassistant.resolution_assistant/app_flutter/resolution_assistant.sqlite`.
   - Note: `getApplicationSupportDirectory()` on Android maps to `Context.filesDir` (`/data/user/0/.../files`) — a **different** directory! Changing Android away from `getApplicationDocumentsDirectory()` would orphan existing users' databases.
2. **Parent Directory & Writeability:**
   - `Context.getDir("flutter", Context.MODE_PRIVATE)` is app-private internal storage created automatically by Android with owner-only read/write permissions; Controlled Folder Access does not exist on Android.
3. **Android SQLite Implementation:**
   - `sqlite3: 3.5.2` compiles/bundles `libsqlite3.so` per ABI via Dart Native Assets (`hook/build.dart`, `DynamicLoadingBundled()`, linked with `m`), avoiding OEM `libsqlite.so` version quirks; `sqlite3_flutter_libs 0.6.0+eol` is an intentional no-op stub.
   - `drift_flutter` configures `sqlite3.tempDirectory = getTemporaryDirectory().path` (`Context.cacheDir`) so SQLite never attempts `/tmp/` writes on Android.
4. **Connection Lifecycle & Concurrency:**
   - Single `appDatabaseProvider` Riverpod singleton (`database_provider.dart:6-10`) using `NativeDatabase.createBackgroundConnection`.
   - `AppSyncController` serializes startup/resume sync via `_inFlight`, `TaskGenerationCoordinator` serializes via `_serialized`, and Drift transactions use `BEGIN IMMEDIATE`.
5. **Multiple Database Instances:**
   - `shareAcrossIsolates` is `false` (default). Safe today because all DB access runs through one Flutter engine/isolate (`appDatabaseProvider`), though future WorkManager or background-notification isolates must either avoid opening `AppDatabase` concurrently or enable `shareAcrossIsolates: true`.
6. **WAL / Journal & Transactions:**
   - Default `DELETE` rollback journal mode (`PRAGMA foreign_keys = ON;` only in `beforeOpen`). Multi-table writes and `v1→v4` upgrades run inside `_db.transaction(...)`.
7. **Fresh Install, `v4` Existing, Update, Restart:**
   - Fresh install runs `onCreate` (`m.createAll()` + indexes, `user_version = 4`); existing `v4` opens directly; `v1→v3` upgrades transactionally via `onUpgrade`; `android:allowBackup="false"` prevents stale Auto Backup DB restores. (`v1–v4` tested in host `v4_migration_test.dart` using `NativeDatabase(File)`.)
8. **Low-Storage & Interrupted Writes:**
   - Low storage yields `SQLITE_FULL (13)` or `SQLITE_IOERR_*` (`10`), rolled back by the rollback journal on next open; failed `onCreate` leaves `user_version = 0` so next launch retries idempotent `CREATE TABLE IF NOT EXISTS` / `CREATE ... INDEX IF NOT EXISTS`.
9. **Process Death / Force-Stop:**
   - SQLite `BEGIN IMMEDIATE` transactions preserve ACID atomicity across process death/force-stop. `shared_preferences` writes `app.onboarding_draft_resolution_id` before DB commit, which recovers cleanly on retry because `persistOnboardingResolution` checks `repo.getById` first.
10. **Android Runtime Verification Status:**
    - `flutter devices --no-version-check` returned only `Windows`, `Chrome`, and `Edge`; `flutter emulators` found zero AVDs.
    - **Android runtime checks (fresh launch, save resolution, save habit, restart persistence, logcat inspection) are `UNVERIFIED`.**

---

## 13. Verification Required for a Future Fix

1. **Windows Desktop Runtime Verification:**
   - Launch Windows debug app **with Controlled Folder Access still enabled (`EnableControlledFolderAccess = 1`)**; verify DB opens in `%APPDATA%\com.resolutionassistant\resolution_assistant\resolution_assistant.sqlite` with `0` Defender Event ID `1123` blocks.
   - Complete onboarding resolution + habit creation, restart app, and confirm persisted records load on `/today` and `/goals`.
   - Verify sanitized error behavior (`AppErrorMapper`) when a DB write is forced to fail in unit tests (zero raw `SqliteException` or SQL strings in UI state).
2. **Android Device/Emulator Verification (`T-056`):**
   - Run non-destructive fresh install, save resolution, save habit, cold restart persistence, and `adb logcat` check on a real Android device or AVD to move Android from `UNVERIFIED` to verified.
