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
import 'package:resolution_assistant/core/widgets/liquid_glass_card.dart';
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
        expect(lightExt!.canvasColor, const Color(0xFFF8F6F4));
        expect(darkExt!.canvasColor, const Color(0xFF0B0F10));
        expect(AppColors.accentBlue, const Color(0xFF3B82F6));
        expect(AppColors.accentViolet, const Color(0xFF7C3AED));
        expect(AppColors.accentPink, const Color(0xFFEC4899));
        expect(AppColors.accentOrange, const Color(0xFFF97316));
        expect(darkExt.completedTone.foreground, const Color(0xFF34D399));
        expect(lightExt.completedTone.foreground, const Color(0xFF047857));
        expect(AppTypography.displayFontFamily, 'Manrope');
        expect(AppTypography.bodyFontFamily, 'Inter');
        expect(AppTheme.light.textTheme.displaySmall?.fontFamily, 'Manrope');
        expect(AppTheme.dark.textTheme.headlineMedium?.fontFamily, 'Manrope');
        expect(AppTheme.light.textTheme.bodyLarge?.fontFamily, 'Inter');
        expect(AppTheme.dark.textTheme.labelMedium?.fontFamily, 'Inter');
      },
    );

    test('ThemeModeNotifier toggles and sets explicit ThemeMode', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(themeModeProvider), ThemeMode.system);
      container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light);
      expect(container.read(themeModeProvider), ThemeMode.light);
      container
          .read(themeModeProvider.notifier)
          .toggleLightDark(Brightness.light);
      expect(container.read(themeModeProvider), ThemeMode.dark);
    });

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

    testWidgets(
      'shared glass components render Light & Dark variants and disabled states on 360x800',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        for (final theme in [AppTheme.light, AppTheme.dark]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: MediaQuery(
                  data: const MediaQueryData(
                    textScaler: TextScaler.linear(1.5),
                    disableAnimations: true,
                  ),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const LiquidGlassCard(
                        accent: GlassAccent.violet,
                        child: Text('Violet Card'),
                      ),
                      const SizedBox(height: 12),
                      const GlassProgressBar(
                        label: 'Target',
                        valueText: '60%',
                        fraction: 0.6,
                        barHeight: 10,
                        gradientColors: [
                          AppColors.accentBlue,
                          AppColors.accentViolet,
                        ],
                      ),
                      const SizedBox(height: 12),
                      const GlassPillButton(
                        label: 'Disabled Primary',
                        onPressed: null,
                      ),
                      const SizedBox(height: 8),
                      const GlassPillButton(
                        label: 'Disabled Secondary',
                        variant: GlassButtonVariant.secondary,
                        onPressed: null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Violet Card'), findsOneWidget);
          expect(find.text('Disabled Primary'), findsOneWidget);
          expect(find.text('Disabled Secondary'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
