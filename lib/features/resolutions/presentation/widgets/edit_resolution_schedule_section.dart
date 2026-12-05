import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../domain/entities/resolution_schedule.dart';

/// Schedule cadence, duration, and reminder sub-form for [showEditResolutionSheet].
class EditResolutionScheduleSection extends StatelessWidget {
  const EditResolutionScheduleSection({
    super.key,
    required this.recurrenceType,
    required this.selectedDaysMask,
    required this.weeklyTargetCount,
    required this.intervalDays,
    required this.durationController,
    required this.remindersEnabled,
    required this.onRecurrenceChanged,
    required this.onToggleWeekdayBit,
    required this.onWeeklyTargetChanged,
    required this.onIntervalDaysChanged,
    required this.onRemindersChanged,
  });

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  final RecurrenceType recurrenceType;
  final int selectedDaysMask;
  final int weeklyTargetCount;
  final int intervalDays;
  final TextEditingController durationController;
  final bool remindersEnabled;
  final ValueChanged<RecurrenceType> onRecurrenceChanged;
  final ValueChanged<int> onToggleWeekdayBit;
  final ValueChanged<int> onWeeklyTargetChanged;
  final ValueChanged<int> onIntervalDaysChanged;
  final ValueChanged<bool> onRemindersChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            ChoiceChip(
              label: const Text('Daily'),
              selected: recurrenceType == RecurrenceType.daily,
              onSelected: (_) => onRecurrenceChanged(RecurrenceType.daily),
            ),
            ChoiceChip(
              label: const Text('Weekdays'),
              selected: recurrenceType == RecurrenceType.selectedWeekdays,
              onSelected: (_) =>
                  onRecurrenceChanged(RecurrenceType.selectedWeekdays),
            ),
            ChoiceChip(
              label: const Text('Weekly Target'),
              selected: recurrenceType == RecurrenceType.weekly,
              onSelected: (_) => onRecurrenceChanged(RecurrenceType.weekly),
            ),
            ChoiceChip(
              label: const Text('Every N Days'),
              selected: recurrenceType == RecurrenceType.customInterval,
              onSelected: (_) =>
                  onRecurrenceChanged(RecurrenceType.customInterval),
            ),
          ],
        ),
        if (recurrenceType == RecurrenceType.selectedWeekdays) ...[
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (var i = 0; i < 7; i++)
                FilterChip(
                  label: Text(_weekdays[i]),
                  selected: (selectedDaysMask & (1 << i)) != 0,
                  onSelected: (_) => onToggleWeekdayBit(1 << i),
                ),
            ],
          ),
        ] else if (recurrenceType == RecurrenceType.weekly)
          Row(
            children: [
              Expanded(child: Text('$weeklyTargetCount times per week')),
              IconButton(
                onPressed: weeklyTargetCount > 1
                    ? () => onWeeklyTargetChanged(weeklyTargetCount - 1)
                    : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              IconButton(
                onPressed: () => onWeeklyTargetChanged(weeklyTargetCount + 1),
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          )
        else if (recurrenceType == RecurrenceType.customInterval)
          Row(
            children: [
              Expanded(child: Text('Every $intervalDays days')),
              IconButton(
                onPressed: intervalDays > 1
                    ? () => onIntervalDaysChanged(intervalDays - 1)
                    : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              IconButton(
                onPressed: () => onIntervalDaysChanged(intervalDays + 1),
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: durationController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Expected Session Duration (min, optional)',
            border: OutlineInputBorder(),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Local Schedule Reminders'),
          value: remindersEnabled,
          onChanged: onRemindersChanged,
        ),
      ],
    );
  }
}
