import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/resolutions/domain/calculators/activity_consistency_calculator.dart';
import 'package:resolution_assistant/features/resolutions/domain/calculators/milestone_progress_calculator.dart';
import 'package:resolution_assistant/features/resolutions/domain/calculators/resolution_priority_ranker.dart';
import 'package:resolution_assistant/features/resolutions/domain/calculators/target_progress_calculator.dart';
import 'package:resolution_assistant/features/resolutions/domain/calculators/time_progress_calculator.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_milestone.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_pause_record.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_schedule.dart';
import 'package:resolution_assistant/features/resolutions/domain/ports/daily_schedule_sync_port.dart';

Resolution _makeResolution({
  String id = 'res-1',
  ResolutionPriority priority = ResolutionPriority.medium,
  ResolutionStatus status = ResolutionStatus.active,
  LocalDate? startDate = const LocalDate(2026, 1, 1),
  LocalDate? endDate = const LocalDate(2026, 3, 31),
  LocalDate? firstActivatedLocalDate = const LocalDate(2026, 1, 1),
  double? targetValue,
  String? targetUnit,
  double achievedValue = 0.0,
  int createdAtUtcMillis = 1000,
}) {
  return Resolution(
    id: id,
    title: 'Test Resolution $id',
    category: ResolutionCategory.education,
    priority: priority,
    status: status,
    startDate: startDate,
    endDate: endDate,
    firstActivatedLocalDate: firstActivatedLocalDate,
    timezone: 'Asia/Kolkata',
    targetValue: targetValue,
    targetUnit: targetUnit,
    achievedValue: achievedValue,
    createdAtUtcMillis: createdAtUtcMillis,
    updatedAtUtcMillis: createdAtUtcMillis,
  );
}

