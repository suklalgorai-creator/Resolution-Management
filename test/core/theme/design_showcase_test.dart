import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/theme/app_theme.dart';
import 'package:resolution_assistant/core/theme/design_tokens.dart';
import 'package:resolution_assistant/core/theme/liquid_glass_theme.dart';
import 'package:resolution_assistant/core/theme/theme_mode_provider.dart';
import 'package:resolution_assistant/core/widgets/glass_pill_button.dart';
import 'package:resolution_assistant/core/widgets/glass_progress_bar.dart';
import 'package:resolution_assistant/core/widgets/glass_status_badge.dart';
import 'package:resolution_assistant/features/design_showcase/design_showcase_screen.dart';

void main() {
  group('LiquidGlassThemeExtension & AppTheme', () {
    test(
      'attaches light and dark LiquidGlassThemeExtension with expected canvases',
      () {
        final lightExt = AppTheme.light.extension<LiquidGlassThemeExtension>();
        final darkExt = AppTheme.dark.extension<LiquidGlassThemeExtension>();

        expect(lightExt, isNotNull);
        expect(darkExt, isNotNull);
        expect(lightExt!.canvasColor, AppColors.lightCanvas);
        expect(darkExt!.canvasColor, AppColors.darkCanvas);
      },
    );

    test('interpolates smoothly with lerp and supports copyWith', () {
      final mid = LiquidGlassThemeExtension.light.lerp(
        LiquidGlassThemeExtension.dark,
        0.5,
      );
      expect(
        mid.canvasColor,
        Color.lerp(AppColors.lightCanvas, AppColors.darkCanvas, 0.5),
      );

      final copied = LiquidGlassThemeExtension.dark.copyWith(
        accentBlue: Colors.cyan,
      );
      expect(copied.accentBlue, Colors.cyan);
      expect(copied.canvasColor, AppColors.darkCanvas);
    });
  });

  group('DesignShowcaseScreen', () {
    testWidgets('renders showcase and toggles between Light and Dark themes', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              final mode = ref.watch(themeModeProvider);
              return MaterialApp(
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: mode,
                home: const DesignShowcaseScreen(),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch explicitly to Dark theme.
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(find.text('Deep Black Dark Theme'), findsOneWidget);

      // Switch explicitly to Light theme.
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(find.text('Frosted White Light Theme'), findsOneWidget);

      // Toggle back to Dark via top-bar action icon.
      await tester.tap(find.byIcon(Icons.dark_mode_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Deep Black Dark Theme'), findsOneWidget);
    });

    testWidgets(
      'meets 48dp touch target, icon+text badges, and 2.0x text scale',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MediaQuery(
              data: const MediaQueryData(
                textScaler: TextScaler.linear(2.0),
                disableAnimations: true,
              ),
              child: MaterialApp(
                theme: AppTheme.dark,
                home: const DesignShowcaseScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        // Verify GlassPillButton minimum 48x48dp touch target.
        final buttonSize = tester.getSize(find.byType(GlassPillButton).first);
        expect(
          buttonSize.height,
          greaterThanOrEqualTo(AppSizes.minTouchTarget),
        );
        expect(buttonSize.width, greaterThanOrEqualTo(AppSizes.minTouchTarget));

        // Scroll to verify badges, all 4 progress bars, and no overflow at 2.0x.
        await tester.scrollUntilVisible(
          find.text('Active'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.byType(GlassStatusBadge), findsWidgets);

        await tester.scrollUntilVisible(
          find.text('Milestones'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.byType(GlassProgressBar), findsNWidgets(4));
        expect(tester.takeException(), isNull);
      },
    );
  });
}
