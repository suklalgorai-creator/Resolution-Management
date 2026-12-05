import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/preferences/app_preferences.dart';
import 'package:resolution_assistant/features/notifications/application/notification_providers.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_preferences.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('NotificationPreferences & AppPreferencesStore', () {
    test(
      'exposes approved MVP defaults when preference keys are missing',
      () async {
        SharedPreferences.setMockInitialValues({});
        final spStore = await SharedPreferencesAppPreferencesStore.create();
        final memStore = InMemoryAppPreferencesStore();

        for (final store in <AppPreferencesStore>[spStore, memStore]) {
          final prefs = store.getNotificationPreferences();
          expect(prefs.notificationsEnabled, isFalse);
          expect(prefs.quietHoursEnabled, isTrue);
          expect(prefs.quietHoursStartMinutes, 22 * 60);
          expect(prefs.quietHoursEndMinutes, 7 * 60);
          expect(
            prefs.lockScreenVisibility,
            NotificationLockScreenVisibility.private,
          );
        }
      },
    );

    test(
      'persists and restores valid notification preferences across restarts',
      () async {
        SharedPreferences.setMockInitialValues({});
        final store1 = await SharedPreferencesAppPreferencesStore.create();

        const updated = NotificationPreferences(
          notificationsEnabled: true,
          quietHoursEnabled: false,
          quietHoursStartMinutes: 23 * 60 + 15,
          quietHoursEndMinutes: 6 * 60 + 30,
        );
        await store1.setNotificationPreferences(updated);

        final store2 = await SharedPreferencesAppPreferencesStore.create();
        final restored = store2.getNotificationPreferences();
        expect(restored, updated);
        expect(
          restored.lockScreenVisibility,
          NotificationLockScreenVisibility.private,
        );
      },
    );

    test(
      'sanitizes corrupted, out-of-range, and tampered visibility values safely',
      () async {
        SharedPreferences.setMockInitialValues({
          SharedPreferencesAppPreferencesStore.notificationsEnabledKey:
              'not_a_bool',
          SharedPreferencesAppPreferencesStore.quietHoursEnabledKey: 123,
          SharedPreferencesAppPreferencesStore.quietHoursStartMinutesKey: -5,
          SharedPreferencesAppPreferencesStore.quietHoursEndMinutesKey: 1440,
          SharedPreferencesAppPreferencesStore.lockScreenVisibilityKey:
              'public',
        });

        final store = await SharedPreferencesAppPreferencesStore.create();
        final prefs = store.getNotificationPreferences();
        expect(prefs.notificationsEnabled, isFalse);
        expect(prefs.quietHoursEnabled, isTrue);
        expect(prefs.quietHoursStartMinutes, 22 * 60);
        expect(prefs.quietHoursEndMinutes, 7 * 60);
        expect(
          prefs.lockScreenVisibility,
          NotificationLockScreenVisibility.private,
        );
      },
    );

    test('validates minute bounds on write across both store types', () async {
      SharedPreferences.setMockInitialValues({});
      final spStore = await SharedPreferencesAppPreferencesStore.create();
      final memStore = InMemoryAppPreferencesStore();

      for (final store in <AppPreferencesStore>[spStore, memStore]) {
        await expectLater(
          store.setNotificationPreferences(
            const NotificationPreferences(quietHoursStartMinutes: -1),
          ),
          throwsA(isA<DomainValidationException>()),
        );
        await expectLater(
          store.setNotificationPreferences(
            const NotificationPreferences(quietHoursEndMinutes: 1440),
          ),
          throwsA(isA<DomainValidationException>()),
        );
      }

      final updated = const NotificationPreferences(
        notificationsEnabled: true,
        quietHoursEnabled: true,
        quietHoursStartMinutes: 21 * 60,
        quietHoursEndMinutes: 8 * 60,
      );
      await memStore.setNotificationPreferences(updated);
      expect(memStore.getNotificationPreferences(), updated);
    });

    test(
      'notificationPreferencesProvider reflects updates without affecting existing prefs',
      () async {
        SharedPreferences.setMockInitialValues({
          SharedPreferencesAppPreferencesStore.themeModeKey: 'dark',
          SharedPreferencesAppPreferencesStore.onboardingCompletedKey: true,
        });
        final store = await SharedPreferencesAppPreferencesStore.create();
        final container = ProviderContainer(
          overrides: [appPreferencesStoreProvider.overrideWithValue(store)],
        );
        addTearDown(container.dispose);

        final initial = container.read(notificationPreferencesProvider);
        expect(initial.notificationsEnabled, isFalse);

        final next = initial.copyWith(
          notificationsEnabled: true,
          quietHoursStartMinutes: 22 * 60 + 30,
        );
        await container
            .read(notificationPreferencesProvider.notifier)
            .updatePreferences(next);

        expect(container.read(notificationPreferencesProvider), next);
        expect(store.getOnboardingCompleted(), isTrue);
      },
    );

    test(
      'surfaces write failure cleanly when SharedPreferences rejects write',
      () async {
        final store = SharedPreferencesAppPreferencesStore(
          _FailingWritePrefs(),
        );
        await expectLater(
          store.setNotificationPreferences(
            const NotificationPreferences(notificationsEnabled: true),
          ),
          throwsStateError,
        );
        expect(
          store.getNotificationPreferences(),
          NotificationPreferences.defaults(),
        );
      },
    );
  });
}

final class _FailingWritePrefs implements SharedPreferences {
  @override
  bool? getBool(String key) => null;

  @override
  int? getInt(String key) => null;

  @override
  String? getString(String key) => null;

  @override
  Future<bool> setBool(String key, bool value) async => false;

  @override
  Future<bool> setInt(String key, int value) async => false;

  @override
  Future<bool> setString(String key, String value) async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
