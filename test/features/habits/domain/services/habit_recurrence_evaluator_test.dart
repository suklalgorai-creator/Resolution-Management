import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/core/utils/weekday_mask.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit_pause_record.dart';
import 'package:resolution_assistant/features/habits/domain/policies/habit_lifecycle_policy.dart';
import 'package:resolution_assistant/features/habits/domain/services/habit_recurrence_evaluator.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

Habit _buildHabit({
  HabitStatus status = HabitStatus.active,
  HabitRecurrenceType recurrenceType = HabitRecurrenceType.daily,
  LocalDate? startDate,
  int selectedDaysMask = WeekdayMask.allDays,
  int? intervalDays,
  LocalDate? intervalAnchorDate,
}) {
  return Habit(
    id: 'habit-1',
    title: 'Drink Water',
    category: HabitCategory.healthFitness,
    status: status,
    startDate: startDate ?? const LocalDate(2026, 6, 1),
    recurrenceType: recurrenceType,
    selectedDaysMask: selectedDaysMask,
    intervalDays: intervalDays,
    intervalAnchorDate: intervalAnchorDate,
    timezone: 'Asia/Kolkata',
    createdAtUtcMillis: 1000,
    updatedAtUtcMillis: 1000,
  );
}

void main() {
  const evaluator = HabitRecurrenceEvaluator();
  final today = const LocalDate(2026, 6, 15);

  group('HabitLifecyclePolicy', () {
    test('permits active <-> paused <-> archived transitions', () {
      expect(
        HabitLifecyclePolicy.canTransition(
          from: HabitStatus.active,
          to: HabitStatus.paused,
        ),
        isTrue,
      );
      expect(
        HabitLifecyclePolicy.canTransition(
          from: HabitStatus.active,
          to: HabitStatus.archived,
        ),
        isTrue,
      );
      expect(
        HabitLifecyclePolicy.canTransition(
          from: HabitStatus.paused,
          to: HabitStatus.active,
        ),
        isTrue,
      );
      expect(
        HabitLifecyclePolicy.canTransition(
          from: HabitStatus.paused,
          to: HabitStatus.archived,
        ),
        isTrue,
      );
      expect(
        HabitLifecyclePolicy.canTransition(
          from: HabitStatus.archived,
          to: HabitStatus.paused,
        ),
        isTrue,
      );

      // Disallowed transitions: self-transition & archived -> active directly.
      expect(
        HabitLifecyclePolicy.canTransition(
          from: HabitStatus.active,
          to: HabitStatus.active,
        ),
        isFalse,
      );
      expect(
        () => HabitLifecyclePolicy.assertTransitionAllowed(
          from: HabitStatus.archived,
          to: HabitStatus.active,
        ),
        throwsA(isA<InvalidLifecycleTransitionException>()),
      );
    });
  });

  group('HabitRecurrenceEvaluator', () {
    test('matches daily recurrence on or after startDate', () {
      final habit = _buildHabit(startDate: const LocalDate(2026, 6, 10));

      expect(
        evaluator.isEligibleOn(
          habit: habit,
          pauseHistory: const [],
          date: const LocalDate(2026, 6, 9),
          today: today,
        ),
        isFalse,
      );
      expect(
        evaluator.isEligibleOn(
          habit: habit,
          pauseHistory: const [],
          date: const LocalDate(2026, 6, 10),
          today: today,
        ),
        isTrue,
      );
    });

    test('matches selected weekdays bitmask accurately', () {
      // 2026-06-15 is Monday.
      final monWedFri =
          WeekdayMask.monday | WeekdayMask.wednesday | WeekdayMask.friday;
      final habit = _buildHabit(
        recurrenceType: HabitRecurrenceType.selectedWeekdays,
        selectedDaysMask: monWedFri,
      );

      expect(
        evaluator.isEligibleOn(
          habit: habit,
          pauseHistory: const [],
          date: const LocalDate(2026, 6, 15), // Monday
          today: today,
        ),
        isTrue,
      );
      expect(
        evaluator.isEligibleOn(
          habit: habit,
          pauseHistory: const [],
          date: const LocalDate(2026, 6, 16), // Tuesday
          today: today,
        ),
        isFalse,
      );
      expect(
        evaluator.isEligibleOn(
          habit: habit,
          pauseHistory: const [],
          date: const LocalDate(2026, 6, 17), // Wednesday
          today: today,
        ),
        isTrue,
      );
    });

    test('matches custom interval anchored at intervalAnchorDate', () {
      final habit = _buildHabit(
        startDate: const LocalDate(2026, 6, 1),
        recurrenceType: HabitRecurrenceType.customInterval,
        intervalDays: 3,
        intervalAnchorDate: const LocalDate(2026, 6, 2),
      );

      expect(
        evaluator.isEligibleOn(
          habit: habit,
          pauseHistory: const [],
          date: const LocalDate(2026, 6, 2),
          today: today,
        ),
        isTrue,
      );
      expect(
        evaluator.isEligibleOn(
          habit: habit,
          pauseHistory: const [],
          date: const LocalDate(2026, 6, 4),
          today: today,
        ),
        isFalse,
      );
      expect(
        evaluator.isEligibleOn(
          habit: habit,
          pauseHistory: const [],
          date: const LocalDate(2026, 6, 5),
          today: today,
        ),
        isTrue,
      );
    });

    test('excludes paused/archived statuses and pause windows', () {
      final pausedHabit = _buildHabit(status: HabitStatus.paused);
      expect(
        evaluator.isEligibleOn(
          habit: pausedHabit,
          pauseHistory: const [],
          date: today,
          today: today,
        ),
        isFalse,
      );

      final activeHabit = _buildHabit(status: HabitStatus.active);
      // Closed pause [June 10, June 13): June 10..12 excluded, June 13 resumed!
      final closedPause = const HabitPauseRecord(
        id: 'hp-1',
        habitId: 'habit-1',
        pausedAtUtcMillis: 2000,
        pausedLocalDate: LocalDate(2026, 6, 10),
        resumedAtUtcMillis: 3000,
        resumedLocalDate: LocalDate(2026, 6, 13),
      );

      expect(
        evaluator.isEligibleOn(
          habit: activeHabit,
          pauseHistory: [closedPause],
          date: const LocalDate(2026, 6, 10),
          today: today,
        ),
        isFalse,
      );
      expect(
        evaluator.isEligibleOn(
          habit: activeHabit,
          pauseHistory: [closedPause],
          date: const LocalDate(2026, 6, 12),
          today: today,
        ),
        isFalse,
      );
      expect(
        evaluator.isEligibleOn(
          habit: activeHabit,
          pauseHistory: [closedPause],
          date: const LocalDate(2026, 6, 13),
          today: today,
        ),
        isTrue,
      );

      // Open pause excludes [pausedLocalDate, today].
      final openPause = const HabitPauseRecord(
        id: 'hp-2',
        habitId: 'habit-1',
        pausedAtUtcMillis: 4000,
        pausedLocalDate: LocalDate(2026, 6, 14),
      );
      expect(
        evaluator.isEligibleOn(
          habit: activeHabit,
          pauseHistory: [openPause],
          date: const LocalDate(2026, 6, 15),
          today: today,
        ),
        isFalse,
      );
    });

    test(
      'handles week/month/leap-day boundaries and invalid intervals cleanly',
      () {
        // Mid-week Wednesday start with Sunday + Monday mask across week wrap.
        final habit = _buildHabit(
          startDate: const LocalDate(2024, 2, 28), // Wed in leap year
          recurrenceType: HabitRecurrenceType.selectedWeekdays,
          selectedDaysMask: WeekdayMask.sunday | WeekdayMask.monday,
        );
        const leapToday = LocalDate(2024, 3, 5);

        expect(
          evaluator.isEligibleOn(
            habit: habit,
            pauseHistory: const [],
            date: const LocalDate(2024, 2, 29), // Thu leap day
            today: leapToday,
          ),
          isFalse,
        );
        expect(
          evaluator.isEligibleOn(
            habit: habit,
            pauseHistory: const [],
            date: const LocalDate(2024, 3, 3), // Sunday
            today: leapToday,
          ),
          isTrue,
        );
        expect(
          evaluator.isEligibleOn(
            habit: habit,
            pauseHistory: const [],
            date: const LocalDate(2024, 3, 4), // Monday
            today: leapToday,
          ),
          isTrue,
        );

        // Leap day interval recurrence anchored on Feb 29.
        final leapIntervalHabit = _buildHabit(
          startDate: const LocalDate(2024, 2, 29),
          recurrenceType: HabitRecurrenceType.customInterval,
          intervalDays: 2,
        );
        expect(
          evaluator.isEligibleOn(
            habit: leapIntervalHabit,
            pauseHistory: const [],
            date: const LocalDate(2024, 3, 2),
            today: leapToday,
          ),
          isTrue,
        );

        // Invalid custom interval safely evaluates to false.
        final invalidIntervalHabit = _buildHabit(
          recurrenceType: HabitRecurrenceType.customInterval,
          intervalDays: 0,
        );
        expect(
          evaluator.isEligibleOn(
            habit: invalidIntervalHabit,
            pauseHistory: const [],
            date: today,
            today: today,
          ),
          isFalse,
        );
      },
    );
  });
}
