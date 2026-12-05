import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/theme/app_theme.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/presentation/providers/today_screen_providers.dart';
import 'package:resolution_assistant/features/daily_accountability/presentation/screens/today_screen.dart';
import 'package:resolution_assistant/features/resolutions/presentation/providers/resolution_providers.dart';

import 'today_test_helpers.dart';

void main() {
  testWidgets('TodayScreen renders loading state cleanly', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final pending = Completer<List<DailyTask>>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appClockProvider.overrideWithValue(
            const FakeAppClock(LocalDate(2026, 12, 4)),
          ),
          tasksForSelectedDateProvider.overrideWith(
            (ref) => Stream.fromFuture(pending.future),
          ),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const TodayScreen()),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('TodayScreen renders error, retry, and empty states', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    var shouldError = true;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appClockProvider.overrideWithValue(
            const FakeAppClock(LocalDate(2026, 12, 4)),
          ),
          tasksForSelectedDateProvider.overrideWith(
            (ref) => shouldError
                ? Stream<List<DailyTask>>.error(StateError('DB read failed'))
                : Stream.value(const []),
          ),
        ],
        child: MaterialApp(theme: AppTheme.dark, home: const TodayScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);

    shouldError = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Nothing scheduled for today'), findsOneWidget);
    expect(find.text('View Goals'), findsOneWidget);
  });

  testWidgets(
    'TodayScreen renders Light & Dark themes on 360x800 (2.0x) and 840x900',
    (tester) async {
      for (final size in [const Size(360, 800), const Size(840, 900)]) {
        await tester.binding.setSurfaceSize(size);
        for (final mode in [ThemeMode.dark, ThemeMode.light]) {
          await tester.pumpWidget(
            buildTodayTestApp(
              key: ValueKey('${size.width}-${mode.name}'),
              tasks: [
                sampleDailyTask(id: 't1', title: 'Read 20 pages'),
                sampleDailyTask(
                  id: 't2',
                  title: 'Morning Run',
                  status: DailyTaskStatus.completed,
                  sourceType: ActivitySourceType.habit,
                ),
              ],
              themeMode: mode,
              textScale: size.width == 360 ? 2.0 : 1.0,
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Daily Momentum'), findsOneWidget);
          expect(find.text('1 of 2 scheduled'), findsOneWidget);
          expect(find.text('Daily Progress'), findsOneWidget);
          expect(find.text('1/2 done'), findsOneWidget);
          expect(find.text('Read 20 pages'), findsOneWidget);
          expect(find.text('Complete'), findsOneWidget);
          await tester.scrollUntilVisible(find.text('Morning Run'), 200);
          expect(find.text('Morning Run'), findsOneWidget);
          expect(find.text('Undo'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets('TodayScreen clears status bar and header SafeArea on 360x800', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      buildTodayTestApp(
        tasks: const [],
        padding: const EdgeInsets.only(top: 28, bottom: 16),
      ),
    );
    await tester.pumpAndSettle();

    final prevButtonTop = tester.getTopLeft(find.byTooltip('Previous day')).dy;
    expect(prevButtonTop, greaterThanOrEqualTo(28 + kToolbarHeight));
  });
}
