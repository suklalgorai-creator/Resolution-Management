import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/core/utils/weekday_mask.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/services/resolution_task_generator.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_pause_record.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_schedule.dart';

Resolution _makeResolution({
  String id = 'res-1',
  ResolutionStatus status = ResolutionStatus.active,
  LocalDate? startDate = const LocalDate(2026, 6, 1),
  LocalDate? endDate,
  LocalDate? firstActivatedLocalDate,
}) {
  return Resolution(
    id: id,
    title: 'Practice Piano',
    category: ResolutionCategory.personalDevelopment,
    status: status,
    startDate: startDate,
    endDate: endDate,
    firstActivatedLocalDate: firstActivatedLocalDate,
    timezone: 'Asia/Kolkata',
    targetUnit: 'minutes',
    createdAtUtcMillis: 1000,
    updatedAtUtcMillis: 1000,
  );
}

ResolutionSchedule _makeSchedule({
  String id = 'sched-1',
  String resolutionId = 'res-1',
  RecurrenceType recurrenceType = RecurrenceType.daily,
  int selectedDaysMask = WeekdayMask.allDays,
  int? intervalDays,
  LocalDate? intervalAnchorDate,
  int? weeklyTargetCount,
  LocalDate effectiveFrom = const LocalDate(2026, 6, 1),
  LocalDate? effectiveTo,
  int createdAtUtcMillis = 1000,
}) {
  return ResolutionSchedule(
    id: id,
    resolutionId: resolutionId,
    recurrenceType: recurrenceType,
    selectedDaysMask: selectedDaysMask,
    intervalDays: intervalDays,
    intervalAnchorDate: intervalAnchorDate,
    weeklyTargetCount: weeklyTargetCount,
    dailyQuantity: 30,
    effectiveFrom: effectiveFrom,
    effectiveTo: effectiveTo,
    createdAtUtcMillis: createdAtUtcMillis,
  );
}

