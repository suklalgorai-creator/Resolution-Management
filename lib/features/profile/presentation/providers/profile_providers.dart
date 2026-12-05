import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/utils/timezone_service.dart';
import '../../../resolutions/presentation/providers/resolution_providers.dart';

/// Verified application build metadata matching `pubspec.yaml` (`1.0.0+1`).
abstract final class AppMetadata {
  static const String appName = 'Resolution Assistant';
  static const String versionLabel = '1.0.0 (Build 1)';
  static const String shortVersion = 'v1.0.0';
}

/// Active timezone presentation summary derived strictly from [AppClock].
final class ProfileTimezoneInfo {
  const ProfileTimezoneInfo({
    required this.ianaIdentifier,
    required this.humanLabel,
    required this.isFallback,
  });

  final String ianaIdentifier;
  final String humanLabel;
  final bool isFallback;
}

/// Honest on-device Drift/SQLite storage health status (`Decision #4`).
final class ProfileStorageStatus {
  const ProfileStorageStatus({
    required this.isDatabaseReady,
    required this.schemaVersion,
  });

  final bool isDatabaseReady;
  final int? schemaVersion;
}

final profileTimezoneInfoProvider = Provider.autoDispose<ProfileTimezoneInfo>((
  ref,
) {
  final clock = ref.watch(appClockProvider);
  final raw = clock.currentTimezoneName().trim();
  final valid = FlutterTimezoneService.isPlausibleIanaIdentifier(raw);
  final iana = valid ? raw : 'UTC';
  final isFallback =
      !valid ||
      (clock is SystemAppClock && clock.isUsingFallbackTimezone) ||
      iana == 'UTC';

  return ProfileTimezoneInfo(
    ianaIdentifier: iana,
    humanLabel: _formatHumanTimezone(iana, isFallback: isFallback),
    isFallback: isFallback,
  );
});

final profileStorageStatusProvider =
    FutureProvider.autoDispose<ProfileStorageStatus>((ref) async {
      final db = ref.watch(appDatabaseProvider);
      try {
        await db.customSelect('SELECT 1').getSingleOrNull();
        return ProfileStorageStatus(
          isDatabaseReady: true,
          schemaVersion: db.schemaVersion,
        );
      } catch (_) {
        return const ProfileStorageStatus(
          isDatabaseReady: false,
          schemaVersion: null,
        );
      }
    });

String _formatHumanTimezone(String iana, {required bool isFallback}) {
  if (iana == 'UTC') {
    return isFallback
        ? 'Coordinated Universal Time (Fallback)'
        : 'Coordinated Universal Time';
  }
  final segments = iana
      .split('/')
      .where((s) => s.isNotEmpty)
      .map((s) => s.replaceAll('_', ' '))
      .toList(growable: false);
  if (segments.isEmpty) return iana;
  return segments.join(' · ');
}
