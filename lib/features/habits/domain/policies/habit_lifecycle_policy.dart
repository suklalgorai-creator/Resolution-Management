import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/habit.dart';

/// Lifecycle policy specifically for Habits (`active`, `paused`, `archived`).
abstract final class HabitLifecyclePolicy {
  static bool canTransition({
    required HabitStatus from,
    required HabitStatus to,
  }) {
    if (from == to) return false;
    return switch (from) {
      HabitStatus.active =>
        to == HabitStatus.paused || to == HabitStatus.archived,
      HabitStatus.paused =>
        to == HabitStatus.active || to == HabitStatus.archived,
      HabitStatus.archived => to == HabitStatus.paused,
    };
  }

  static void assertTransitionAllowed({
    required HabitStatus from,
    required HabitStatus to,
  }) {
    if (!canTransition(from: from, to: to)) {
      throw InvalidLifecycleTransitionException(
        'Invalid habit transition "${from.storageKey}" -> "${to.storageKey}".',
      );
    }
  }
}
