import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../providers/profile_providers.dart';

/// Honest local-first storage, sync, and privacy status card (`Decision #4`).
///
/// Explicitly avoids unimplemented cloud sync, authentication, encryption-at-rest,
/// or export claims.
class ProfileStorageCard extends StatelessWidget {
  const ProfileStorageCard({super.key, required this.storageAsync});

  final AsyncValue<ProfileStorageStatus> storageAsync;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    final (dbStatusText, dbStatusColor) = storageAsync.when(
      data: (status) => status.isDatabaseReady
          ? (
              'Ready (Local SQLite v${status.schemaVersion})',
              glass.completedTone.foreground,
            )
          : ('Unavailable on device', glass.notAchievedTone.foreground),
      loading: () => ('Checking local storage...', glass.textMuted),
      error: (_, _) => ('Unable to verify', glass.notAchievedTone.foreground),
    );

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Storage & Data',
            style: textTheme.labelMedium?.copyWith(color: glass.accentViolet),
          ),
          const SizedBox(height: AppSpacing.sm),
          _StatusRow(
            label: 'Local Database',
            value: dbStatusText,
            valueColor: dbStatusColor,
          ),
          const Divider(height: AppSpacing.md),
          const _StatusRow(
            label: 'Storage Scope',
            value: 'Stored locally on this device only',
          ),
          const Divider(height: AppSpacing.md),
          const _StatusRow(
            label: 'Cloud Sync',
            value: 'Not enabled (Offline-first)',
          ),
          const Divider(height: AppSpacing.md),
          const _StatusRow(
            label: 'Account',
            value: 'Local profile (No sign-in required)',
          ),
          const Divider(height: AppSpacing.md),
          const _StatusRow(
            label: 'Encryption & Export',
            value: 'Standard SQLite (Encryption & export deferred)',
          ),
        ],
      ),
    );
  }
}

/// Application build and scope overview card.
class ProfileAppInfoCard extends StatelessWidget {
  const ProfileAppInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About App',
            style: textTheme.labelMedium?.copyWith(color: glass.textSecondary),
          ),
          const SizedBox(height: AppSpacing.sm),
          const _StatusRow(label: 'Application', value: AppMetadata.appName),
          const Divider(height: AppSpacing.md),
          const _StatusRow(label: 'Version', value: AppMetadata.versionLabel),
          const Divider(height: AppSpacing.md),
          Text(
            'Local notifications, reminders, cloud backup, and data export are '
            'deferred to later phases.',
            style: textTheme.bodySmall?.copyWith(color: glass.textMuted),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        runSpacing: 2,
        children: [
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(color: glass.textSecondary),
          ),
          Text(
            value,
            style: textTheme.labelLarge?.copyWith(
              color: valueColor ?? glass.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
