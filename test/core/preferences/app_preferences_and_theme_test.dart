import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/preferences/app_preferences.dart';
import 'package:resolution_assistant/core/theme/theme_mode_provider.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _ThrowingPreferencesStore implements AppPreferencesStore {
  @override
  bool getOnboardingCompleted() => throw StateError('read_error');

  @override
  ThemeMode getThemeMode() => throw StateError('read_error');

  @override
  Future<void> setOnboardingCompleted(bool completed) =>
      Future.error(StateError('write_error'));

  @override
  Future<void> setThemeMode(ThemeMode mode) =>
      Future.error(StateError('write_error'));

  @override
  String? getOnboardingDraftResolutionId() => throw StateError('read_error');

  @override
  Future<void> setOnboardingDraftResolutionId(String? id) =>
      Future.error(StateError('write_error'));

  @override
  String? getOnboardingDraftHabitId() => throw StateError('read_error');

  @override
  Future<void> setOnboardingDraftHabitId(String? id) =>
      Future.error(StateError('write_error'));

  @override
  Future<void> clearOnboardingDraftIds() =>
      Future.error(StateError('cleanup_error'));

  @override
  NotificationPreferences getNotificationPreferences() =>
      throw StateError('read_error');

  @override
  Future<void> setNotificationPreferences(NotificationPreferences prefs) =>
      Future.error(StateError('write_error'));
}

