import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/policies/daily_task_lifecycle_policy.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/policies/historical_correction_policy.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/value_objects/daily_task_source_key.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

void main() {
  final today = const LocalDate(2026, 6, 15);
  final boundary30DaysAgo = today.addDays(-30);
  final tooOld31DaysAgo = today.addDays(-31);
  final tomorrow = today.addDays(1);

  group('HistoricalCorrectionPolicy', () {
    test('enforces inclusive 30-day window and blocks future dates', () {
      expect(
        HistoricalCorrectionPolicy.oldestPermittedDate(today),
        boundary30DaysAgo,
      );

      expect(
        HistoricalCorrectionPolicy.isEditableDate(today, today: today),
        isTrue,
      );
      expect(
        HistoricalCorrectionPolicy.isEditableDate(
          today.addDays(-1),
          today: today,
        ),
        isTrue,
      );
      expect(
        HistoricalCorrectionPolicy.isEditableDate(
          boundary30DaysAgo,
          today: today,
        ),
        isTrue,
      );
      expect(
        HistoricalCorrectionPolicy.isEditableDate(
          tooOld31DaysAgo,
          today: today,
        ),
        isFalse,
      );
      expect(
        HistoricalCorrectionPolicy.isEditableDate(tomorrow, today: today),
        isFalse,
      );
      expect(
        HistoricalCorrectionPolicy.isFutureDate(tomorrow, today: today),
        isTrue,
      );

      expect(
        () => HistoricalCorrectionPolicy.assertEditable(tomorrow, today: today),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => HistoricalCorrectionPolicy.assertEditable(
          tooOld31DaysAgo,
          today: today,
        ),
        throwsA(isA<DomainValidationException>()),
      );
    });
  });

  group('DailyTaskLifecyclePolicy', () {
    test(
      'computes deterministic statusAfterReversal for today vs past days',
      () {
        expect(
          DailyTaskLifecyclePolicy.statusAfterReversal(today, today: today),
          DailyTaskStatus.notStarted,
        );
        expect(
          DailyTaskLifecyclePolicy.statusAfterReversal(
            boundary30DaysAgo,
            today: today,
          ),
          DailyTaskStatus.missed,
        );
        expect(
          () => DailyTaskLifecyclePolicy.statusAfterReversal(
            tooOld31DaysAgo,
            today: today,
          ),
          throwsA(isA<DomainValidationException>()),
        );
        expect(
          () => DailyTaskLifecyclePolicy.statusAfterReversal(
            tomorrow,
            today: today,
          ),
          throwsA(isA<DomainValidationException>()),
        );
      },
    );

    test('identifies transitions requiring ActivityLog entries', () {
      expect(
        DailyTaskLifecyclePolicy.requiresActivityLog(
          to: DailyTaskStatus.inProgress,
        ),
        isFalse,
      );
      expect(
        DailyTaskLifecyclePolicy.requiresActivityLog(
          to: DailyTaskStatus.notStarted,
        ),
        isFalse,
      );
      expect(
        DailyTaskLifecyclePolicy.requiresActivityLog(
          to: DailyTaskStatus.notStarted,
          isReversal: true,
        ),
        isTrue,
      );
      expect(
        DailyTaskLifecyclePolicy.requiresActivityLog(
          to: DailyTaskStatus.completed,
        ),
        isTrue,
      );
      expect(
        DailyTaskLifecyclePolicy.requiresActivityLog(
          to: DailyTaskStatus.partiallyCompleted,
        ),
        isTrue,
      );
      expect(
        DailyTaskLifecyclePolicy.requiresActivityLog(
          to: DailyTaskStatus.intentionallySkipped,
        ),
        isTrue,
      );
      expect(
        DailyTaskLifecyclePolicy.requiresActivityLog(
          to: DailyTaskStatus.missed,
        ),
        isTrue,
      );
    });

    test('allows valid forward and correction transitions within 30 days', () {
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.notStarted,
          to: DailyTaskStatus.inProgress,
          taskDate: today,
          today: today,
        ),
        isTrue,
      );
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.inProgress,
          to: DailyTaskStatus.completed,
          taskDate: today,
          today: today,
        ),
        isTrue,
      );
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.missed,
          to: DailyTaskStatus.completed,
          taskDate: boundary30DaysAgo,
          today: today,
        ),
        isTrue,
      );
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.completed,
          to: DailyTaskStatus.partiallyCompleted,
          taskDate: boundary30DaysAgo,
          today: today,
        ),
        isTrue,
      );
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.completed,
          to: DailyTaskStatus.inProgress,
          taskDate: today,
          today: today,
        ),
        isTrue,
      );
    });

    test('enforces reversal flag rules and blocks invalid transitions', () {
      // Self-transitions are rejected.
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.completed,
          to: DailyTaskStatus.completed,
          taskDate: today,
          today: today,
        ),
        isFalse,
      );

      // Future task transitions are rejected.
      expect(
        () => DailyTaskLifecyclePolicy.assertTransitionAllowed(
          from: DailyTaskStatus.notStarted,
          to: DailyTaskStatus.completed,
          taskDate: tomorrow,
          today: today,
        ),
        throwsA(isA<DomainValidationException>()),
      );

      // Records older than 30 days are read-only for user actions.
      expect(
        () => DailyTaskLifecyclePolicy.assertTransitionAllowed(
          from: DailyTaskStatus.missed,
          to: DailyTaskStatus.completed,
          taskDate: tooOld31DaysAgo,
          today: today,
        ),
        throwsA(isA<DomainValidationException>()),
      );

      // Reversal back to not_started requires today AND isReversal = true.
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.completed,
          to: DailyTaskStatus.notStarted,
          taskDate: today,
          today: today,
          isReversal: false,
        ),
        isFalse,
      );
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.completed,
          to: DailyTaskStatus.notStarted,
          taskDate: today,
          today: today,
          isReversal: true,
        ),
        isTrue,
      );
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.completed,
          to: DailyTaskStatus.notStarted,
          taskDate: boundary30DaysAgo,
          today: today,
          isReversal: true,
        ),
        isFalse,
      );

      // Reversal of a past day returns to missed only with isReversal = true.
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.completed,
          to: DailyTaskStatus.missed,
          taskDate: boundary30DaysAgo,
          today: today,
          isReversal: true,
        ),
        isTrue,
      );
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.completed,
          to: DailyTaskStatus.missed,
          taskDate: boundary30DaysAgo,
          today: today,
          isReversal: false,
        ),
        isFalse,
      );

      // Today's task cannot be marked missed manually.
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.notStarted,
          to: DailyTaskStatus.missed,
          taskDate: today,
          today: today,
        ),
        isFalse,
      );

      // Assert throws InvalidLifecycleTransitionException for bad transition.
      expect(
        () => DailyTaskLifecyclePolicy.assertTransitionAllowed(
          from: DailyTaskStatus.completed,
          to: DailyTaskStatus.notStarted,
          taskDate: today,
          today: today,
        ),
        throwsA(isA<InvalidLifecycleTransitionException>()),
      );
    });

    test('supports system rollover from unfinished past tasks to missed', () {
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.notStarted,
          to: DailyTaskStatus.missed,
          taskDate: tooOld31DaysAgo,
          today: today,
          isSystemRollover: true,
        ),
        isTrue,
      );
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.inProgress,
          to: DailyTaskStatus.missed,
          taskDate: today.addDays(-1),
          today: today,
          isSystemRollover: true,
        ),
        isTrue,
      );
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.notStarted,
          to: DailyTaskStatus.missed,
          taskDate: today,
          today: today,
          isSystemRollover: true,
        ),
        isFalse,
      );
      expect(
        DailyTaskLifecyclePolicy.canTransition(
          from: DailyTaskStatus.completed,
          to: DailyTaskStatus.missed,
          taskDate: today.addDays(-1),
          today: today,
          isSystemRollover: true,
        ),
        isFalse,
      );
    });
  });

  group('Daily accountability value objects', () {
    test('FlexibleWeeklyProgress formats label and target attainment', () {
      final progress = const FlexibleWeeklyProgress(
        resolutionId: 'res-1',
        title: 'Gym',
        weekStartMonday: LocalDate(2026, 6, 8),
        targetCount: 3,
        completedCount: 2,
      );
      expect(progress.isTargetMet, isFalse);
      expect(progress.summaryLabel, 'Flexible this week — 2/3 completed');

      final met = const FlexibleWeeklyProgress(
        resolutionId: 'res-1',
        title: 'Gym',
        weekStartMonday: LocalDate(2026, 6, 8),
        targetCount: 3,
        completedCount: 3,
      );
      expect(met.isTargetMet, isTrue);
    });

    test('BoundedDateRange validates inclusive bounds', () {
      final range = BoundedDateRange(
        fromDate: const LocalDate(2026, 6, 1),
        toDateInclusive: const LocalDate(2026, 6, 7),
      );
      expect(range.dayCount, 7);

      expect(
        () => BoundedDateRange(
          fromDate: const LocalDate(2026, 6, 7),
          toDateInclusive: const LocalDate(2026, 6, 1),
        ),
        throwsA(isA<DomainValidationException>()),
      );
    });
  });
}
