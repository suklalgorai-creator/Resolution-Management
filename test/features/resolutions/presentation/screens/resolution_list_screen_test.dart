import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/app/app.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';
import 'package:resolution_assistant/core/preferences/app_preferences.dart';
import 'package:resolution_assistant/core/theme/app_theme.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/create_or_save_draft.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';
import 'package:resolution_assistant/features/resolutions/presentation/screens/resolution_list_screen.dart';
import 'package:resolution_assistant/features/resolutions/presentation/widgets/resolution_list_card.dart';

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
    'ResolutionListScreen shows empty state then ranked active & draft cards',
    (WidgetTester tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      const clock = _FixedClock(LocalDate(2026, 12, 10));

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appClockProvider.overrideWithValue(clock),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            home: const ResolutionListScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Start a meaningful resolution'), findsOneWidget);
      expect(find.text('Create Resolution'), findsOneWidget);

      // Seed two active resolutions and one draft via UseCase (no mock UI state).
      final create = container.read(createOrSaveDraftProvider);
      await create(
        const CreateResolutionCommand(
          id: 'r-med',
          title: 'Read 20 Books',
          category: ResolutionCategory.personalDevelopment,
          priority: ResolutionPriority.medium,
          startDate: LocalDate(2026, 12, 1),
          endDate: LocalDate(2026, 12, 30),
          targetValue: 20,
          targetUnit: 'books',
          initialAchievedValue: 8,
          activateImmediately: true,
        ),
      );
      await create(
        const CreateResolutionCommand(
          id: 'r-high',
          title: 'Learn Flutter',
          category: ResolutionCategory.education,
          priority: ResolutionPriority.high,
          startDate: LocalDate(2026, 12, 1),
          endDate: LocalDate(2026, 12, 30),
          activateImmediately: true,
        ),
      );
      await create(
        const CreateResolutionCommand(id: 'r-draft', title: 'Saved Draft Goal'),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ResolutionListCard), findsNWidgets(2));
      expect(find.text('TOP PRIORITY FOCUS'), findsOneWidget);
      expect(find.text('Learn Flutter'), findsOneWidget);
      expect(find.text('Read 20 Books'), findsOneWidget);
      expect(find.text('8 / 20 books (40%)'), findsOneWidget);

      // Switch filter to Drafts.
      await tester.tap(find.text('Drafts'));
      await tester.pumpAndSettle();
      expect(find.text('Saved Draft Goal'), findsOneWidget);

      // Unmount and flush Drift cleanup timer.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    },
  );

  testWidgets(
    'ResolutionAssistantApp boots on Today and navigates to ResolutionListScreen',
    (WidgetTester tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appPreferencesStoreProvider.overrideWithValue(
            InMemoryAppPreferencesStore(initialOnboardingCompleted: true),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const ResolutionAssistantApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Goals'));
      await tester.pumpAndSettle();

      expect(find.text('Resolutions'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    },
  );
}
