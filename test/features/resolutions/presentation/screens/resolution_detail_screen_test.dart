import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/app/app.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/preferences/app_preferences.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_schedule.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/create_or_save_draft.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

final class _FixedClock implements AppClock {
  const _FixedClock(this.today);
  final LocalDate today;

  @override
  DateTime nowUtc() => DateTime.utc(today.year, today.month, today.day, 10);

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

void main() {
  testWidgets(
    'ResolutionDetailScreen displays independent metrics, toggles milestones, '
    'logs progress, pauses, resumes, and completes on Android phone viewport',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _FixedClock(LocalDate(2026, 12, 10));

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
          appPreferencesStoreProvider.overrideWithValue(
            InMemoryAppPreferencesStore(initialOnboardingCompleted: true),
          ),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final create = container.read(createOrSaveDraftProvider);
      await create(
        const CreateResolutionCommand(
          id: 'res-detail-1',
          title: 'Read 20 Books',
          description: 'Focus on software engineering & design classics',
          motivation: 'Deepen architectural judgement',
          category: ResolutionCategory.education,
          priority: ResolutionPriority.high,
          startDate: LocalDate(2026, 12, 1),
          endDate: LocalDate(2026, 12, 30),
          targetValue: 20,
          targetUnit: 'books',
          initialAchievedValue: 10,
          schedule: ScheduleInput(
            recurrenceType: RecurrenceType.daily,
            selectedDaysMask: ResolutionSchedule.allDaysMask,
            expectedDurationMinutes: 30,
          ),
          milestones: [
            MilestoneInput(title: 'First 5 books'),
            MilestoneInput(title: 'First 10 books'),
          ],
          activateImmediately: true,
        ),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: ResolutionAssistantApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // App lands on /today; navigate to Goals tab for ResolutionListScreen.
      await tester.tap(find.text('Goals'));
      await tester.pumpAndSettle();

      // Navigate from ResolutionListScreen -> ResolutionDetailScreen.
      await tester.tap(find.text('Read 20 Books'));
      await tester.pumpAndSettle();

      expect(find.text('Resolution Details'), findsOneWidget);
      expect(find.text('Deepen architectural judgement'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('10 / 20 books (50%)'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('10 / 20 books (50%)'), findsOneWidget);

      // Toggle first milestone checkbox.
      await tester.scrollUntilVisible(
        find.text('First 5 books'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('First 5 books'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('1 of 2 (50%)'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('1 of 2 (50%)'), findsOneWidget);

      // Log target progress (+5 -> 15 / 20 books (75%)).
      await tester.scrollUntilVisible(
        find.text('Log Target Progress'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log Target Progress'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).last, '5');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('15 / 20 books (75%)'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('15 / 20 books (75%)'), findsOneWidget);

      // Pause then Resume.
      await tester.scrollUntilVisible(
        find.text('Actions'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pause').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Pause'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Resume'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Resume'), findsOneWidget);

      await tester.tap(find.text('Resume'));
      await tester.pumpAndSettle();

      // Complete with confirmation dialog (BR-19).
      await tester.scrollUntilVisible(
        find.text('Complete'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Complete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm Complete'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Completed'),
        -350,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Completed'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    },
  );
}
