import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/notifications/domain/entities/notification_preferences.dart';

/// Lightweight local key-value preferences abstraction (`Batch 6`, `Batch 7`,
/// and `Phase 6.1`).
///
/// Keeps UI and state providers independent of concrete storage plugins while
/// exposing durable `ThemeMode`, `onboardingCompleted`, onboarding draft recovery
/// IDs, and local notification preferences.
abstract interface class AppPreferencesStore {
  ThemeMode getThemeMode();
  Future<void> setThemeMode(ThemeMode mode);

  bool getOnboardingCompleted();
  Future<void> setOnboardingCompleted(bool completed);

  String? getOnboardingDraftResolutionId();
  Future<void> setOnboardingDraftResolutionId(String? id);

  String? getOnboardingDraftHabitId();
  Future<void> setOnboardingDraftHabitId(String? id);

  Future<void> clearOnboardingDraftIds();

  NotificationPreferences getNotificationPreferences();
  Future<void> setNotificationPreferences(NotificationPreferences preferences);
}

final appPreferencesStoreProvider = Provider<AppPreferencesStore>(
  (ref) => InMemoryAppPreferencesStore(),
);

/// Production [AppPreferencesStore] backed by [SharedPreferences].
final class SharedPreferencesAppPreferencesStore
    implements AppPreferencesStore {
  SharedPreferencesAppPreferencesStore(this._prefs);

  final SharedPreferences _prefs;

  static const String themeModeKey = 'app.theme_mode';
  static const String onboardingCompletedKey = 'app.onboarding_completed';
  static const String onboardingDraftResolutionIdKey =
      'app.onboarding_draft_resolution_id';
  static const String onboardingDraftHabitIdKey =
      'app.onboarding_draft_habit_id';
  static const String notificationsEnabledKey = 'app.notifications.enabled';
  static const String quietHoursEnabledKey =
      'app.notifications.quiet_hours_enabled';
  static const String quietHoursStartMinutesKey =
      'app.notifications.quiet_hours_start_minutes';
  static const String quietHoursEndMinutesKey =
      'app.notifications.quiet_hours_end_minutes';
  static const String lockScreenVisibilityKey =
      'app.notifications.lock_screen_visibility';

  /// Safely initializes [SharedPreferences] before `runApp`, falling back to
  /// in-memory storage if platform initialization fails.
  static Future<AppPreferencesStore> create({
    Future<SharedPreferences> Function()? instanceLoader,
  }) async {
    try {
      final prefs = await (instanceLoader ?? SharedPreferences.getInstance)();
      return SharedPreferencesAppPreferencesStore(prefs);
    } catch (_) {
      return InMemoryAppPreferencesStore();
    }
  }

  @override
  ThemeMode getThemeMode() {
    try {
      final raw = _prefs.getString(themeModeKey);
      return switch (raw) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => ThemeMode.system,
      };
    } catch (_) {
      return ThemeMode.system;
    }
  }

  @override
  Future<void> setThemeMode(ThemeMode mode) async {
    try {
      final key = switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };
      await _prefs.setString(themeModeKey, key);
    } catch (_) {
      // Fail gracefully without crashing UI.
    }
  }

  @override
  bool getOnboardingCompleted() {
    try {
      return _prefs.getBool(onboardingCompletedKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> setOnboardingCompleted(bool completed) async {
    if (!completed) {
      // Clear draft IDs BEFORE persisting false so failed cleanup never leaves
      // onboarding_completed = false alongside stale draft references.
      await clearOnboardingDraftIds();
    }
    final saved = await _prefs.setBool(onboardingCompletedKey, completed);
    if (!saved) {
      throw StateError('Unable to persist onboarding completion status.');
    }
  }

  @override
  String? getOnboardingDraftResolutionId() =>
      _readTrimmedString(onboardingDraftResolutionIdKey);

  @override
  Future<void> setOnboardingDraftResolutionId(String? id) =>
      _writeNullableString(onboardingDraftResolutionIdKey, id);

  @override
  String? getOnboardingDraftHabitId() =>
      _readTrimmedString(onboardingDraftHabitIdKey);

  @override
  Future<void> setOnboardingDraftHabitId(String? id) =>
      _writeNullableString(onboardingDraftHabitIdKey, id);

  @override
  Future<void> clearOnboardingDraftIds() async {
    Object? firstError;
    try {
      await setOnboardingDraftResolutionId(null);
    } catch (error) {
      firstError = error;
    }
    try {
      await setOnboardingDraftHabitId(null);
    } catch (error) {
      firstError ??= error;
    }
    if (firstError != null) {
      throw firstError;
    }
  }

  @override
  NotificationPreferences getNotificationPreferences() {
    return NotificationPreferences.sanitized(
      notificationsEnabled: _readBoolSafely(notificationsEnabledKey),
      quietHoursEnabled: _readBoolSafely(quietHoursEnabledKey),
      quietHoursStartMinutes: _readIntSafely(quietHoursStartMinutesKey),
      quietHoursEndMinutes: _readIntSafely(quietHoursEndMinutesKey),
      rawVisibility: _readTrimmedString(lockScreenVisibilityKey),
    );
  }

  @override
  Future<void> setNotificationPreferences(
    NotificationPreferences preferences,
  ) async {
    preferences.validateOrThrow();
    await _writeBool(notificationsEnabledKey, preferences.notificationsEnabled);
    await _writeBool(quietHoursEnabledKey, preferences.quietHoursEnabled);
    await _writeInt(
      quietHoursStartMinutesKey,
      preferences.quietHoursStartMinutes,
    );
    await _writeInt(quietHoursEndMinutesKey, preferences.quietHoursEndMinutes);
    await _writeNullableString(
      lockScreenVisibilityKey,
      preferences.lockScreenVisibility.storageKey,
    );
  }

  bool? _readBoolSafely(String key) {
    try {
      return _prefs.getBool(key);
    } catch (_) {
      return null;
    }
  }

  int? _readIntSafely(String key) {
    try {
      return _prefs.getInt(key);
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeBool(String key, bool value) async {
    final saved = await _prefs.setBool(key, value);
    if (!saved) {
      throw StateError('Unable to persist preference key "$key".');
    }
  }

  Future<void> _writeInt(String key, int value) async {
    final saved = await _prefs.setInt(key, value);
    if (!saved) {
      throw StateError('Unable to persist preference key "$key".');
    }
  }

  String? _readTrimmedString(String key) {
    try {
      final raw = _prefs.getString(key)?.trim();
      return (raw == null || raw.isEmpty) ? null : raw;
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeNullableString(String key, String? value) async {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      final removed = await _prefs.remove(key);
      if (!removed) {
        throw StateError('Unable to clear preference key "$key".');
      }
      return;
    }
    final saved = await _prefs.setString(key, trimmed);
    if (!saved) {
      throw StateError('Unable to persist preference key "$key".');
    }
  }
}

/// Deterministic in-memory [AppPreferencesStore] for widget/unit tests and
/// safe fallback if platform storage is unavailable.
final class InMemoryAppPreferencesStore implements AppPreferencesStore {
  InMemoryAppPreferencesStore({
    ThemeMode initialThemeMode = ThemeMode.system,
    bool initialOnboardingCompleted = false,
    String? initialDraftResolutionId,
    String? initialDraftHabitId,
    NotificationPreferences? initialNotificationPreferences,
  }) : _themeMode = initialThemeMode,
       _onboardingCompleted = initialOnboardingCompleted,
       _draftResolutionId = initialDraftResolutionId,
       _draftHabitId = initialDraftHabitId,
       _notificationPreferences =
           initialNotificationPreferences ?? NotificationPreferences.defaults();

  ThemeMode _themeMode;
  bool _onboardingCompleted;
  String? _draftResolutionId;
  String? _draftHabitId;
  NotificationPreferences _notificationPreferences;

  @override
  ThemeMode getThemeMode() => _themeMode;

  @override
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
  }

  @override
  bool getOnboardingCompleted() => _onboardingCompleted;

  @override
  Future<void> setOnboardingCompleted(bool completed) async {
    if (!completed) {
      await clearOnboardingDraftIds();
    }
    _onboardingCompleted = completed;
  }

  @override
  String? getOnboardingDraftResolutionId() => _draftResolutionId;

  @override
  Future<void> setOnboardingDraftResolutionId(String? id) async {
    final trimmed = id?.trim();
    _draftResolutionId = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  @override
  String? getOnboardingDraftHabitId() => _draftHabitId;

  @override
  Future<void> setOnboardingDraftHabitId(String? id) async {
    final trimmed = id?.trim();
    _draftHabitId = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  @override
  Future<void> clearOnboardingDraftIds() async {
    _draftResolutionId = null;
    _draftHabitId = null;
  }

  @override
  NotificationPreferences getNotificationPreferences() =>
      _notificationPreferences;

  @override
  Future<void> setNotificationPreferences(
    NotificationPreferences preferences,
  ) async {
    preferences.validateOrThrow();
    _notificationPreferences = NotificationPreferences.sanitized(
      notificationsEnabled: preferences.notificationsEnabled,
      quietHoursEnabled: preferences.quietHoursEnabled,
      quietHoursStartMinutes: preferences.quietHoursStartMinutes,
      quietHoursEndMinutes: preferences.quietHoursEndMinutes,
      rawVisibility: preferences.lockScreenVisibility.storageKey,
    );
  }
}
