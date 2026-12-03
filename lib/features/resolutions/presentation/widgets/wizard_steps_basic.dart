import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../domain/entities/resolution.dart';
import '../providers/create_resolution_wizard_controller.dart';
import '../utils/resolution_display_helpers.dart';

/// Step 1: Basic Information (Title, Description, Category, Priority).
class WizardBasicInfoStep extends StatelessWidget {
  const WizardBasicInfoStep({
    super.key,
    required this.state,
    required this.notifier,
  });

  final CreationWizardState state;
  final CreationWizardNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final glass = context.glass;

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What do you want to commit to?', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            initialValue: state.title,
            maxLength: 120,
            decoration: const InputDecoration(
              labelText: 'Resolution Title *',
              hintText: 'e.g., Learn Flutter in 90 days',
              border: OutlineInputBorder(),
            ),
            onChanged: notifier.setTitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            initialValue: state.description,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
              hintText: 'Any helpful scope or context',
              border: OutlineInputBorder(),
            ),
            onChanged: notifier.setDescription,
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Category', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final cat in ResolutionCategory.values)
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.minTouchTarget,
                  ),
                  child: ChoiceChip(
                    label: Text(ResolutionDisplayHelpers.categoryLabel(cat)),
                    selected: state.category == cat,
                    onSelected: (_) => notifier.setCategory(cat),
                    selectedColor: glass.activeTone.background,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Priority (you stay in control)', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final p in ResolutionPriority.values)
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.minTouchTarget,
                  ),
                  child: ChoiceChip(
                    label: Text(ResolutionDisplayHelpers.priorityLabel(p)),
                    selected: state.priority == p,
                    onSelected: (_) => notifier.setPriority(p),
                    selectedColor: glass.activeTone.background,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Step 2: Personal Motivation ("Why it matters").
class WizardMotivationStep extends StatelessWidget {
  const WizardMotivationStep({
    super.key,
    required this.state,
    required this.notifier,
  });

  final CreationWizardState state;
  final CreationWizardNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final glass = context.glass;

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Why does this matter to you?', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Optional, private, and stored locally on your device. Returning '
            'to your "why" helps when motivation fluctuates.',
            style: textTheme.bodyMedium?.copyWith(color: glass.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            initialValue: state.motivation,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Personal Motivation (optional)',
              hintText: 'e.g., I want to build apps that solve real problems.',
              border: OutlineInputBorder(),
            ),
            onChanged: notifier.setMotivation,
          ),
        ],
      ),
    );
  }
}

/// Step 3: Duration & Timeframe (Presets, Custom End Date, Ongoing).
class WizardDurationStep extends StatelessWidget {
  const WizardDurationStep({
    super.key,
    required this.state,
    required this.notifier,
  });

  final CreationWizardState state;
  final CreationWizardNotifier notifier;

  static const _presetDurations = [7, 21, 30, 60, 90, 180, 365];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final glass = context.glass;

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Duration & Timeframe', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          ListTile(
            contentPadding: EdgeInsets.zero,
            minVerticalPadding: AppSpacing.xs,
            title: const Text('Start Date'),
            subtitle: Text(state.startDate.toIsoString()),
            trailing: const Icon(Icons.calendar_today_rounded),
            onTap: () async {
              final picked = await _pickDate(context, state.startDate);
              if (picked != null) notifier.setStartDate(picked);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Timeframe Style', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ChoiceChip(
                label: const Text('Preset'),
                selected: state.durationMode == WizardDurationMode.preset,
                onSelected: (_) =>
                    notifier.setDurationMode(WizardDurationMode.preset),
              ),
              ChoiceChip(
                label: const Text('Custom End Date'),
                selected: state.durationMode == WizardDurationMode.customDate,
                onSelected: (_) =>
                    notifier.setDurationMode(WizardDurationMode.customDate),
              ),
              ChoiceChip(
                label: const Text('Ongoing (No End Date)'),
                selected: state.durationMode == WizardDurationMode.ongoing,
                onSelected: (_) =>
                    notifier.setDurationMode(WizardDurationMode.ongoing),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (state.durationMode == WizardDurationMode.preset) ...[
            Text('Preset Durations', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final days in _presetDurations)
                  ChoiceChip(
                    label: Text('$days days'),
                    selected: state.presetDays == days,
                    onSelected: (_) => notifier.setPresetDays(days),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Planned End Date: ${state.computedEndDate?.toIsoString()}',
              style: textTheme.bodyMedium?.copyWith(color: glass.accentBlue),
            ),
          ] else if (state.durationMode == WizardDurationMode.customDate) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Planned End Date'),
              subtitle: Text(
                state.computedEndDate?.toIsoString() ?? 'Select date',
              ),
              trailing: const Icon(Icons.event_rounded),
              onTap: () async {
                final initial = state.computedEndDate ?? state.startDate;
                final picked = await _pickDate(context, initial);
                if (picked != null) notifier.setCustomEndDate(picked);
              },
            ),
          ] else ...[
            Text(
              'Ongoing resolutions track active days and consistency without '
              'a fixed deadline.',
              style: textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }

  Future<LocalDate?> _pickDate(BuildContext context, LocalDate initial) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    return picked == null ? null : LocalDate.fromDateTime(picked);
  }
}
