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
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';
import 'package:resolution_assistant/features/resolutions/presentation/screens/resolution_list_screen.dart';

final class _FixedClock implements AppClock {
  const _FixedClock(this.today);
  final LocalDate today;

  @override
  DateTime nowUtc() => DateTime.utc(today.year, today.month, today.day, 9);

  @override
  LocalDate todayLocal() => today;

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

void main() {
  testWidgets(
    'Guided Creation Wizard saves draft from step 1 and activates full resolution',
    (WidgetTester tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _FixedClock(LocalDate(2026, 12, 3));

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

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const ResolutionAssistantApp(),
        ),
      );
      await tester.pumpAndSettle();

      // App lands on /today; navigate to Goals tab for ResolutionListScreen.
      await tester.tap(find.text('Goals'));
      await tester.pumpAndSettle();

      // Open wizard from empty-state CTA.
      await tester.ensureVisible(find.text('Create Resolution'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create Resolution'));
      await tester.pumpAndSettle();

      expect(find.text('Step 1 of 7'), findsOneWidget);

      // Save Draft immediately after entering only Title.
      await tester.enterText(
        find.byType(TextFormField).first,
        'Quick Draft Goal',
      );
      await tester.pump();
      await tester.tap(find.text('Save Draft'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Drafts'));
      await tester.pumpAndSettle();
      expect(find.text('Quick Draft Goal'), findsOneWidget);

      // Re-open wizard from FAB and complete all 7 steps to Activate.
      await tester.tap(find.text('New Resolution'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        'Master Flutter Architecture',
      );
      await tester.pump();

      // Step 1 -> Step 2 (Motivation)
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 7'), findsOneWidget);

      // Step 2 -> Step 3 (Duration)
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 3 of 7'), findsOneWidget);

      // Step 3 -> Step 4 (Target & Milestones)
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 4 of 7'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Add milestone step'),
        'Finish Phase 4',
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Step 4 -> Step 5 (Schedule) -> Step 6 (Reminders) -> Step 7 (Review)
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Step 7 of 7'), findsOneWidget);
      expect(find.text('Master Flutter Architecture'), findsOneWidget);

      await tester.tap(find.text('Activate'));
      await tester.pumpAndSettle();

      // Switch back to Active filter and verify persisted resolution appears.
      await tester.tap(find.text('Active'));
      await tester.pumpAndSettle();
      expect(find.text('Master Flutter Architecture'), findsOneWidget);

      final activeItems = container.read(filteredResolutionsProvider).value;
      expect(activeItems, isNotNull);
      expect(activeItems!.length, 1);

      final repo = container.read(resolutionRepositoryProvider);
      final milestones = await tester.runAsync(
        () => repo.getMilestones(activeItems.first.resolution.id),
      );
      expect(milestones?.length, 1);
      expect(milestones?.first.title, 'Finish Phase 4');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    },
  );
}
