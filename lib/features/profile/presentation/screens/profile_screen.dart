import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../core/widgets/ambient_glass_scaffold.dart';
import '../providers/profile_providers.dart';
import '../widgets/profile_cards.dart';
import '../widgets/profile_storage_card.dart';

/// Stitch-aligned Profile & Settings tab preserving local-first honesty (`Decision #4`).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final tzInfo = ref.watch(profileTimezoneInfoProvider);
    final storageAsync = ref.watch(profileStorageStatusProvider);
    final glass = context.glass;

    return AmbientGlassScaffold(
      title: 'Profile',
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.md),
          child: Center(
            child: Text(
              AppMetadata.shortVersion,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: glass.textMuted),
            ),
          ),
        ),
      ],
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              96,
            ),
            children: [
              Text(
                'Preferences',
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: glass.accentViolet),
              ),
              const SizedBox(height: AppSpacing.xs),
              const ProfileHeaderCard(),
              const SizedBox(height: AppSpacing.md),
              ProfileAppearanceCard(
                selectedMode: themeMode,
                onModeSelected: (mode) =>
                    ref.read(themeModeProvider.notifier).setThemeMode(mode),
              ),
              const SizedBox(height: AppSpacing.md),
              ProfileTimezoneCard(info: tzInfo),
              const SizedBox(height: AppSpacing.md),
              ProfileStorageCard(storageAsync: storageAsync),
              const SizedBox(height: AppSpacing.md),
              const ProfileAppInfoCard(),
            ],
          ),
        ),
      ),
    );
  }
}