void main() {
  const generator = ResolutionTaskGenerator();
  var seq = 0;
  String nextId() => 'task-${++seq}';

  setUp(() {
    seq = 0;
  });

  group('ResolutionTaskGenerator recurrence & boundaries', () {
    test(
      'generates daily tasks across rolling horizon respecting start & activation anchor',
      () {
        const today = LocalDate(2026, 6, 10);
        final res = _makeResolution(
          startDate: const LocalDate(2026, 6, 1),
          // Activated on June 12 -> max(startDate, firstActivatedLocalDate) = June 12
          firstActivatedLocalDate: const LocalDate(2026, 6, 12),
          endDate: const LocalDate(2026, 6, 15),
        );
        final plan = generator.generate(
          resolution: res,
          schedules: [
            _makeSchedule(effectiveFrom: const LocalDate(2026, 6, 1)),
          ],
          pauseHistory: const [],
          fromDate: today,
          toDateInclusive: today.addDays(13),
          today: today,
          timezone: 'Asia/Kolkata',
          nowUtcMillis: 5000,
          idGenerator: nextId,
        );

        expect(plan.tasks.map((t) => t.localDate), const [
          LocalDate(2026, 6, 12),
          LocalDate(2026, 6, 13),
          LocalDate(2026, 6, 14),
          LocalDate(2026, 6, 15),
        ]);
        expect(
          plan.tasks.every(
            (t) =>
                t.sourceType == ActivitySourceType.resolution &&
                t.status == DailyTaskStatus.notStarted &&
                t.timezone == 'Asia/Kolkata',
          ),
          isTrue,
        );
      },
    );

    test(
      'supports selectedWeekdays, fixed weekly, customInterval, and excludes flexible weekly',
      () {
        const monday = LocalDate(2026, 6, 15);
        final windowEnd = monday.addDays(6);

        final weekdayPlan = generator.generate(
          resolution: _makeResolution(startDate: monday),
          schedules: [
            _makeSchedule(
              recurrenceType: RecurrenceType.selectedWeekdays,
              selectedDaysMask: WeekdayMask.monday | WeekdayMask.friday,
              effectiveFrom: monday,
            ),
          ],
          pauseHistory: const [],
          fromDate: monday,
          toDateInclusive: windowEnd,
          today: monday,
          timezone: 'UTC',
          nowUtcMillis: 1000,
          idGenerator: nextId,
        );
        expect(weekdayPlan.tasks.map((t) => t.localDate), const [
          LocalDate(2026, 6, 15),
          LocalDate(2026, 6, 19),
        ]);

        final fixedWeeklyPlan = generator.generate(
          resolution: _makeResolution(startDate: monday),
          schedules: [
            _makeSchedule(
              recurrenceType: RecurrenceType.weekly,
              selectedDaysMask: WeekdayMask.wednesday,
              weeklyTargetCount: null,
              effectiveFrom: monday,
            ),
          ],
          pauseHistory: const [],
          fromDate: monday,
          toDateInclusive: windowEnd,
          today: monday,
          timezone: 'UTC',
          nowUtcMillis: 1000,
          idGenerator: nextId,
        );
        expect(fixedWeeklyPlan.tasks.map((t) => t.localDate), const [
          LocalDate(2026, 6, 17),
        ]);

        final customPlan = generator.generate(
          resolution: _makeResolution(startDate: monday),
          schedules: [
            _makeSchedule(
              recurrenceType: RecurrenceType.customInterval,
              intervalDays: 3,
              intervalAnchorDate: monday,
              effectiveFrom: monday,
            ),
          ],
          pauseHistory: const [],
          fromDate: monday,
          toDateInclusive: windowEnd,
          today: monday,
          timezone: 'UTC',
          nowUtcMillis: 1000,
          idGenerator: nextId,
        );
        expect(customPlan.tasks.map((t) => t.localDate), const [
          LocalDate(2026, 6, 15),
          LocalDate(2026, 6, 18),
          LocalDate(2026, 6, 21),
        ]);

        // Flexible weekly targets must NOT generate daily tasks.
        final flexiblePlan = generator.generate(
          resolution: _makeResolution(startDate: monday),
          schedules: [
            _makeSchedule(
              recurrenceType: RecurrenceType.weekly,
              weeklyTargetCount: 3,
              effectiveFrom: monday,
            ),
          ],
          pauseHistory: const [],
          fromDate: monday,
          toDateInclusive: windowEnd,
          today: monday,
          timezone: 'UTC',
          nowUtcMillis: 1000,
          idGenerator: nextId,
        );
        expect(flexiblePlan.tasks, isEmpty);
        expect(flexiblePlan.validSlots, isEmpty);
      },
    );

    test(
      'evaluates historical & future effective-dated schedule versions accurately',
      () {
        const today = LocalDate(2026, 6, 15);
        final v1 = _makeSchedule(
          id: 'sched-v1',
          recurrenceType: RecurrenceType.daily,
          effectiveFrom: const LocalDate(2026, 6, 1),
          effectiveTo: const LocalDate(2026, 6, 17),
        );
        final v2 = _makeSchedule(
          id: 'sched-v2',
          recurrenceType: RecurrenceType.selectedWeekdays,
          selectedDaysMask: WeekdayMask.saturday, // June 20
          effectiveFrom: const LocalDate(2026, 6, 18),
        );

        final plan = generator.generate(
          resolution: _makeResolution(startDate: const LocalDate(2026, 6, 1)),
          schedules: [v1, v2],
          pauseHistory: const [],
          fromDate: today,
          toDateInclusive: const LocalDate(2026, 6, 21),
          today: today,
          timezone: 'Asia/Kolkata',
          nowUtcMillis: 2000,
          idGenerator: nextId,
        );

        expect(
          plan.tasks.map((t) => (t.localDate, t.scheduleVersionId)),
          const [
            (LocalDate(2026, 6, 15), 'sched-v1'),
            (LocalDate(2026, 6, 16), 'sched-v1'),
            (LocalDate(2026, 6, 17), 'sched-v1'),
            (LocalDate(2026, 6, 20), 'sched-v2'),
          ],
        );
      },
    );

    test(
      'excludes resolution pause windows cleanly (before, inside, resume day, ongoing, multiple)',
      () {
        const today = LocalDate(2026, 6, 10);
        final pauses = [
          // Pause starting before window and ending on June 12 (June 10, 11 paused; June 12 active).
          const ResolutionPauseRecord(
            id: 'p-1',
            resolutionId: 'res-1',
            pausedAtUtcMillis: 1000,
            pausedLocalDate: LocalDate(2026, 6, 8),
            resumedAtUtcMillis: 2000,
            resumedLocalDate: LocalDate(2026, 6, 12),
            pausePolicy: PausePolicy.keepDeadline,
          ),
          // Second pause inside window [June 14, June 16).
          const ResolutionPauseRecord(
            id: 'p-2',
            resolutionId: 'res-1',
            pausedAtUtcMillis: 3000,
            pausedLocalDate: LocalDate(2026, 6, 14),
            resumedAtUtcMillis: 4000,
            resumedLocalDate: LocalDate(2026, 6, 16),
            pausePolicy: PausePolicy.keepDeadline,
          ),
        ];

        final plan = generator.generate(
          resolution: _makeResolution(startDate: const LocalDate(2026, 6, 1)),
          schedules: [_makeSchedule()],
          pauseHistory: pauses,
          fromDate: today,
          toDateInclusive: const LocalDate(2026, 6, 16),
          today: today,
          timezone: 'Asia/Kolkata',
          nowUtcMillis: 5000,
          idGenerator: nextId,
        );

        expect(plan.tasks.map((t) => t.localDate), const [
          LocalDate(2026, 6, 12),
          LocalDate(2026, 6, 13),
          LocalDate(2026, 6, 16),
        ]);

        // Ongoing pause while resolution status is paused -> zero tasks generated.
        final pausedResPlan = generator.generate(
          resolution: _makeResolution(status: ResolutionStatus.paused),
          schedules: [_makeSchedule()],
          pauseHistory: const [
            ResolutionPauseRecord(
              id: 'p-open',
              resolutionId: 'res-1',
              pausedAtUtcMillis: 6000,
              pausedLocalDate: LocalDate(2026, 6, 10),
              pausePolicy: PausePolicy.extendDeadline,
            ),
          ],
          fromDate: today,
          toDateInclusive: const LocalDate(2026, 6, 16),
          today: today,
          timezone: 'Asia/Kolkata',
          nowUtcMillis: 6000,
          idGenerator: nextId,
        );
        expect(pausedResPlan.tasks, isEmpty);
      },
    );

    test(
      'preserves multiple daily slots on a single local date without collapsing',
      () {
        final multiSlotGen = ResolutionTaskGenerator(
          slotCountResolver: (schedule, date) => 2,
        );
        const day = LocalDate(2026, 6, 15);
        final plan = multiSlotGen.generate(
          resolution: _makeResolution(startDate: day),
          schedules: [_makeSchedule(effectiveFrom: day)],
          pauseHistory: const [],
          fromDate: day,
          toDateInclusive: day,
          today: day,
          timezone: 'Asia/Kolkata',
          nowUtcMillis: 1000,
          idGenerator: nextId,
        );

        expect(plan.tasks.map((t) => (t.localDate, t.slotIndex)), const [
          (LocalDate(2026, 6, 15), 0),
          (LocalDate(2026, 6, 15), 1),
        ]);
        expect(plan.validSlots, {(day, 0), (day, 1)});
      },
    );
  });
}
