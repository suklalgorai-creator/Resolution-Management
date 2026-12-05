import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../../habits/domain/entities/habit.dart';
import '../../../habits/presentation/widgets/habit_recurrence_fields.dart';
import '../providers/onboarding_providers.dart';

/// Step 3 of 7: First Resolution form wired to `CreateOrSaveDraft` (`EditResolution` on edits).
class OnboardingFirstResolutionStep extends StatefulWidget {
  const OnboardingFirstResolutionStep({
    super.key,
    required this.state,
    required this.onTitleChanged,
    required this.onMotivationChanged,
    required this.onTargetKindChanged,
    required this.onTargetTextChanged,
    required this.onSaveAndContinue,
    required this.onSkip,
  });

  final OnboardingState state;
  final ValueChanged<String> onTitleChanged;
  final ValueChanged<String> onMotivationChanged;
  final ValueChanged<OnboardingTargetKind> onTargetKindChanged;
  final ValueChanged<String> onTargetTextChanged;
  final VoidCallback onSaveAndContinue;
  final VoidCallback onSkip;

  @override
  State<OnboardingFirstResolutionStep> createState() =>
      _OnboardingFirstResolutionStepState();
}

class _OnboardingFirstResolutionStepState
    extends State<OnboardingFirstResolutionStep> {
  late final TextEditingController _titleController;
  late final TextEditingController _motivationController;
  late final TextEditingController _targetController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.state.resolutionTitle,
    );
    _motivationController = TextEditingController(
      text: widget.state.resolutionMotivation,
    );
    _targetController = TextEditingController(
      text: widget.state.resolutionTargetText,
    );
  }

  @override
  void didUpdateWidget(covariant OnboardingFirstResolutionStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncText(_titleController, widget.state.resolutionTitle);
    _syncText(_motivationController, widget.state.resolutionMotivation);
    _syncText(_targetController, widget.state.resolutionTargetText);
  }

  void _syncText(TextEditingController controller, String targetText) {
    if (controller.text != targetText) {
      controller.value = TextEditingValue(
        text: targetText,
        selection: TextSelection.collapsed(offset: targetText.length),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _motivationController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;
    final s = widget.state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Set your first resolution', style: textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Start with one meaningful goal. You can add more or refine it anytime in Goals.',
          style: textTheme.bodyMedium?.copyWith(color: glass.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        LiquidGlassCard(
          accent: GlassAccent.violet,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('onboarding_resolution_title_field'),
                controller: _titleController,
                onChanged: widget.onTitleChanged,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Resolution Title',
                  hintText: 'e.g. Read 12 books this year',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const Key('onboarding_resolution_motivation_field'),
                controller: _motivationController,
                onChanged: widget.onMotivationChanged,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Why this matters (Optional)',
                  hintText: 'Stay grounded on busy days...',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Target Type', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final kind in OnboardingTargetKind.values)
                    ChoiceChip(
                      label: Text(kind.label),
                      selected: s.resolutionTargetKind == kind,
                      onSelected: (_) => widget.onTargetKindChanged(kind),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const Key('onboarding_resolution_target_field'),
                controller: _targetController,
                onChanged: widget.onTargetTextChanged,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Numeric Target',
                  suffixText: s.resolutionTargetKind.unit,
                ),
              ),
              if (s.resolutionError != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  s.resolutionError!,
                  style: textTheme.bodySmall?.copyWith(
                    color: glass.notAchievedTone.foreground,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          width: double.infinity,
          child: GlassPillButton(
            label: s.isSavingResolution ? 'Saving...' : 'Save & Continue',
            icon: Icons.arrow_forward_rounded,
            onPressed: s.isSavingResolution ? null : widget.onSaveAndContinue,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.minTouchTarget,
            ),
            child: TextButton(
              onPressed: s.isSavingResolution ? null : widget.onSkip,
              child: const Text('Skip for now'),
            ),
          ),
        ),
      ],
    );
  }
}

/// Step 4 of 7: First Habit setup using only approved frequencies
/// (`Daily`, `Selected Weekdays`, `Custom Interval`).
class OnboardingFirstHabitStep extends StatefulWidget {
  const OnboardingFirstHabitStep({
    super.key,
    required this.state,
    required this.onTitleChanged,
    required this.onRecurrenceChanged,
    required this.onToggleWeekdayBit,
    required this.onIntervalDaysChanged,
    required this.onSaveAndContinue,
    required this.onSkip,
  });

  final OnboardingState state;
  final ValueChanged<String> onTitleChanged;
  final ValueChanged<HabitRecurrenceType> onRecurrenceChanged;
  final ValueChanged<int> onToggleWeekdayBit;
  final ValueChanged<int> onIntervalDaysChanged;
  final VoidCallback onSaveAndContinue;
  final VoidCallback onSkip;

  @override
  State<OnboardingFirstHabitStep> createState() =>
      _OnboardingFirstHabitStepState();
}

class _OnboardingFirstHabitStepState extends State<OnboardingFirstHabitStep> {
  late final TextEditingController _habitTitleController;

  @override
  void initState() {
    super.initState();
    _habitTitleController = TextEditingController(
      text: widget.state.habitTitle,
    );
  }

  @override
  void didUpdateWidget(covariant OnboardingFirstHabitStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_habitTitleController.text != widget.state.habitTitle) {
      _habitTitleController.value = TextEditingValue(
        text: widget.state.habitTitle,
        selection: TextSelection.collapsed(
          offset: widget.state.habitTitle.length,
        ),
      );
    }
  }

  @override
  void dispose() {
    _habitTitleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;
    final s = widget.state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Add a supportive habit', style: textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Small recurring actions build lasting momentum.',
          style: textTheme.bodyMedium?.copyWith(color: glass.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        LiquidGlassCard(
          accent: GlassAccent.blue,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('onboarding_habit_title_field'),
                controller: _habitTitleController,
                onChanged: widget.onTitleChanged,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Habit Name',
                  hintText: 'e.g. 20 minutes of reading',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              HabitRecurrenceFields(
                recurrenceType: s.habitRecurrenceType,
                selectedDaysMask: s.habitSelectedDaysMask,
                intervalDays: s.habitIntervalDays,
                onRecurrenceChanged: widget.onRecurrenceChanged,
                onToggleWeekdayBit: widget.onToggleWeekdayBit,
                onIntervalDaysChanged: widget.onIntervalDaysChanged,
              ),
              if (s.habitError != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  s.habitError!,
                  style: textTheme.bodySmall?.copyWith(
                    color: glass.notAchievedTone.foreground,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          width: double.infinity,
          child: GlassPillButton(
            label: s.isSavingHabit ? 'Saving...' : 'Save & Continue',
            icon: Icons.arrow_forward_rounded,
            onPressed: s.isSavingHabit ? null : widget.onSaveAndContinue,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.minTouchTarget,
            ),
            child: TextButton(
              onPressed: s.isSavingHabit ? null : widget.onSkip,
              child: const Text('Skip for now'),
            ),
          ),
        ),
      ],
    );
  }
}
