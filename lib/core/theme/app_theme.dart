import 'package:flutter/material.dart';

import 'design_tokens.dart';
import 'liquid_glass_theme.dart';

/// Application `ThemeData` definitions backed by [LiquidGlassThemeExtension].
abstract final class AppTheme {
  static ThemeData get light => _build(
    brightness: Brightness.light,
    glass: LiquidGlassThemeExtension.light,
  );

  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    glass: LiquidGlassThemeExtension.dark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required LiquidGlassThemeExtension glass,
  }) {
    final textTheme = AppTypography.buildTextTheme(
      primary: glass.textPrimary,
      secondary: glass.textSecondary,
    );

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: glass.accentBlue,
      onPrimary: Colors.white,
      secondary: glass.accentViolet,
      onSecondary: Colors.white,
      tertiary: glass.accentOrange,
      onTertiary: Colors.white,
      error: brightness == Brightness.dark
          ? const Color(0xFFFB7185)
          : AppColors.roseDeep,
      onError: Colors.white,
      surface: glass.surfaceElevated,
      onSurface: glass.textPrimary,
      onSurfaceVariant: glass.textSecondary,
      outline: glass.headerBorderColor,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: glass.canvasColor,
      textTheme: textTheme,
      dividerTheme: DividerThemeData(
        color: glass.headerBorderColor,
        thickness: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: glass.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: glass.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.lg),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: glass.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(
            color: glass.headerBorderColor,
            width: AppSizes.glassBorderWidth,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            AppSizes.minTouchTarget,
            AppSizes.minTouchTarget,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(
            AppSizes.minTouchTarget,
            AppSizes.minTouchTarget,
          ),
        ),
      ),
      extensions: [glass],
    );
  }
}
