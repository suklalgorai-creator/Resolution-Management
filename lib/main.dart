import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/utils/clock.dart';
import 'core/utils/timezone_service.dart';
import 'features/resolutions/presentation/providers/resolution_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const timezoneService = FlutterTimezoneService();
  final initialTimezone = await timezoneService.resolveLocalIanaTimezone();
  final clock = SystemAppClock(
    initialTimezone: initialTimezone.ianaTimezone,
    initialIsFallback: initialTimezone.isFallback,
  );

  runApp(
    ProviderScope(
      overrides: [systemAppClockProvider.overrideWithValue(clock)],
      child: const ResolutionAssistantApp(),
    ),
  );
}