void main() {
  test('SharedPreferencesAppPreferencesStore persists and restores ThemeMode '
      'across simulated restarts without initial System flash', () async {
    SharedPreferences.setMockInitialValues({});
    final store1 = await SharedPreferencesAppPreferencesStore.create();
    expect(store1.getThemeMode(), ThemeMode.system);
    expect(store1.getOnboardingCompleted(), isFalse);

    final container1 = ProviderContainer(
      overrides: [appPreferencesStoreProvider.overrideWithValue(store1)],
    );
    expect(container1.read(themeModeProvider), ThemeMode.system);

    // Switch to Dark and persist.
    container1.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
    await Future<void>.delayed(Duration.zero);
    expect(container1.read(themeModeProvider), ThemeMode.dark);
    container1.dispose();

    // Simulate cold restart with fresh store & container.
    final store2 = await SharedPreferencesAppPreferencesStore.create();
    final container2 = ProviderContainer(
      overrides: [appPreferencesStoreProvider.overrideWithValue(store2)],
    );
    expect(container2.read(themeModeProvider), ThemeMode.dark);

    // Switch to Light and persist.
    container2.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light);
    await Future<void>.delayed(Duration.zero);
    container2.dispose();

    final store3 = await SharedPreferencesAppPreferencesStore.create();
    final container3 = ProviderContainer(
      overrides: [appPreferencesStoreProvider.overrideWithValue(store3)],
    );
    expect(container3.read(themeModeProvider), ThemeMode.light);

    // Switch back to System and verify onboarding helper round-trip too.
    container3.read(themeModeProvider.notifier).setThemeMode(ThemeMode.system);
    await store3.setOnboardingCompleted(true);
    await Future<void>.delayed(Duration.zero);
    container3.dispose();

    final store4 = await SharedPreferencesAppPreferencesStore.create();
    expect(store4.getThemeMode(), ThemeMode.system);
    expect(store4.getOnboardingCompleted(), isTrue);
  });

  test(
    'ThemeModeNotifier handles write failures gracefully without crashing',
    () async {
      final container = ProviderContainer(
        overrides: [
          appPreferencesStoreProvider.overrideWithValue(
            InMemoryAppPreferencesStore(),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Replace with throwing store on write via direct wrapper check.
      final throwingContainer = ProviderContainer(
        overrides: [
          appPreferencesStoreProvider.overrideWithValue(
            _FailingWritePreferencesStore(),
          ),
        ],
      );
      addTearDown(throwingContainer.dispose);

      expect(throwingContainer.read(themeModeProvider), ThemeMode.system);
      throwingContainer
          .read(themeModeProvider.notifier)
          .setThemeMode(ThemeMode.dark);
      await Future<void>.delayed(Duration.zero);
      expect(throwingContainer.read(themeModeProvider), ThemeMode.dark);

      // Unknown stored string falls back safely to ThemeMode.system.
      SharedPreferences.setMockInitialValues({
        SharedPreferencesAppPreferencesStore.themeModeKey: 'invalid_value',
      });
      final corruptedStore =
          await SharedPreferencesAppPreferencesStore.create();
      expect(corruptedStore.getThemeMode(), ThemeMode.system);
      expect(() => _ThrowingPreferencesStore(), returnsNormally);
    },
  );

  test(
    'SharedPreferencesAppPreferencesStore handles create failure, read exception, and setBool returning false',
    () async {
      // Simulate getBool throwing and setBool returning false via delegate.
      final faultyDelegate = _StubSharedPreferences(
        throwOnGetBool: true,
        setBoolResult: false,
      );
      final store = SharedPreferencesAppPreferencesStore(faultyDelegate);
      expect(store.getOnboardingCompleted(), isFalse);
      await expectLater(store.setOnboardingCompleted(true), throwsStateError);

      // Simulate getInstance() failing during startup initialization.
      final fallbackStore = await SharedPreferencesAppPreferencesStore.create(
        instanceLoader: () => Future.error(StateError('prefs_init_failed')),
      );
      expect(fallbackStore, isA<InMemoryAppPreferencesStore>());
      expect(fallbackStore.getOnboardingCompleted(), isFalse);
    },
  );

  test(
    'SharedPreferencesAppPreferencesStore persists, clears independently, and reports write/cleanup failures on onboarding draft IDs',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = await SharedPreferencesAppPreferencesStore.create();

      expect(store.getOnboardingDraftResolutionId(), isNull);
      expect(store.getOnboardingDraftHabitId(), isNull);

      // Write both draft IDs independently and restore across simulated restart.
      await store.setOnboardingDraftResolutionId('res-draft-1');
      await store.setOnboardingDraftHabitId('habit-draft-1');
      final restarted = await SharedPreferencesAppPreferencesStore.create();
      expect(restarted.getOnboardingDraftResolutionId(), 'res-draft-1');
      expect(restarted.getOnboardingDraftHabitId(), 'habit-draft-1');

      // Clear Resolution draft ID without affecting Habit draft ID.
      await restarted.setOnboardingDraftResolutionId(null);
      expect(restarted.getOnboardingDraftResolutionId(), isNull);
      expect(restarted.getOnboardingDraftHabitId(), 'habit-draft-1');

      // Re-seed both and clear Habit draft ID independently.
      await restarted.setOnboardingDraftResolutionId('res-draft-2');
      await restarted.setOnboardingDraftHabitId(null);
      expect(restarted.getOnboardingDraftResolutionId(), 'res-draft-2');
      expect(restarted.getOnboardingDraftHabitId(), isNull);

      // Clear both together.
      await restarted.setOnboardingDraftHabitId('habit-draft-2');
      await restarted.clearOnboardingDraftIds();
      expect(restarted.getOnboardingDraftResolutionId(), isNull);
      expect(restarted.getOnboardingDraftHabitId(), isNull);

      // Verify read exception recovery & write/cleanup failures on draft keys.
      final faulty = SharedPreferencesAppPreferencesStore(
        _StubSharedPreferences(
          throwOnGetString: true,
          setStringResult: false,
          removeResult: false,
        ),
      );
      expect(faulty.getOnboardingDraftResolutionId(), isNull);
      expect(faulty.getOnboardingDraftHabitId(), isNull);
      await expectLater(
        faulty.setOnboardingDraftResolutionId('r1'),
        throwsStateError,
      );
      await expectLater(
        faulty.setOnboardingDraftHabitId('h1'),
        throwsStateError,
      );
      await expectLater(faulty.clearOnboardingDraftIds(), throwsStateError);
    },
  );

  test(
    'setOnboardingCompleted(false) clears draft IDs before persisting false and preserves true state if cleanup fails',
    () async {
      // 1. Failing cleanup aborts reset before setBool(false) executes.
      final trackedFailure = _TrackedResetSharedPreferences(
        initialCompleted: true,
        failRemove: true,
      );
      final failingStore = SharedPreferencesAppPreferencesStore(trackedFailure);
      await expectLater(
        failingStore.setOnboardingCompleted(false),
        throwsStateError,
      );
      expect(trackedFailure.completedValue, isTrue);
      expect(trackedFailure.ops, [
        'remove:${SharedPreferencesAppPreferencesStore.onboardingDraftResolutionIdKey}',
        'remove:${SharedPreferencesAppPreferencesStore.onboardingDraftHabitIdKey}',
      ]);

      // 2. Successful reset clears both draft keys BEFORE writing false.
      final trackedSuccess = _TrackedResetSharedPreferences(
        initialCompleted: true,
        failRemove: false,
      );
      final okStore = SharedPreferencesAppPreferencesStore(trackedSuccess);
      await okStore.setOnboardingCompleted(false);
      expect(trackedSuccess.completedValue, isFalse);
      expect(trackedSuccess.ops, [
        'remove:${SharedPreferencesAppPreferencesStore.onboardingDraftResolutionIdKey}',
        'remove:${SharedPreferencesAppPreferencesStore.onboardingDraftHabitIdKey}',
        'setBool:${SharedPreferencesAppPreferencesStore.onboardingCompletedKey}:false',
      ]);
    },
  );
}

final class _TrackedResetSharedPreferences implements SharedPreferences {
  _TrackedResetSharedPreferences({
    required bool initialCompleted,
    required this.failRemove,
  }) : completedValue = initialCompleted;

  bool completedValue;
  final bool failRemove;
  final List<String> ops = [];

  @override
  bool? getBool(String key) => completedValue;

  @override
  Future<bool> setBool(String key, bool value) async {
    ops.add('setBool:$key:$value');
    completedValue = value;
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    ops.add('remove:$key');
    return !failRemove;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _StubSharedPreferences implements SharedPreferences {
  _StubSharedPreferences({
    this.throwOnGetBool = false,
    this.throwOnGetString = false,
    this.setBoolResult = true,
    this.setStringResult = true,
    this.removeResult = true,
  });

  final bool throwOnGetBool;
  final bool throwOnGetString;
  final bool setBoolResult;
  final bool setStringResult;
  final bool removeResult;

  @override
  bool? getBool(String key) {
    if (throwOnGetBool) throw StateError('corrupted_bool_entry');
    return null;
  }

  @override
  String? getString(String key) {
    if (throwOnGetString) throw StateError('corrupted_string_entry');
    return null;
  }

  @override
  Future<bool> setBool(String key, bool value) async => setBoolResult;

  @override
  Future<bool> setString(String key, String value) async => setStringResult;

  @override
  Future<bool> remove(String key) async => removeResult;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FailingWritePreferencesStore implements AppPreferencesStore {
  @override
  bool getOnboardingCompleted() => false;

  @override
  ThemeMode getThemeMode() => ThemeMode.system;

  @override
  Future<void> setOnboardingCompleted(bool completed) =>
      Future.error(Exception('disk_full'));

  @override
  Future<void> setThemeMode(ThemeMode mode) =>
      Future.error(Exception('disk_full'));

  @override
  String? getOnboardingDraftResolutionId() => null;

  @override
  Future<void> setOnboardingDraftResolutionId(String? id) =>
      Future.error(Exception('disk_full'));

  @override
  String? getOnboardingDraftHabitId() => null;

  @override
  Future<void> setOnboardingDraftHabitId(String? id) =>
      Future.error(Exception('disk_full'));

  @override
  Future<void> clearOnboardingDraftIds() =>
      Future.error(Exception('disk_full'));

  @override
  NotificationPreferences getNotificationPreferences() =>
      NotificationPreferences.defaults();

  @override
  Future<void> setNotificationPreferences(NotificationPreferences prefs) =>
      Future.error(Exception('disk_full'));
}
