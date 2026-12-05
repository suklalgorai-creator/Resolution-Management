import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../domain/entities/resolution_schedule.dart';
import '../providers/create_resolution_wizard_controller.dart';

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
