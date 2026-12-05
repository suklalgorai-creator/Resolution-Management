import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_status_badge.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../providers/create_resolution_wizard_controller.dart';
import '../utils/resolution_display_helpers.dart';

/// Step 6: Reminder Preferences.
class WizardRemindersStep extends StatelessWidget {
  const WizardRemindersStep({
    super.key,
    required this.state,
    required this.notifier,
  });

  final CreationWizardState state;
  final CreationWizardNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hours = (state.preferredTimeMinutes ~/ 60).toString().padLeft(2, '0');
    final mins = (state.preferredTimeMinutes % 60).toString().padLeft(2, '0');

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Reminder Preferences', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Enable schedule reminders'),
            subtitle: const Text(
              'Stored with your resolution for Notification Engine scheduling',
            ),
            value: state.remindersEnabled,
            onChanged: notifier.setRemindersEnabled,
          ),
          if (state.remindersEnabled)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Preferred Reminder Time'),
              subtitle: Text('$hours:$mins'),
              trailing: const Icon(Icons.access_time_rounded),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(
                    hour: state.preferredTimeMinutes ~/ 60,
                    minute: state.preferredTimeMinutes % 60,
                  ),
                );
                if (picked != null) {
                  notifier.setPreferredTimeMinutes(
                    picked.hour * 60 + picked.minute,
                  );
                }
              },
            ),
          const Divider(height: AppSpacing.lg),
          Text('Deadline Approaching Reminder', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final option in [null, 1, 3, 7])
                ChoiceChip(
                  label: Text(option == null ? 'Off' : '$option days before'),
                  selected: state.deadlineReminderDaysBefore == option,
                  onSelected: (_) =>
                      notifier.setDeadlineReminderDaysBefore(option),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Step 7: Review & Activate summary card.
class WizardReviewStep extends StatelessWidget {
  const WizardReviewStep({super.key, required this.state});

  final CreationWizardState state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final glass = context.glass;

    return LiquidGlassCard(
      useGradientBorder: true,
      accent: GlassAccent.blue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ready to Begin',
            style: textTheme.labelMedium?.copyWith(color: glass.accentBlue),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            state.title.trim().isEmpty ? 'Untitled Resolution' : state.title,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              GlassStatusBadge(
                label: ResolutionDisplayHelpers.categoryLabel(state.category),
                icon: Icons.category_outlined,
                tone: glass.activeTone,
              ),
              GlassStatusBadge(
                label: ResolutionDisplayHelpers.priorityLabel(state.priority),
                icon: ResolutionDisplayHelpers.priorityIcon(state.priority),
                tone: ResolutionDisplayHelpers.priorityTone(
                  state.priority,
                  glass,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _ReviewRow(
            label: 'Timeframe',
            value: state.computedEndDate == null
                ? '${state.startDate.toIsoString()} • Ongoing'
                : '${state.startDate.toIsoString()} → '
                      '${state.computedEndDate!.toIsoString()}',
          ),
          if (state.hasTarget)
            _ReviewRow(
              label: 'Target',
              value:
                  '${state.targetValueText.trim()} ${state.effectiveTargetUnit}',
            ),
          if (state.milestones.isNotEmpty)
            _ReviewRow(
              label: 'Milestones',
              value: '${state.milestones.length} steps configured',
            ),
          _ReviewRow(label: 'Schedule', value: state.recurrenceType.name),
          if (state.motivation.trim().isNotEmpty)
            _ReviewRow(label: 'Why It Matters', value: state.motivation.trim()),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 112, child: Text(label, style: textTheme.bodyMedium)),
          Expanded(child: Text(value, style: textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
