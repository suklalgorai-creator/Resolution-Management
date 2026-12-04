import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/core/utils/weekday_mask.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit_pause_record.dart';
import 'package:resolution_assistant/features/habits/domain/services/habit_task_generator.dart';

Habit _makeHabit({
  String id = 'hab-1',
  HabitStatus status = HabitStatus.active,
  LocalDate startDate = const LocalDate(2026, 6, 10),
  HabitRecurrenceType recurrenceType = HabitRecurrenceType.daily,
  int selectedDaysMask = WeekdayMask.allDays,
  int? intervalDays,
  LocalDate? intervalAnchorDate,
}) {
  return Habit(
    id: id,
    title: 'Hydrate',
    category: HabitCategory.healthFitness,
    status: status,
    targetQuantity: 2.0,
    quantityUnit: 'liters',
    startDate: startDate,
    recurrenceType: recurrenceType,
    selectedDaysMask: selectedDaysMask,
    intervalDays: intervalDays,
    intervalAnchorDate: intervalAnchorDate,
    preferredTimeMinutes: 480,
    expectedDurationMinutes: 5,
    timezone: 'Asia/Kolkata',
    createdAtUtcMillis: 1000,
    updatedAtUtcMillis: 1000,
  );
}

void main() {
  const generator = HabitTaskGenerator();
  var seq = 0;
  String nextId() => 'htask-${++seq}';

  setUp(() {
    seq = 0;
  });

  group('HabitTaskGenerator', () {
    test(
      'generates daily, selected weekday, and custom interval habits respecting startDate',
      () {
        const today = LocalDate(2026, 6, 10);
        const end = LocalDate(2026, 6, 16);

        final daily = generator.generate(
          habit: _makeHabit(startDate: const LocalDate(2026, 6, 14)),
          pauseHistory: const [],
          fromDate: today,
          toDateInclusive: end,
          today: today,
          timezone: 'Asia/Kolkata',
          nowUtcMillis: 2000,
          idGenerator: nextId,
        );
        expect(daily.tasks.map((t) => t.localDate), const [
          LocalDate(2026, 6, 14),
          LocalDate(2026, 6, 15),
          LocalDate(2026, 6, 16),
        ]);
        expect(
          daily.tasks.every((t) => t.sourceType == ActivitySourceType.habit),
          isTrue,
        );

        final weekdays = generator.generate(
          habit: _makeHabit(
            startDate: today,
            recurrenceType: HabitRecurrenceType.selectedWeekdays,
            selectedDaysMask: WeekdayMask.wednesday | WeekdayMask.saturday,
          ),
          pauseHistory: const [],
          fromDate: today,
          toDateInclusive: end,
          today: today,
          timezone: 'Asia/Kolkata',
          nowUtcMillis: 2000,
          idGenerator: nextId,
        );
        // 2026-06-10 is Wed, 2026-06-13 is Sat.
        expect(weekdays.tasks.map((t) => t.localDate), const [
          LocalDate(2026, 6, 10),
          LocalDate(2026, 6, 13),
        ]);

        final interval = generator.generate(
          habit: _makeHabit(
            startDate: today,
            recurrenceType: HabitRecurrenceType.customInterval,
            intervalDays: 3,
            intervalAnchorDate: const LocalDate(2026, 6, 11),
          ),
          pauseHistory: const [],
          fromDate: today,
          toDateInclusive: end,
          today: today,
          timezone: 'Asia/Kolkata',
          nowUtcMillis: 2000,
          idGenerator: nextId,
        );
        expect(interval.tasks.map((t) => t.localDate), const [
          LocalDate(2026, 6, 11),
          LocalDate(2026, 6, 14),
        ]);
      },
    );

    test('skips paused/archived habits and excludes pause windows cleanly', () {
      const today = LocalDate(2026, 6, 10);
      const end = LocalDate(2026, 6, 14);

      expect(
        generator
            .generate(
              habit: _makeHabit(status: HabitStatus.paused),
              pauseHistory: const [],
              fromDate: today,
              toDateInclusive: end,
              today: today,
              timezone: 'Asia/Kolkata',
              nowUtcMillis: 2000,
              idGenerator: nextId,
            )
            .tasks,
        isEmpty,
      );

      expect(
        generator
            .generate(
              habit: _makeHabit(status: HabitStatus.archived),
              pauseHistory: const [],
              fromDate: today,
              toDateInclusive: end,
              today: today,
              timezone: 'Asia/Kolkata',
              nowUtcMillis: 2000,
              idGenerator: nextId,
            )
            .tasks,
        isEmpty,
      );

      final resumedWithPauseWindow = generator.generate(
        habit: _makeHabit(startDate: const LocalDate(2026, 6, 1)),
        pauseHistory: const [
          HabitPauseRecord(
            id: 'hp-1',
            habitId: 'hab-1',
            pausedAtUtcMillis: 1000,
            pausedLocalDate: LocalDate(2026, 6, 10),
            resumedAtUtcMillis: 2000,
            resumedLocalDate: LocalDate(2026, 6, 13),
          ),
        ],
        fromDate: today,
        toDateInclusive: end,
        today: today,
        timezone: 'Asia/Kolkata',
        nowUtcMillis: 3000,
        idGenerator: nextId,
      );
      expect(resumedWithPauseWindow.tasks.map((t) => t.localDate), const [
        LocalDate(2026, 6, 13),
        LocalDate(2026, 6, 14),
      ]);
    });
  });
}
