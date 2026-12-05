import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../domain/entities/habit.dart';

/// Recurrence cadence & weekday/interval selector for [showHabitFormSheet].
class HabitRecurrenceFields extends StatelessWidget {
  const HabitRecurrenceFields({
    super.key,
    required this.recurrenceType,
    required this.selectedDaysMask,
    required this.intervalDays,
    required this.onRecurrenceChanged,
    required this.onToggleWeekdayBit,
    required this.onIntervalDaysChanged,
  });

  static const _weekdayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  final HabitRecurrenceType recurrenceType;
  final int selectedDaysMask;
  final int intervalDays;
  final ValueChanged<HabitRecurrenceType> onRecurrenceChanged;
  final ValueChanged<int> onToggleWeekdayBit;
  final ValueChanged<int> onIntervalDaysChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Frequency', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            ChoiceChip(
              label: const Text('Daily'),
              selected: recurrenceType == HabitRecurrenceType.daily,
              onSelected: (_) => onRecurrenceChanged(HabitRecurrenceType.daily),
            ),
            ChoiceChip(
              label: const Text('Specific Days'),
              selected: recurrenceType == HabitRecurrenceType.selectedWeekdays,
              onSelected: (_) =>
                  onRecurrenceChanged(HabitRecurrenceType.selectedWeekdays),
            ),
            ChoiceChip(
              label: const Text('Every N Days'),
              selected: recurrenceType == HabitRecurrenceType.customInterval,
              onSelected: (_) =>
                  onRecurrenceChanged(HabitRecurrenceType.customInterval),
            ),
          ],
        ),
        if (recurrenceType == HabitRecurrenceType.selectedWeekdays) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (var i = 0; i < 7; i++)
                FilterChip(
                  label: Text(_weekdayLabels[i]),
                  selected: (selectedDaysMask & (1 << i)) != 0,
                  onSelected: (_) => onToggleWeekdayBit(1 << i),
                ),
            ],
          ),
        ] else if (recurrenceType == HabitRecurrenceType.customInterval) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Repeat every $intervalDays '
                  '${intervalDays == 1 ? 'day' : 'days'}',
                  style: textTheme.titleMedium,
                ),
              ),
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
        ],
      ],
    );
  }
}
