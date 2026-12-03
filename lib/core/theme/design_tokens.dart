import 'package:flutter/material.dart';

/// Brand, surface, and semantic color tokens for the Liquid Glass design system
/// (`01-prd-resolution-management.md` §10.2).
abstract final class AppColors {
  // Brand Accent Palette (Blue, Pink, Orange)
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color accentBlueBright = Color(0xFF60A5FA);
  static const Color accentBlueDeep = Color(0xFF1D4ED8);

  static const Color accentPink = Color(0xFFEC4899);
  static const Color accentPinkBright = Color(0xFFF472B6);
  static const Color accentPinkDeep = Color(0xFFBE185D);

  static const Color accentOrange = Color(0xFFF97316);
  static const Color accentOrangeBright = Color(0xFFFB923C);
  static const Color accentOrangeDeep = Color(0xFFC2410C);

  // Dark Mode — Deep Black Surfaces (subtly translucent glass)
  static const Color darkCanvas = Color(0xFF050608);
  static const Color darkSurfaceElevated = Color(0xFF0E121B);
  static const Color darkGlassFillStart = Color(0xC2131826); // 76% opacity
  static const Color darkGlassFillEnd = Color(0xAD0B0E17); // 68% opacity
  static const Color darkHeaderGlassFill = Color(0xBF0A0D14); // 75% opacity
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextMuted = Color(0xFF94A3B8);

  // Light Mode — Frosted White Surfaces (elegant, low-saturation scrims)
  static const Color lightCanvas = Color(0xFFF4F6FA);
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  static const Color lightGlassFillStart = Color(0xE0FFFFFF); // 88% opacity
  static const Color lightGlassFillEnd = Color(0xCCF7F9FD); // 80% opacity
  static const Color lightHeaderGlassFill = Color(0xD9FFFFFF); // 85% opacity
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF334155);
  static const Color lightTextMuted = Color(0xFF475569);

  // Semantic Status Hues (always paired with icons + labels)
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldDeep = Color(0xFF047857);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberDeep = Color(0xFFB45309);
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

/// Editorial typography hierarchy supporting dynamic text scaling.
abstract final class AppTypography {
  static TextTheme buildTextTheme({
    required Color primary,
    required Color secondary,
  }) {
    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: primary,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: primary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: secondary,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: primary,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: secondary,
      ),
    );
  }
}
