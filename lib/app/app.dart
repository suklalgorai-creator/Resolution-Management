import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/theme_mode_provider.dart';
import '../features/notifications/application/notification_providers.dart';
import 'router/app_router.dart';
import 'sync/app_sync_controller.dart';

class ResolutionAssistantApp extends ConsumerStatefulWidget {
  const ResolutionAssistantApp({super.key});

  @override
  ConsumerState<ResolutionAssistantApp> createState() =>
      _ResolutionAssistantAppState();
}

class _ResolutionAssistantAppState
    extends ConsumerState<ResolutionAssistantApp> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(onResume: _handleResume);
    Future.microtask(() {
      if (mounted) {
        unawaited(
          ref.read(appSyncControllerProvider.notifier).triggerStartupSync(),
        );
        unawaited(
          ref.read(notificationInitializerProvider).initializeIfNeeded(),
        );
      }
    });
  }

  Future<void> _handleResume() async {
    if (!mounted) return;
    await ref.read(appSyncControllerProvider.notifier).triggerResumeSync();
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    ref.watch(appSyncControllerProvider);

    return MaterialApp.router(
      title: 'Resolution Assistant',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
