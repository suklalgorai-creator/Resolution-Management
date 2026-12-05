import 'package:flutter/material.dart';

import '../../../../core/theme/liquid_glass_theme.dart';
import '../../domain/entities/habit.dart';

/// Pure UI formatting helpers for [Habit] domain models.
abstract final class HabitDisplayHelpers {
  static String statusLabel(HabitStatus status) => switch (status) {
    HabitStatus.active => 'Active',
    HabitStatus.paused => 'Paused',
    HabitStatus.archived => 'Archived',
  };

  static IconData statusIcon(HabitStatus status) => switch (status) {
    HabitStatus.active => Icons.play_circle_outline_rounded,
    HabitStatus.paused => Icons.pause_circle_outline_rounded,
    HabitStatus.archived => Icons.archive_outlined,
  };

  static StatusTone statusTone(
    HabitStatus status,
    LiquidGlassThemeExtension glass,
  ) => switch (status) {
    HabitStatus.active => glass.activeTone,
    HabitStatus.paused => glass.pausedTone,
    HabitStatus.archived => glass.archivedTone,
  };

  static String categoryLabel(HabitCategory category) => switch (category) {
    HabitCategory.healthFitness => 'Health & Fitness',
    HabitCategory.learning => 'Learning',
    HabitCategory.mindfulness => 'Mindfulness',
    HabitCategory.productivity => 'Productivity',
    HabitCategory.finance => 'Finance',
    HabitCategory.lifestyle => 'Lifestyle',
    HabitCategory.other => 'Other',
  };

  static IconData categoryIcon(HabitCategory category) => switch (category) {
    HabitCategory.healthFitness => Icons.favorite_outline_rounded,
    HabitCategory.learning => Icons.menu_book_rounded,
    HabitCategory.mindfulness => Icons.self_improvement_rounded,
    HabitCategory.productivity => Icons.bolt_rounded,
    HabitCategory.finance => Icons.savings_outlined,
    HabitCategory.lifestyle => Icons.wb_sunny_outlined,
    HabitCategory.other => Icons.repeat_rounded,
  };

  static String recurrenceSummary(Habit habit) {
    final base = switch (habit.recurrenceType) {
      HabitRecurrenceType.daily => 'Daily',
      HabitRecurrenceType.selectedWeekdays => _weekdayList(
        habit.selectedDaysMask,
      ),
      HabitRecurrenceType.customInterval =>
        'Every ${habit.intervalDays ?? 1} '
            '${(habit.intervalDays ?? 1) == 1 ? 'day' : 'days'}',
    };
    final parts = <String>[base];
    if (habit.expectedDurationMinutes != null) {
      parts.add('${habit.expectedDurationMinutes}m');
    }
    if (habit.targetQuantity != null && habit.quantityUnit != null) {
      final qty = habit.targetQuantity!;
      final qtyText = qty == qty.roundToDouble()
          ? qty.toInt().toString()
          : qty.toStringAsFixed(1);
      parts.add('$qtyText ${habit.quantityUnit}');
    }
    if (habit.remindersEnabled && habit.preferredTimeMinutes != null) {
      parts.add(_formatMinutes(habit.preferredTimeMinutes!));
    }
    return parts.join(' • ');
  }

  static String _weekdayList(int mask) {
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final chosen = <String>[
      for (var i = 0; i < 7; i++)
        if ((mask & (1 << i)) != 0) labels[i],
    ];
    return chosen.isEmpty ? 'Specific Days' : chosen.join(', ');
  }

  static String _formatMinutes(int totalMinutes) {
    final clamped = totalMinutes.clamp(0, 1439);
    final h = (clamped ~/ 60).toString().padLeft(2, '0');
    final m = (clamped % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }
}
