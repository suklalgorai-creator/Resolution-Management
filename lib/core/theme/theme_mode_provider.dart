import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/app_preferences.dart';

/// Single source of truth for application theme mode (`Light`, `Dark`, or `System`),
/// backed by [appPreferencesStoreProvider] for cross-restart persistence.
final class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.watch(appPreferencesStoreProvider).getThemeMode();

  void setThemeMode(ThemeMode mode) {
    state = mode;
    unawaited(_persist(mode));
  }

  void toggleLightDark(Brightness currentBrightness) {
    final next = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    setThemeMode(next);
  }

  Future<void> _persist(ThemeMode mode) async {
    try {
      await ref.read(appPreferencesStoreProvider).setThemeMode(mode);
    } catch (_) {
      // Never block or crash UI if local preferences persistence fails.
    }
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
