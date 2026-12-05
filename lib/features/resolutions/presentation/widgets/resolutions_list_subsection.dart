import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/utils/app_error_mapper.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../screens/resolution_list_screen.dart';
import 'resolution_list_card.dart';

/// Async list view for the Resolutions subsection with Retry error recovery.
class ResolutionsListView extends StatelessWidget {
  const ResolutionsListView({
    super.key,
    required this.listAsync,
    required this.emptyState,
    required this.onRetry,
  });

  final AsyncValue<List<ResolutionListItemViewModel>> listAsync;
  final Widget emptyState;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;

    return listAsync.when(
      data: (items) {
        if (items.isEmpty) return emptyState;
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            104,
          ),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final item = items[index];
            return ResolutionListCard(
              resolution: item.resolution,
              timeProgress: item.timeProgress,
              targetProgress: item.targetProgress,
              isTopPriority: item.isTopPriority,
              onTap: () =>
                  context.push(AppRoutes.resolutionDetail(item.resolution.id)),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppErrorMapper.toUserMessage(
                  error,
                  fallback: 'Unable to load resolutions.',
                ),
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: glass.textSecondary),
              ),
              const SizedBox(height: AppSpacing.sm),
              GlassPillButton(
                label: 'Retry',
                icon: Icons.refresh_rounded,
                variant: GlassButtonVariant.secondary,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
