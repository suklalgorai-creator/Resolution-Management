import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/presentation/providers/today_screen_providers.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

import 'today_test_helpers.dart';

void main() {
  testWidgets(
    'Date switcher allows 30-day inclusive window and locks future & >30-day dates',
    (tester) async {
      await tester.pumpWidget(
        buildTodayTestApp(
          tasks: [sampleDailyTask(id: 't1', title: 'Read 20 pages')],
        ),
      );
      await tester.pumpAndSettle();

      // Next day (future date) is read-only.
      await tester.tap(find.byTooltip('Next day'));
      await tester.pumpAndSettle();
      expect(find.text('2026-12-05'), findsOneWidget);
      expect(
        find.text('Future schedule preview — tasks cannot be completed early.'),
        findsOneWidget,
      );
      expect(find.text('Read-only'), findsOneWidget);
      expect(find.text('Complete'), findsNothing);
      expect(find.text('History'), findsOneWidget);

      // Day 30 back (2026-11-04) is inclusive and editable (31st date in window).
      await tester.tap(find.widgetWithText(TextButton, 'Today'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 30; i++) {
        await tester.tap(find.byTooltip('Previous day'));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text('2026-11-04'), findsOneWidget);
      expect(find.text('Read-only'), findsNothing);
      expect(find.text('Complete'), findsOneWidget);

      // Day 31 back (2026-11-03) is outside 30-day window -> read-only.
      await tester.tap(find.byTooltip('Previous day'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Read-only archive — records older than 30 days cannot be edited.',
        ),
        findsOneWidget,
      );
      expect(find.text('Read-only'), findsOneWidget);
      expect(find.text('Complete'), findsNothing);
    },
  );

  testWidgets(
    'TodayTaskActionController rejects mutations on future and >30-day dates',
    (tester) async {
      const today = LocalDate(2026, 12, 4);
      final container = ProviderContainer(
        overrides: [
          appClockProvider.overrideWithValue(const FakeAppClock(today)),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(todayTaskActionProvider);
      final futureTask = sampleDailyTask(
        localDate: const LocalDate(2026, 12, 5),
      );
      final oldTask = sampleDailyTask(
        localDate: const LocalDate(2026, 11, 3),
        status: DailyTaskStatus.missed,
      );

      await expectLater(
        () => controller.completeTask(futureTask),
        throwsA(isA<DomainValidationException>()),
      );
      await expectLater(
        () => controller.correctHistoricalActivity(
          oldTask,
          correctedStatus: DailyTaskStatus.completed,
        ),
        throwsA(isA<DomainValidationException>()),
      );
    },
  );

  testWidgets(
    'Activity History sheet and Historical Correction confirmation work',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = FakeTodayTaskActionController();
      await tester.pumpWidget(
        buildTodayTestApp(
          actionController: controller,
          tasks: [
            sampleDailyTask(
              id: 't1',
              title: 'Evening Walk',
              status: DailyTaskStatus.missed,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(controller.historyCalls, 1);
      expect(find.text('Activity History'), findsOneWidget);
      expect(find.text('Initial completion'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Correct'));
      await tester.pumpAndSettle();
      expect(find.text('Correct Activity Record'), findsOneWidget);
      await tester.tap(find.text('Review & Confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm Historical Correction'), findsOneWidget);
      await tester.tap(find.text('Confirm Correction'));
      await tester.pumpAndSettle();
      expect(controller.correctionCalls, 1);
      expect(controller.lastCorrectedStatus, DailyTaskStatus.completed);
    },
  );
}
