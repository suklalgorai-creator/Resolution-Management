import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/ambient_glass_scaffold.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../providers/onboarding_providers.dart';
import '../widgets/onboarding_goal_habit_steps.dart';
import '../widgets/onboarding_intro_steps.dart';
import '../widgets/onboarding_schedule_complete_steps.dart';

/// Seven-step first-launch onboarding flow with Welcome entry screen (`0`..`7`).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(onboardingFlowProvider.select((s) => s.currentStep), (
      previous,
      next,
    ) {
      if (previous != next && _scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
    final state = ref.watch(onboardingFlowProvider);
    final controller = ref.read(onboardingFlowProvider.notifier);
    final tzInfo = ref.watch(profileTimezoneInfoProvider);
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    final stepWidget = state.isRestoringDrafts
        ? LiquidGlassCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Restoring your saved onboarding setup...',
                    style: textTheme.bodyMedium?.copyWith(
                      color: glass.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          )
        : switch (state.currentStep) {
            0 => OnboardingWelcomeStep(onGetStarted: controller.nextStep),
            1 => OnboardingProductIntroStep(onContinue: controller.nextStep),
            2 => OnboardingPersonalizationStep(
              selectedFocusAreas: state.focusAreas,
              selectedTone: state.assistantTone,
              onToggleFocusArea: controller.toggleFocusArea,
              onSelectTone: controller.setAssistantTone,
              onContinue: controller.nextStep,
            ),
            3 => OnboardingFirstResolutionStep(
              state: state,
              onTitleChanged: controller.setResolutionTitle,
              onMotivationChanged: controller.setResolutionMotivation,
              onTargetKindChanged: controller.setResolutionTargetKind,
              onTargetTextChanged: controller.setResolutionTargetText,
              onSaveAndContinue: controller.saveResolutionAndContinue,
              onSkip: controller.nextStep,
            ),
            4 => OnboardingFirstHabitStep(
              state: state,
              onTitleChanged: controller.setHabitTitle,
              onRecurrenceChanged: controller.setHabitRecurrenceType,
              onToggleWeekdayBit: controller.toggleHabitWeekdayBit,
              onIntervalDaysChanged: controller.setHabitIntervalDays,
              onSaveAndContinue: controller.saveHabitAndContinue,
              onSkip: controller.nextStep,
            ),
            5 => OnboardingOptionalScheduleStep(
              onContinue: controller.nextStep,
            ),
            6 => OnboardingTimezoneNotificationsStep(
              tzInfo: tzInfo,
              onContinue: controller.nextStep,
            ),
            _ => OnboardingSetupCompleteStep(
              savedResolutionTitle: state.savedResolutionTitle,
              savedHabitTitle: state.savedHabit?.title,
              timezoneId: tzInfo.ianaIdentifier,
              isCompleting: state.isCompleting,
              onGoToToday: controller.finishOnboarding,
            ),
          };

    return AmbientGlassScaffold(
      body: Column(
        children: [
          _OnboardingTopBar(
            canGoBack: state.currentStep > 0 && !state.isCompleting,
            canSkip: !state.isCompleting,
            onBack: controller.previousStep,
            onSkip: controller.finishOnboarding,
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.xl,
                  ),
                  children: [
                    if (state.currentStep > 0) ...[
                      _StepProgressHeader(step: state.currentStep),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    if (state.completionError != null) ...[
                      LiquidGlassCard(
                        accent: GlassAccent.pink,
                        child: Text(
                          state.completionError!,
                          style: textTheme.bodySmall?.copyWith(
                            color: glass.notAchievedTone.foreground,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    KeyedSubtree(
                      key: ValueKey<int>(state.currentStep),
                      child: stepWidget,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingTopBar extends StatelessWidget {
  const _OnboardingTopBar({
    required this.canGoBack,
    required this.canSkip,
    required this.onBack,
    required this.onSkip,
  });

  final bool canGoBack;
  final bool canSkip;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: glass.headerGlassFill,
        border: Border(
          bottom: BorderSide(
            color: glass.headerBorderColor,
            width: AppSizes.glassBorderWidth,
          ),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: AppSizes.minTouchTarget,
            height: AppSizes.minTouchTarget,
            child: canGoBack
                ? IconButton(
                    tooltip: 'Back',
                    onPressed: onBack,
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.accentOrange,
                    ),
                  )
                : null,
          ),
          Expanded(
            child: Text(
              'Resolution Assistant',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppSizes.minTouchTarget,
              minHeight: AppSizes.minTouchTarget,
            ),
            child: TextButton(
              onPressed: canSkip ? onSkip : null,
              child: const Text('Skip'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepProgressHeader extends StatelessWidget {
  const _StepProgressHeader({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    const total = OnboardingState.totalNumberedSteps;
    final clamped = step.clamp(1, total);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step $clamped of $total',
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: AppColors.accentOrange),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            for (var i = 1; i <= total; i++) ...[
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    color: i <= clamped
                        ? (i == clamped
                              ? AppColors.accentOrange
                              : glass.accentViolet)
                        : glass.trackBackground,
                  ),
                ),
              ),
              if (i < total) const SizedBox(width: 4),
            ],
          ],
        ),
      ],
    );
  }
}
