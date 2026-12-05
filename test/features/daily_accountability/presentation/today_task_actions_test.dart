import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';

import 'today_test_helpers.dart';

void main() {
  testWidgets(
    'Start, Complete, Partial (+5 min stepper), Skip, and Undo work',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = FakeTodayTaskActionController();
      await tester.pumpWidget(
        buildTodayTestApp(
          actionController: controller,
          tasks: [
            sampleDailyTask(id: 't1', title: 'Read 20 pages'),
            sampleDailyTask(
              id: 't2',
              title: 'Journal',
              status: DailyTaskStatus.completed,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      expect(controller.startCalls, 1);

      await tester.tap(find.text('Complete'));
      await tester.pumpAndSettle();
      expect(controller.completeCalls, 1);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(controller.skipCalls, 1);

      await tester.tap(find.text('Partial'));
      await tester.pumpAndSettle();
      expect(find.text('Log Partial Progress'), findsOneWidget);
      await tester.tap(find.text('+5 min'));
      await tester.tap(find.text('+5 min'));
      await tester.tap(find.text('Save Progress'));
      await tester.pumpAndSettle();
      expect(controller.partialCalls, 1);
      expect(controller.lastPartialDuration, 10);

      await tester.scrollUntilVisible(
        find.text('Undo'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Undo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(controller.undoCalls, 1);
    },
  );
}
