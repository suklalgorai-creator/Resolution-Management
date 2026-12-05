import 'package:flutter/material.dart';

/// Reconciled brand, surface, and semantic color tokens combining the approved
/// Stitch Liquid Glass hybrid palette (`#0B0F10` / `#F8F6F4`) with Blue,
/// Violet, Pink, Orange, and Emerald accents.
abstract final class AppColors {
  // Brand Accent Palette (Blue, Violet, Pink, Orange)
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color accentBlueBright = Color(0xFF60A5FA);
  static const Color accentBlueDeep = Color(0xFF1D4ED8);
  static const Color accentBlueLight = Color(0xFF2563EB);

  static const Color accentViolet = Color(0xFF7C3AED);
  static const Color accentVioletBright = Color(0xFFA78BFA);
  static const Color accentVioletDeep = Color(0xFF6D28D9);

  static const Color accentPink = Color(0xFFEC4899);
  static const Color accentPinkBright = Color(0xFFF472B6);
  static const Color accentPinkDeep = Color(0xFFBE185D);

  static const Color accentOrange = Color(0xFFF97316);
  static const Color accentOrangeBright = Color(0xFFFB923C);
  static const Color accentOrangeDeep = Color(0xFFC2410C);

  // Dark Mode — Deep Obsidian Surfaces (Stitch `#0B0F10`)
  static const Color darkCanvas = Color(0xFF0B0F10);
  static const Color darkSurfaceElevated = Color(0xFF13191B);
  static const Color darkGlassFillStart = Color(0xC2182024); // ~76% opacity
  static const Color darkGlassFillEnd = Color(0xAD0E1416); // ~68% opacity
  static const Color darkHeaderGlassFill = Color(0xBF0B0F10); // 75% opacity
  static const Color darkDivider = Color(0x24FFFFFF); // ~14% white hairline
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextMuted = Color(0xFF94A3B8);

  // Light Mode — Warm Alabaster Frosted Surfaces (Stitch `#F8F6F4`)
  static const Color lightCanvas = Color(0xFFF8F6F4);
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  static const Color lightGlassFillStart = Color(0xD9FFFFFF); // 85% opacity
  static const Color lightGlassFillEnd = Color(0xB8F8F6F4); // 72% opacity
  static const Color lightHeaderGlassFill = Color(0xE0F8F6F4); // 88% opacity
  static const Color lightDivider = Color(0x1A0F172A); // ~10% slate hairline
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF334155);
  static const Color lightTextMuted = Color(0xFF475569);

  // Semantic Status Hues (always paired with icons + labels)
  static const Color emerald = Color(0xFF34D399); // Dark semantic emerald
  static const Color emeraldMid = Color(0xFF10B981);
  static const Color emeraldDeep = Color(0xFF047857); // Light semantic emerald
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberBright = Color(0xFFFBBF24);
  static const Color amberDeep = Color(0xFFB45309);
  static const Color teal = Color(0xFF0D9488);
  static const Color tealBright = Color(0xFF2DD4BF);
  static const Color slate = Color(0xFF64748B);
  static const Color slateDeep = Color(0xFF334155);
  static const Color rose = Color(0xFFF43F5E);
  static const Color roseDeep = Color(0xFFBE123C);
}

abstract final class AppSpacing {
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
}

abstract final class AppRadii {
  static const double sm = 12.0;
  static const double md = 18.0;
  static const double lg = 24.0;
  static const double pill = 999.0;
}

abstract final class AppSizes {
  static const double minTouchTarget = 48.0;
  static const double glassBorderWidth = 1.0;
  static const double headerBlurSigma = 18.0;
  static const double progressBarHeight = 8.0;
}

/// Editorial typography hierarchy aligned with Stitch (`Manrope` headings +
/// `Inter` body) using bundled offline `.ttf` assets under `assets/fonts/`.
abstract final class AppTypography {
  static const String displayFontFamily = 'Manrope';
  static const String bodyFontFamily = 'Inter';

  static TextTheme buildTextTheme({
    required Color primary,
    required Color secondary,
  }) {
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        height: 1.2,
        color: primary,
      ),
      headlineMedium: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.25,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        height: 1.3,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.35,
        color: primary,
      ),
      titleSmall: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: primary,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: secondary,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: secondary,
      ),
      labelLarge: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: primary,
      ),
      labelMedium: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: secondary,
      ),
      labelSmall: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: secondary,
      ),
    );
  }
}
