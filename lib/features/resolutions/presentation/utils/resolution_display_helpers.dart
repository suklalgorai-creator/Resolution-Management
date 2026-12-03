import 'package:flutter/material.dart';

import '../../../../core/theme/liquid_glass_theme.dart';
import '../../domain/entities/resolution.dart';
import '../../domain/entities/resolution_progress.dart';
import '../../domain/entities/resolution_schedule.dart';

/// Pure UI formatting helpers for Resolution domain models (no business rules).
abstract final class ResolutionDisplayHelpers {
  static String categoryLabel(ResolutionCategory? category) {
    return switch (category) {
      ResolutionCategory.healthFitness => 'Health & Fitness',
      ResolutionCategory.education => 'Education',
      ResolutionCategory.career => 'Career',
      ResolutionCategory.personalDevelopment => 'Personal Development',
      ResolutionCategory.finance => 'Finance',
      ResolutionCategory.relationships => 'Relationships',
      ResolutionCategory.lifestyle => 'Lifestyle',
      ResolutionCategory.other => 'Other',
      null => 'Uncategorized',
    };
  }

  static String priorityLabel(ResolutionPriority priority) {
    return switch (priority) {
      ResolutionPriority.high => 'High Priority',
      ResolutionPriority.medium => 'Medium',
      ResolutionPriority.low => 'Low',
    };
  }

  static IconData priorityIcon(ResolutionPriority priority) {
    return switch (priority) {
      ResolutionPriority.high => Icons.keyboard_double_arrow_up_rounded,
      ResolutionPriority.medium => Icons.drag_handle_rounded,
      ResolutionPriority.low => Icons.keyboard_double_arrow_down_rounded,
    };
  }

  static StatusTone priorityTone(
    ResolutionPriority priority,
    LiquidGlassThemeExtension glass,
  ) {
    return switch (priority) {
      ResolutionPriority.high => glass.notAchievedTone,
      ResolutionPriority.medium => glass.activeTone,
      ResolutionPriority.low => glass.draftTone,
    };
  }

  static String statusLabel(ResolutionStatus status) {
    return switch (status) {
      ResolutionStatus.draft => 'Draft',
      ResolutionStatus.active => 'Active',
      ResolutionStatus.paused => 'Paused',
      ResolutionStatus.completed => 'Completed',
      ResolutionStatus.notAchieved => 'Not Achieved',
      ResolutionStatus.archived => 'Archived',
    };
  }

  static IconData statusIcon(ResolutionStatus status) {
    return switch (status) {
      ResolutionStatus.draft => Icons.edit_note_rounded,
      ResolutionStatus.active => Icons.play_circle_outline_rounded,
      ResolutionStatus.paused => Icons.pause_circle_outline_rounded,
      ResolutionStatus.completed => Icons.check_circle_outline_rounded,
      ResolutionStatus.notAchieved => Icons.flag_outlined,
      ResolutionStatus.archived => Icons.archive_outlined,
    };
  }

  static StatusTone statusTone(
    ResolutionStatus status,
    LiquidGlassThemeExtension glass,
  ) {
    return switch (status) {
      ResolutionStatus.draft => glass.draftTone,
      ResolutionStatus.active => glass.activeTone,
      ResolutionStatus.paused => glass.pausedTone,
      ResolutionStatus.completed => glass.completedTone,
      ResolutionStatus.notAchieved => glass.notAchievedTone,
      ResolutionStatus.archived => glass.archivedTone,
    };
  }

  static String remainingDurationText(TimeProgressResult time) {
    if (time.isOngoing) {
      if (time.hasNotStarted) {
        return 'Starts in ${time.startsInDays} days';
      }
      return 'Day ${time.activeElapsedDays} • Ongoing';
    }
    if (time.hasNotStarted) {
      return 'Starts in ${time.startsInDays} days';
    }
    final days = time.daysUntilDeadline ?? 0;
    if (time.isPausedWithFrozenDeadline) {
      return 'Paused • Deadline frozen';
    }
    if (days > 1) return '$days days left';
    if (days == 1) return '1 day left';
    if (days == 0) return 'Due today';
    final overdue = -days;
    return overdue == 1 ? '1 day overdue' : '$overdue days overdue';
  }

  static String formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  static String targetValueLabel(TargetProgressResult target) {
    final unit = target.targetUnit ?? '';
    final achieved = formatNumber(target.achievedValue);
    final goal = formatNumber(target.targetValue ?? 0);
    final pct = (target.rawPercent ?? 0).round();
    final suffix = unit.isEmpty ? '' : ' $unit';
    return '$achieved / $goal$suffix ($pct%)';
  }

  static String scheduleSummary(ResolutionSchedule schedule) {
    final base = switch (schedule.recurrenceType) {
      RecurrenceType.daily => 'Daily',
      RecurrenceType.selectedWeekdays => _formatWeekdayMask(
        schedule.selectedDaysMask,
      ),
      RecurrenceType.weekly =>
        schedule.weeklyTargetCount != null
            ? '${schedule.weeklyTargetCount}x per week'
            : 'Weekly (${_formatWeekdayMask(schedule.selectedDaysMask)})',
      RecurrenceType.customInterval =>
        'Every ${schedule.intervalDays ?? 1} days',
    };
    if (schedule.expectedDurationMinutes != null) {
      return '$base • ${schedule.expectedDurationMinutes} min';
    }
    return base;
  }

  static String _formatWeekdayMask(int mask) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final selected = <String>[];
    for (var i = 0; i < 7; i++) {
      if ((mask & (1 << i)) != 0) {
        selected.add(names[i]);
      }
    }
    if (selected.isEmpty) return 'Custom days';
    return selected.join(', ');
  }
}
