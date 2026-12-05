import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/ambient_glass_scaffold.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../providers/create_resolution_wizard_controller.dart';
import '../widgets/wizard_review_steps.dart';
import '../widgets/wizard_schedule_step.dart';
import '../widgets/wizard_steps_basic.dart';
import '../widgets/wizard_steps_plan.dart';

/// Guided 7-step Resolution Creation Wizard (`01-prd` §6.2–§6.3).
class CreateResolutionWizardScreen extends ConsumerStatefulWidget {
  const CreateResolutionWizardScreen({super.key});

  @override
  ConsumerState<CreateResolutionWizardScreen> createState() =>
      _CreateResolutionWizardScreenState();
}

class _CreateResolutionWizardScreenState
    extends ConsumerState<CreateResolutionWizardScreen> {
  final _milestoneController = TextEditingController();

  static const _stepTitles = [
    'Basic Info',
    'Why It Matters',
    'Duration',
    'Target & Milestones',
    'Schedule',
    'Reminders',
    'Review & Activate',
  ];

  @override
  void dispose() {
    _milestoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(creationWizardProvider);
    final notifier = ref.read(creationWizardProvider.notifier);
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;

    return AmbientGlassScaffold(
      title: 'New Resolution',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.xs,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Step ${state.stepIndex + 1} of '
                          '${CreationWizardState.totalSteps}',
                          style: textTheme.labelMedium?.copyWith(
                            color: glass.accentBlue,
                          ),
                        ),
                        Text(
                          _stepTitles[state.stepIndex],
                          style: textTheme.labelLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      child: LinearProgressIndicator(
                        value:
                            (state.stepIndex + 1) /
                            CreationWizardState.totalSteps,
                        minHeight: 6,
                        backgroundColor: glass.trackBackground,
                        valueColor: AlwaysStoppedAnimation(glass.accentBlue),
                      ),
                    ),
                  ],
                ),
              ),
              if (state.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: LiquidGlassCard(
                    accent: GlassAccent.pink,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: glass.notAchievedTone.foreground,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            state.errorMessage!,
                            style: textTheme.bodyMedium?.copyWith(
                              color: glass.notAchievedTone.foreground,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: _buildStepContent(state, notifier),
                ),
              ),
              _WizardBottomBar(
                state: state,
                onBack: state.stepIndex > 0 ? notifier.previousStep : null,
                onSaveDraft: state.canSaveDraft
                    ? () => _submit(activate: false)
                    : null,
                onNext: state.stepIndex < CreationWizardState.totalSteps - 1
                    ? notifier.nextStep
                    : () => _submit(activate: true),
                isLastStep:
                    state.stepIndex == CreationWizardState.totalSteps - 1,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit({required bool activate}) async {
    final notifier = ref.read(creationWizardProvider.notifier);
    final created = await notifier.submit(activate: activate);
    if (created != null && mounted) {
      context.pop();
    }
  }

  Widget _buildStepContent(
    CreationWizardState state,
    CreationWizardNotifier notifier,
  ) {
    return switch (state.stepIndex) {
      0 => WizardBasicInfoStep(state: state, notifier: notifier),
      1 => WizardMotivationStep(state: state, notifier: notifier),
      2 => WizardDurationStep(state: state, notifier: notifier),
      3 => WizardTargetStep(
        state: state,
        notifier: notifier,
        milestoneController: _milestoneController,
      ),
      4 => WizardScheduleStep(state: state, notifier: notifier),
      5 => WizardRemindersStep(state: state, notifier: notifier),
      _ => WizardReviewStep(state: state),
    };
  }
}

class _WizardBottomBar extends StatelessWidget {
  const _WizardBottomBar({
    required this.state,
    required this.onBack,
    required this.onSaveDraft,
    required this.onNext,
    required this.isLastStep,
  });

  final CreationWizardState state;
  final VoidCallback? onBack;
  final VoidCallback? onSaveDraft;
  final VoidCallback onNext;
  final bool isLastStep;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: glass.headerGlassFill,
          border: Border(
            top: BorderSide(
              color: glass.headerBorderColor,
              width: AppSizes.glassBorderWidth,
            ),
          ),
        ),
        child: Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          alignment: WrapAlignment.spaceBetween,
          children: [
            if (onBack != null)
              GlassPillButton(
                label: 'Back',
                variant: GlassButtonVariant.secondary,
                onPressed: state.isSubmitting ? null : onBack,
              ),
            GlassPillButton(
              label: 'Save Draft',
              variant: GlassButtonVariant.secondary,
              onPressed: onSaveDraft,
            ),
            GlassPillButton(
              label: isLastStep ? 'Activate' : 'Next',
              icon: isLastStep
                  ? Icons.check_rounded
                  : Icons.arrow_forward_rounded,
              onPressed: state.isSubmitting ? null : onNext,
            ),
          ],
        ),
      ),
    );
  }
}
