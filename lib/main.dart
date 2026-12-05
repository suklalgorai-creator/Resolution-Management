import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/preferences/app_preferences.dart';
import 'core/utils/clock.dart';
import 'core/utils/timezone_service.dart';
import 'features/resolutions/presentation/providers/resolution_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const timezoneService = FlutterTimezoneService();
  final (initialTimezone, preferencesStore) = await (
    timezoneService.resolveLocalIanaTimezone(),
    SharedPreferencesAppPreferencesStore.create(),
  ).wait;
  final clock = SystemAppClock(
    initialTimezone: initialTimezone.ianaTimezone,
    initialIsFallback: initialTimezone.isFallback,
  );

  runApp(
    ProviderScope(
      overrides: [
        systemAppClockProvider.overrideWithValue(clock),
        appPreferencesStoreProvider.overrideWithValue(preferencesStore),
      ],
      child: const ResolutionAssistantApp(),
    ),
  );
}
