import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/app/app.dart';
import 'package:resolution_assistant/app/router/app_router.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/database/database_provider.dart';

void main() {
  testWidgets(
    'ResolutionAssistantApp boots resolutions list and routes cleanly',
    (WidgetTester tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const ResolutionAssistantApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Resolutions'), findsOneWidget);

      // Verify /design-showcase route resolves cleanly.
      container.read(appRouterProvider).go(AppRoutes.designShowcase);
      await tester.pumpAndSettle();
      expect(find.text('Liquid Glass System'), findsOneWidget);

      // Unmount and flush Drift's zero-duration stream cleanup timer.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    },
  );
}
