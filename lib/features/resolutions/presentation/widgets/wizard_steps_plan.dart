import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/glass_status_badge.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../domain/entities/resolution_schedule.dart';
import '../providers/create_resolution_wizard_controller.dart';
import '../utils/resolution_display_helpers.dart';

/// Step 4: Optional Measurable Target & Milestones Checklist.
class WizardTargetStep extends StatelessWidget {
  const WizardTargetStep({
    super.key,
    required this.state,
    required this.notifier,
    required this.milestoneController,
  });

  final CreationWizardState state;
  final CreationWizardNotifier notifier;
  final TextEditingController milestoneController;

  static const _unitPresets = [
    'Sessions',
    'Hours',
    'Books',
    'Pages',
    'km',
    'Currency',
    'Custom',
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Target & Milestones (Optional)', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Set a measurable numeric target'),
            value: state.hasTarget,
            onChanged: notifier.setHasTarget,
          ),
          if (state.hasTarget) ...[
            const SizedBox(height: AppSpacing.xs),
            TextFormField(
              initialValue: state.targetValueText,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Target Value *',
                hintText: 'e.g., 20',
                border: OutlineInputBorder(),
              ),
              onChanged: notifier.setTargetValueText,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Unit', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final unit in _unitPresets)
                  ChoiceChip(
                    label: Text(unit),
                    selected: state.targetUnit == unit,
                    onSelected: (_) => notifier.setTargetUnit(unit),
                  ),
              ],
            ),
            if (state.targetUnit == 'Custom') ...[
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                initialValue: state.customUnitText,
                decoration: const InputDecoration(
                  labelText: 'Custom Unit *',
                  hintText: 'e.g., modules, chapters',
                  border: OutlineInputBorder(),
                ),
                onChanged: notifier.setCustomUnitText,
              ),
            ],
          ],
          const Divider(height: AppSpacing.xl),
          Text('Milestones Checklist (Optional)', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: milestoneController,
                  decoration: const InputDecoration(
                    labelText: 'Add milestone step',
                    hintText: 'e.g., State management',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              GlassPillButton(
                label: 'Add',
                icon: Icons.add_rounded,
                variant: GlassButtonVariant.secondary,
                onPressed: () {
                  notifier.addMilestone(milestoneController.text);
                  milestoneController.clear();
                },
              ),
            ],
          ),
          if (state.milestones.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < state.milestones.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
                title: Text(state.milestones[i]),
                trailing: IconButton(
                  tooltip: 'Remove milestone',
                  constraints: const BoxConstraints(
                    minWidth: AppSizes.minTouchTarget,
                    minHeight: AppSizes.minTouchTarget,
                  ),
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => notifier.removeMilestoneAt(i),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Step 5: Schedule Cadence.
class WizardScheduleStep extends StatelessWidget {
  const WizardScheduleStep({
    super.key,
    required this.state,
    required this.notifier,
  });

  final CreationWizardState state;
  final CreationWizardNotifier notifier;

  static const _weekdayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Schedule Cadence', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ChoiceChip(
                label: const Text('Daily'),
                selected: state.recurrenceType == RecurrenceType.daily,
                onSelected: (_) =>
                    notifier.setRecurrenceType(RecurrenceType.daily),
              ),
              ChoiceChip(
                label: const Text('Selected Weekdays'),
                selected:
                    state.recurrenceType == RecurrenceType.selectedWeekdays,
                onSelected: (_) =>
                    notifier.setRecurrenceType(RecurrenceType.selectedWeekdays),
              ),
              ChoiceChip(
                label: const Text('Weekly Target'),
                selected: state.recurrenceType == RecurrenceType.weekly,
                onSelected: (_) =>
                    notifier.setRecurrenceType(RecurrenceType.weekly),
              ),
              ChoiceChip(
                label: const Text('Every N Days'),
                selected: state.recurrenceType == RecurrenceType.customInterval,
                onSelected: (_) =>
                    notifier.setRecurrenceType(RecurrenceType.customInterval),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (state.recurrenceType == RecurrenceType.selectedWeekdays)
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (var i = 0; i < 7; i++)
                  FilterChip(
                    label: Text(_weekdayLabels[i]),
                    selected: (state.selectedDaysMask & (1 << i)) != 0,
                    onSelected: (_) => notifier.toggleWeekdayBit(1 << i),
                  ),
              ],
            )
          else if (state.recurrenceType == RecurrenceType.weekly)
            _StepperRow(
              label: 'Sessions per week: ${state.weeklyTargetCount}',
              onDecrement: () =>
                  notifier.setWeeklyTargetCount(state.weeklyTargetCount - 1),
              onIncrement: () =>
                  notifier.setWeeklyTargetCount(state.weeklyTargetCount + 1),
            )
          else if (state.recurrenceType == RecurrenceType.customInterval)
            _StepperRow(
              label: 'Repeat every ${state.intervalDays} days',
              onDecrement: () =>
                  notifier.setIntervalDays(state.intervalDays - 1),
              onIncrement: () =>
                  notifier.setIntervalDays(state.intervalDays + 1),
            ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            initialValue: state.expectedDurationText,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Expected Duration per Session (minutes, optional)',
              hintText: 'e.g., 45',
              border: OutlineInputBorder(),
            ),
            onChanged: notifier.setExpectedDurationText,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            initialValue: state.dailyQuantityText,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Daily Quantity Contribution (optional)',
              hintText: 'e.g., 5 km or 20 pages per session',
              border: OutlineInputBorder(),
            ),
            onChanged: notifier.setDailyQuantityText,
          ),
        ],
      ),
    );
  }
}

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

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String label;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.titleMedium),
        ),
        IconButton(
          constraints: const BoxConstraints(
            minWidth: AppSizes.minTouchTarget,
            minHeight: AppSizes.minTouchTarget,
          ),
          onPressed: onDecrement,
          icon: const Icon(Icons.remove_circle_outline_rounded),
        ),
        IconButton(
          constraints: const BoxConstraints(
            minWidth: AppSizes.minTouchTarget,
            minHeight: AppSizes.minTouchTarget,
          ),
          onPressed: onIncrement,
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
      ],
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