void main() {
  group('TimeProgressCalculator', () {
    const calculator = TimeProgressCalculator();

    test('computes normal 90-day progress and remaining days', () {
      final res = _makeResolution(
        startDate: const LocalDate(2026, 1, 1),
        endDate: const LocalDate(2026, 3, 31),
      );
      final result = calculator.calculate(
        resolution: res,
        pauseHistory: const [],
        today: const LocalDate(2026, 1, 30),
      );

      expect(result.isOngoing, isFalse);
      expect(result.effectivePlannedDays, 90);
      expect(result.activeElapsedDays, 30);
      expect(result.percent, closeTo(33.333, 0.01));
      expect(result.daysUntilDeadline, 60);
      expect(result.isOverdue, isFalse);
    });

    test('Edge Case #2: future start date returns 0% and startsInDays', () {
      final res = _makeResolution(
        startDate: const LocalDate(2026, 1, 10),
        endDate: const LocalDate(2026, 1, 19),
      );
      final result = calculator.calculate(
        resolution: res,
        pauseHistory: const [],
        today: const LocalDate(2026, 1, 5),
      );

      expect(result.activeElapsedDays, 0);
      expect(result.percent, 0.0);
      expect(result.startsInDays, 5);
      expect(result.hasNotStarted, isTrue);
    });

    test('freezes time progress while paused with extendDeadline', () {
      final res = _makeResolution(
        status: ResolutionStatus.paused,
        startDate: const LocalDate(2026, 1, 1),
        endDate: const LocalDate(2026, 1, 10),
      );
      const pause = ResolutionPauseRecord(
        id: 'p1',
        resolutionId: 'res-1',
        pausedAtUtcMillis: 1000,
        pausedLocalDate: LocalDate(2026, 1, 4),
        pausePolicy: PausePolicy.extendDeadline,
      );

      final result = calculator.calculate(
        resolution: res,
        pauseHistory: const [pause],
        today: const LocalDate(2026, 1, 15),
      );

      expect(result.activeElapsedDays, 3);
      expect(result.effectivePlannedDays, 10);
      expect(result.percent, closeTo(30.0, 0.001));
      expect(result.isPausedWithFrozenDeadline, isTrue);
    });

    test(
      'resumed extendDeadline uses half-open interval and shifts end date',
      () {
        final res = _makeResolution(
          status: ResolutionStatus.active,
          startDate: const LocalDate(2026, 1, 1),
          endDate: const LocalDate(2026, 1, 13),
        );
        const pause = ResolutionPauseRecord(
          id: 'p1',
          resolutionId: 'res-1',
          pausedAtUtcMillis: 1000,
          pausedLocalDate: LocalDate(2026, 1, 4),
          resumedAtUtcMillis: 2000,
          resumedLocalDate: LocalDate(2026, 1, 7),
          pausePolicy: PausePolicy.extendDeadline,
          extendedDaysApplied: 3,
        );

        final result = calculator.calculate(
          resolution: res,
          pauseHistory: const [pause],
          today: const LocalDate(2026, 1, 7),
        );

        expect(result.effectivePlannedDays, 10);
        expect(result.activeElapsedDays, 4);
        expect(result.percent, closeTo(40.0, 0.001));
        expect(result.daysUntilDeadline, 6);
      },
    );

    test('same-day pause and resume counts 0 frozen days', () {
      final res = _makeResolution(
        startDate: const LocalDate(2026, 1, 1),
        endDate: const LocalDate(2026, 1, 10),
      );
      const sameDayPause = ResolutionPauseRecord(
        id: 'p1',
        resolutionId: 'res-1',
        pausedAtUtcMillis: 1000,
        pausedLocalDate: LocalDate(2026, 1, 4),
        resumedAtUtcMillis: 2000,
        resumedLocalDate: LocalDate(2026, 1, 4),
        pausePolicy: PausePolicy.extendDeadline,
        extendedDaysApplied: 0,
      );

      final result = calculator.calculate(
        resolution: res,
        pauseHistory: const [sameDayPause],
        today: const LocalDate(2026, 1, 4),
      );

      expect(result.activeElapsedDays, 4);
      expect(result.percent, closeTo(40.0, 0.001));
    });

    test(
      'keepDeadline continues ticking during pause without shifting deadline',
      () {
        final res = _makeResolution(
          status: ResolutionStatus.active,
          startDate: const LocalDate(2026, 1, 1),
          endDate: const LocalDate(2026, 1, 10),
        );
        const pause = ResolutionPauseRecord(
          id: 'p1',
          resolutionId: 'res-1',
          pausedAtUtcMillis: 1000,
          pausedLocalDate: LocalDate(2026, 1, 4),
          resumedAtUtcMillis: 2000,
          resumedLocalDate: LocalDate(2026, 1, 7),
          pausePolicy: PausePolicy.keepDeadline,
        );

        final result = calculator.calculate(
          resolution: res,
          pauseHistory: const [pause],
          today: const LocalDate(2026, 1, 7),
        );

        expect(result.activeElapsedDays, 7);
        expect(result.percent, closeTo(70.0, 0.001));
        expect(result.daysUntilDeadline, 3);
      },
    );

    test(
      'BR-06: past deadline caps at 100% and reports overdue without completion',
      () {
        final res = _makeResolution(
          status: ResolutionStatus.active,
          startDate: const LocalDate(2026, 1, 1),
          endDate: const LocalDate(2026, 1, 10),
        );
        final result = calculator.calculate(
          resolution: res,
          pauseHistory: const [],
          today: const LocalDate(2026, 1, 15),
        );

        expect(result.percent, 100.0);
        expect(result.daysUntilDeadline, -5);
        expect(result.isOverdue, isTrue);
      },
    );

    test('ongoing resolution omits percentage and excludes paused days', () {
      final res = _makeResolution(
        startDate: const LocalDate(2026, 1, 1),
        endDate: null,
      );
      const pause = ResolutionPauseRecord(
        id: 'p1',
        resolutionId: 'res-1',
        pausedAtUtcMillis: 1000,
        pausedLocalDate: LocalDate(2026, 1, 4),
        resumedAtUtcMillis: 2000,
        resumedLocalDate: LocalDate(2026, 1, 7),
        pausePolicy: PausePolicy.keepDeadline,
      );

      final result = calculator.calculate(
        resolution: res,
        pauseHistory: const [pause],
        today: const LocalDate(2026, 1, 10),
      );

      expect(result.isOngoing, isTrue);
      expect(result.percent, isNull);
      expect(result.daysUntilDeadline, isNull);
      expect(result.activeElapsedDays, 7);
    });
  });

  group('ActivityConsistencyCalculator', () {
    const calculator = ActivityConsistencyCalculator();

    test(
      'handles schedule versioning, pauses, partials, and unresolved today',
      () {
        final res = _makeResolution(
          startDate: const LocalDate(2026, 1, 1),
          endDate: const LocalDate(2026, 3, 31),
          firstActivatedLocalDate: const LocalDate(2026, 1, 1),
        );

        // v1: Daily Jan 1..Jan 7; v2: Mon/Wed/Fri from Jan 8 onward (Jan 9 = Fri).
        const v1 = ResolutionSchedule(
          id: 's1',
          resolutionId: 'res-1',
          recurrenceType: RecurrenceType.daily,
          selectedDaysMask: ResolutionSchedule.allDaysMask,
          effectiveFrom: LocalDate(2026, 1, 1),
          effectiveTo: LocalDate(2026, 1, 7),
          createdAtUtcMillis: 1000,
        );
        const v2 = ResolutionSchedule(
          id: 's2',
          resolutionId: 'res-1',
          recurrenceType: RecurrenceType.selectedWeekdays,
          selectedDaysMask:
              ResolutionSchedule.mondayMask |
              ResolutionSchedule.wednesdayMask |
              ResolutionSchedule.fridayMask,
          effectiveFrom: LocalDate(2026, 1, 8),
          createdAtUtcMillis: 2000,
        );

        const pause = ResolutionPauseRecord(
          id: 'p1',
          resolutionId: 'res-1',
          pausedAtUtcMillis: 1000,
          pausedLocalDate: LocalDate(2026, 1, 5),
          resumedAtUtcMillis: 2000,
          resumedLocalDate: LocalDate(2026, 1, 7),
          pausePolicy: PausePolicy.keepDeadline,
        );

        const logs = [
          ActivityLogSummary(
            activityLogId: 'a1',
            resolutionId: 'res-1',
            localDate: LocalDate(2026, 1, 1),
            status: DailyTaskStatus.completed,
          ),
          ActivityLogSummary(
            activityLogId: 'a2',
            resolutionId: 'res-1',
            localDate: LocalDate(2026, 1, 2),
            status: DailyTaskStatus.completed,
          ),
          ActivityLogSummary(
            activityLogId: 'a3',
            resolutionId: 'res-1',
            localDate: LocalDate(2026, 1, 3),
            status: DailyTaskStatus.missed,
          ),
          ActivityLogSummary(
            activityLogId: 'a4',
            resolutionId: 'res-1',
            localDate: LocalDate(2026, 1, 4),
            status: DailyTaskStatus.completed,
          ),
          ActivityLogSummary(
            activityLogId: 'a5',
            resolutionId: 'res-1',
            localDate: LocalDate(2026, 1, 7),
            status: DailyTaskStatus.partiallyCompleted,
          ),
          ActivityLogSummary(
            activityLogId: 'a6',
            resolutionId: 'res-1',
            localDate: LocalDate(2026, 1, 9),
            status: DailyTaskStatus.completed,
          ),
          // Jan 12 (today, Monday) is still notStarted -> excluded by BR-08.
          ActivityLogSummary(
            activityLogId: 'a7',
            resolutionId: 'res-1',
            localDate: LocalDate(2026, 1, 12),
            status: DailyTaskStatus.notStarted,
          ),
        ];

        final result = calculator.calculate(
          resolution: res,
          schedules: const [v1, v2],
          pauseHistory: const [pause],
          activityHistory: logs,
          today: const LocalDate(2026, 1, 12),
        );

        expect(result.eligibleCount, 6);
        expect(result.completedCount, 4);
        expect(result.partialCount, 1);
        expect(result.missedCount, 1);
        expect(result.skippedCount, 0);
        expect(result.percent, closeTo(66.666, 0.01));
      },
    );

    test(
      'Edge Case #1: anchors at firstActivatedLocalDate for past startDate',
      () {
        final res = _makeResolution(
          startDate: const LocalDate(2026, 1, 1),
          firstActivatedLocalDate: const LocalDate(2026, 1, 10),
        );
        const sched = ResolutionSchedule(
          id: 's1',
          resolutionId: 'res-1',
          recurrenceType: RecurrenceType.daily,
          selectedDaysMask: ResolutionSchedule.allDaysMask,
          effectiveFrom: LocalDate(2026, 1, 1),
          createdAtUtcMillis: 1000,
        );

        final result = calculator.calculate(
          resolution: res,
          schedules: const [sched],
          pauseHistory: const [],
          activityHistory: const [
            ActivityLogSummary(
              activityLogId: 'a1',
              resolutionId: 'res-1',
              localDate: LocalDate(2026, 1, 10),
              status: DailyTaskStatus.completed,
            ),
          ],
          today: const LocalDate(2026, 1, 10),
        );

        expect(result.eligibleCount, 1);
        expect(result.completedCount, 1);
        expect(result.missedCount, 0);
        expect(result.percent, 100.0);
      },
    );

    test('supports customInterval and flexible weekly schedules', () {
      final res = _makeResolution(
        startDate: const LocalDate(2026, 1, 1),
        firstActivatedLocalDate: const LocalDate(2026, 1, 1),
      );
      const customSched = ResolutionSchedule(
        id: 's-custom',
        resolutionId: 'res-1',
        recurrenceType: RecurrenceType.customInterval,
        selectedDaysMask: 0,
        intervalDays: 3,
        intervalAnchorDate: LocalDate(2026, 1, 1),
        effectiveFrom: LocalDate(2026, 1, 1),
        createdAtUtcMillis: 1000,
      );

      // Scheduled on Jan 1, Jan 4, Jan 7. Today is Jan 7 (completed).
      final customResult = calculator.calculate(
        resolution: res,
        schedules: const [customSched],
        pauseHistory: const [],
        activityHistory: const [
          ActivityLogSummary(
            activityLogId: 'a1',
            resolutionId: 'res-1',
            localDate: LocalDate(2026, 1, 1),
            status: DailyTaskStatus.completed,
          ),
          ActivityLogSummary(
            activityLogId: 'a2',
            resolutionId: 'res-1',
            localDate: LocalDate(2026, 1, 4),
            status: DailyTaskStatus.intentionallySkipped,
          ),
          ActivityLogSummary(
            activityLogId: 'a3',
            resolutionId: 'res-1',
            localDate: LocalDate(2026, 1, 7),
            status: DailyTaskStatus.completed,
          ),
        ],
        today: const LocalDate(2026, 1, 7),
      );

      expect(customResult.eligibleCount, 3);
      expect(customResult.completedCount, 2);
      expect(customResult.skippedCount, 1);
      expect(customResult.percent, closeTo(66.666, 0.01));

      // Flexible weekly: 2026-01-05 (Mon) .. 2026-01-11 (Sun) with target 3/week.
      final weeklyRes = _makeResolution(
        startDate: const LocalDate(2026, 1, 5),
        firstActivatedLocalDate: const LocalDate(2026, 1, 5),
      );
      const weeklySched = ResolutionSchedule(
        id: 's-week',
        resolutionId: 'res-1',
        recurrenceType: RecurrenceType.weekly,
        selectedDaysMask: 0,
        weeklyTargetCount: 3,
        effectiveFrom: LocalDate(2026, 1, 5),
        createdAtUtcMillis: 1000,
      );

      final weeklyResult = calculator.calculate(
        resolution: weeklyRes,
        schedules: const [weeklySched],
        pauseHistory: const [],
        activityHistory: const [
          ActivityLogSummary(
            activityLogId: 'w1',
            resolutionId: 'res-1',
            localDate: LocalDate(2026, 1, 6),
            status: DailyTaskStatus.completed,
          ),
          ActivityLogSummary(
            activityLogId: 'w2',
            resolutionId: 'res-1',
            localDate: LocalDate(2026, 1, 8),
            status: DailyTaskStatus.completed,
          ),
        ],
        today: const LocalDate(2026, 1, 12),
      );

      expect(weeklyResult.eligibleCount, 3);
      expect(weeklyResult.completedCount, 2);
      expect(weeklyResult.percent, closeTo(66.666, 0.01));
    });
  });

  group('TargetProgressCalculator & MilestoneProgressCalculator', () {
    const targetCalc = TargetProgressCalculator();
    const milestoneCalc = MilestoneProgressCalculator();

    test('computes target progress and caps barFraction on overshoot', () {
      final res = _makeResolution(
        targetValue: 20,
        targetUnit: 'books',
        achievedValue: 25,
      );
      final result = targetCalc.calculate(res);

      expect(result.hasTarget, isTrue);
      expect(result.rawPercent, 125.0);
      expect(result.barFraction, 1.0);
      expect(result.isOvershot, isTrue);
    });

    test('computes milestone progress independently', () {
      expect(milestoneCalc.calculate(const []).hasMilestones, isFalse);

      final result = milestoneCalc.calculate(const [
        ResolutionMilestone(
          id: 'm1',
          resolutionId: 'res-1',
          title: 'Step 1',
          sequence: 0,
          isCompleted: true,
          createdAtUtcMillis: 1000,
        ),
        ResolutionMilestone(
          id: 'm2',
          resolutionId: 'res-1',
          title: 'Step 2',
          sequence: 1,
          isCompleted: false,
          createdAtUtcMillis: 1000,
        ),
      ]);

      expect(result.hasMilestones, isTrue);
      expect(result.totalCount, 2);
      expect(result.completedCount, 1);
      expect(result.percent, 50.0);
    });
  });

  group('ResolutionPriorityRanker', () {
    const ranker = ResolutionPriorityRanker();

    test(
      'ranks active resolutions deterministically without mutating priority',
      () {
        const today = LocalDate(2026, 12, 2);
        final r1 = _makeResolution(
          id: 'R1',
          priority: ResolutionPriority.high,
          endDate: const LocalDate(2026, 12, 1), // overdue (-1)
          createdAtUtcMillis: 3000,
        );
        final r2 = _makeResolution(
          id: 'R2',
          priority: ResolutionPriority.high,
          endDate: const LocalDate(2026, 12, 10), // +8
          createdAtUtcMillis: 2000,
        );
        final r3 = _makeResolution(
          id: 'R3',
          priority: ResolutionPriority.high,
          endDate: null, // ongoing
          createdAtUtcMillis: 1000,
        );
        final r4 = _makeResolution(
          id: 'R4',
          priority: ResolutionPriority.medium,
          endDate: const LocalDate(2026, 12, 3),
          createdAtUtcMillis: 5000,
        );
        final r5 = _makeResolution(
          id: 'R5',
          priority: ResolutionPriority.medium,
          endDate: const LocalDate(2026, 12, 3),
          createdAtUtcMillis: 4000,
        );
        final pausedHigh = _makeResolution(
          id: 'R-paused',
          priority: ResolutionPriority.high,
          status: ResolutionStatus.paused,
          endDate: const LocalDate(2026, 11, 1),
        );

        final ranked = ranker.rankActive([
          r4,
          r3,
          pausedHigh,
          r2,
          r5,
          r1,
        ], today: today);

        expect(ranked.map((r) => r.id).toList(), [
          'R1',
          'R2',
          'R3',
          'R5',
          'R4',
        ]);
        expect(
          ranker.topPriorityForDashboard([
            r4,
            r3,
            pausedHigh,
            r2,
            r5,
            r1,
          ], today: today)?.id,
          'R1',
        );
      },
    );
  });

  group('ActivityConsistencyCalculator Phase 5.1.1 multi-slot & partial rules', () {
    const consistencyCalculator = ActivityConsistencyCalculator();

    test(
      'preserves multiple scheduled slots on the same day without fractional partial credit',
      () {
        const start = LocalDate(2026, 6, 15);
        const today = LocalDate(2026, 6, 16);
        final resolution = _makeResolution(
          id: 'multi-slot-res',
          startDate: start,
          endDate: const LocalDate(2026, 6, 30),
          firstActivatedLocalDate: start,
        );
        final schedule = const ResolutionSchedule(
          id: 'sched-daily',
          resolutionId: 'multi-slot-res',
          recurrenceType: RecurrenceType.daily,
          selectedDaysMask: ResolutionSchedule.allDaysMask,
          effectiveFrom: start,
          createdAtUtcMillis: 1000,
        );

        final result = consistencyCalculator.calculate(
          resolution: resolution,
          schedules: [schedule],
          pauseHistory: const [],
          activityHistory: const [
            // June 15: slot 0 completed, slot 1 partiallyCompleted -> both counted separately, no 0.5 credit!
            ActivityLogSummary(
              activityLogId: 'a-1',
              resolutionId: 'multi-slot-res',
              localDate: start,
              slotIndex: 0,
              status: DailyTaskStatus.completed,
            ),
            ActivityLogSummary(
              activityLogId: 'a-2',
              resolutionId: 'multi-slot-res',
              localDate: start,
              slotIndex: 1,
              status: DailyTaskStatus.partiallyCompleted,
            ),
            // June 16 (today): slot 0 completed, slot 1 still notStarted (skipped per BR-08).
            ActivityLogSummary(
              activityLogId: 'a-3',
              resolutionId: 'multi-slot-res',
              localDate: today,
              slotIndex: 0,
              status: DailyTaskStatus.completed,
            ),
            ActivityLogSummary(
              activityLogId: 'a-4',
              resolutionId: 'multi-slot-res',
              localDate: today,
              slotIndex: 1,
              status: DailyTaskStatus.notStarted,
            ),
          ],
          today: today,
        );

        expect(
          result.eligibleCount,
          3,
        ); // 2 slots on June 15 + 1 resolved slot on June 16
        expect(result.completedCount, 2);
        expect(result.partialCount, 1);
        expect(result.missedCount, 0);
        expect(result.percent, closeTo(66.666, 0.01));
      },
    );
  });

  group('ActivityConsistencyCalculator Phase 5.1.1 multi-slot & partial rules', () {
    const consistencyCalculator = ActivityConsistencyCalculator();

    test(
      'preserves multiple scheduled slots on the same day without fractional partial credit',
      () {
        const start = LocalDate(2026, 6, 15);
        const today = LocalDate(2026, 6, 16);
        final resolution = _makeResolution(
          id: 'multi-slot-res',
          startDate: start,
          endDate: const LocalDate(2026, 6, 30),
          firstActivatedLocalDate: start,
        );
        final schedule = const ResolutionSchedule(
          id: 'sched-daily',
          resolutionId: 'multi-slot-res',
          recurrenceType: RecurrenceType.daily,
          selectedDaysMask: ResolutionSchedule.allDaysMask,
          effectiveFrom: start,
          createdAtUtcMillis: 1000,
        );

        final result = consistencyCalculator.calculate(
          resolution: resolution,
          schedules: [schedule],
          pauseHistory: const [],
          activityHistory: const [
            // June 15: slot 0 completed, slot 1 partiallyCompleted -> both counted separately, no 0.5 credit!
            ActivityLogSummary(
              activityLogId: 'a-1',
              resolutionId: 'multi-slot-res',
              localDate: start,
              slotIndex: 0,
              status: DailyTaskStatus.completed,
            ),
            ActivityLogSummary(
              activityLogId: 'a-2',
              resolutionId: 'multi-slot-res',
              localDate: start,
              slotIndex: 1,
              status: DailyTaskStatus.partiallyCompleted,
            ),
            // June 16 (today): slot 0 completed, slot 1 still notStarted (skipped per BR-08).
            ActivityLogSummary(
              activityLogId: 'a-3',
              resolutionId: 'multi-slot-res',
              localDate: today,
              slotIndex: 0,
              status: DailyTaskStatus.completed,
            ),
            ActivityLogSummary(
              activityLogId: 'a-4',
              resolutionId: 'multi-slot-res',
              localDate: today,
              slotIndex: 1,
              status: DailyTaskStatus.notStarted,
            ),
          ],
          today: today,
        );

        expect(
          result.eligibleCount,
          3,
        ); // 2 slots on June 15 + 1 resolved slot on June 16
        expect(result.completedCount, 2);
        expect(result.partialCount, 1);
        expect(result.missedCount, 0);
        expect(result.percent, closeTo(66.666, 0.01));
      },
    );
  });
}
