import 'package:flutter/material.dart';

import 'design_tokens.dart';

/// Immutable foreground + surface tint pair for accessible status & priority pills.
@immutable
class StatusTone {
  const StatusTone({
    required this.foreground,
    required this.background,
    required this.border,
  });

  final Color foreground;
  final Color background;
  final Color border;

  static StatusTone lerp(StatusTone a, StatusTone b, double t) {
    return StatusTone(
      foreground: Color.lerp(a.foreground, b.foreground, t) ?? a.foreground,
      background: Color.lerp(a.background, b.background, t) ?? a.background,
      border: Color.lerp(a.border, b.border, t) ?? a.border,
    );
  }
}

/// `ThemeExtension` encapsulating all Liquid Glass tokens for Light & Dark modes.
@immutable
class LiquidGlassThemeExtension
    extends ThemeExtension<LiquidGlassThemeExtension> {
  const LiquidGlassThemeExtension({
    required this.canvasColor,
    required this.surfaceElevated,
    required this.ambientBlueGlow,
    required this.ambientPinkGlow,
    required this.ambientOrangeGlow,
    required this.headerGlassFill,
    required this.headerBorderColor,
    required this.cardFillStart,
    required this.cardFillEnd,
    required this.cardBorderStart,
    required this.cardBorderMid,
    required this.cardBorderEnd,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accentBlue,
    required this.accentViolet,
    required this.accentPink,
    required this.accentOrange,
    required this.trackBackground,
    required this.activeTone,
    required this.pausedTone,
    required this.completedTone,
    required this.notAchievedTone,
    required this.draftTone,
    required this.archivedTone,
  });

  final Color canvasColor;
  final Color surfaceElevated;
  final Color ambientBlueGlow;
  final Color ambientPinkGlow;
  final Color ambientOrangeGlow;
  final Color headerGlassFill;
  final Color headerBorderColor;
  final Color cardFillStart;
  final Color cardFillEnd;
  final Color cardBorderStart;
  final Color cardBorderMid;
  final Color cardBorderEnd;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accentBlue;
  final Color accentViolet;
  final Color accentPink;
  final Color accentOrange;
  final Color trackBackground;
  final StatusTone activeTone;
  final StatusTone pausedTone;
  final StatusTone completedTone;
  final StatusTone notAchievedTone;
  final StatusTone draftTone;
  final StatusTone archivedTone;

  static const LiquidGlassThemeExtension light = LiquidGlassThemeExtension(
    canvasColor: AppColors.lightCanvas,
    surfaceElevated: AppColors.lightSurfaceElevated,
    ambientBlueGlow: Color(0x1C3B82F6),
    ambientPinkGlow: Color(0x14EC4899),
    ambientOrangeGlow: Color(0x14F97316),
    headerGlassFill: AppColors.lightHeaderGlassFill,
    headerBorderColor: AppColors.lightDivider,
    cardFillStart: AppColors.lightGlassFillStart,
    cardFillEnd: AppColors.lightGlassFillEnd,
    cardBorderStart: Color(0x472563EB),
    cardBorderMid: Color(0x477C3AED),
    cardBorderEnd: Color(0x6BF97316),
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    accentBlue: AppColors.accentBlueLight,
    accentViolet: AppColors.accentViolet,
    accentPink: AppColors.accentPinkDeep,
    accentOrange: AppColors.accentOrangeDeep,
    trackBackground: Color(0x170F172A),
    activeTone: StatusTone(
      foreground: AppColors.accentBlueDeep,
      background: Color(0x1F3B82F6),
      border: Color(0x4D3B82F6),
    ),
    pausedTone: StatusTone(
      foreground: AppColors.amberDeep,
      background: Color(0x24F59E0B),
      border: Color(0x52F59E0B),
    ),
    completedTone: StatusTone(
      foreground: AppColors.emeraldDeep,
      background: Color(0x1F047857),
      border: Color(0x4D047857),
    ),
    notAchievedTone: StatusTone(
      foreground: AppColors.accentPinkDeep,
      background: Color(0x1FEC4899),
      border: Color(0x4DEC4899),
    ),
    draftTone: StatusTone(
      foreground: AppColors.slateDeep,
      background: Color(0x1A64748B),
      border: Color(0x4064748B),
    ),
    archivedTone: StatusTone(
      foreground: AppColors.slateDeep,
      background: Color(0x1464748B),
      border: Color(0x3364748B),
    ),
  );

  static const LiquidGlassThemeExtension dark = LiquidGlassThemeExtension(
    canvasColor: AppColors.darkCanvas,
    surfaceElevated: AppColors.darkSurfaceElevated,
    ambientBlueGlow: Color(0x3D3B82F6),
    ambientPinkGlow: Color(0x30EC4899),
    ambientOrangeGlow: Color(0x38F97316),
    headerGlassFill: AppColors.darkHeaderGlassFill,
    headerBorderColor: AppColors.darkDivider,
    cardFillStart: AppColors.darkGlassFillStart,
    cardFillEnd: AppColors.darkGlassFillEnd,
    cardBorderStart: Color(0x4D60A5FA),
    cardBorderMid: Color(0x4DA78BFA),
    cardBorderEnd: Color(0x73FB923C),
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
    accentBlue: AppColors.accentBlueBright,
    accentViolet: AppColors.accentVioletBright,
    accentPink: AppColors.accentPinkBright,
    accentOrange: AppColors.accentOrangeBright,
    trackBackground: Color(0x24FFFFFF),
    activeTone: StatusTone(
      foreground: AppColors.accentBlueBright,
      background: Color(0x2E3B82F6),
      border: Color(0x6660A5FA),
    ),
    pausedTone: StatusTone(
      foreground: AppColors.amberBright,
      background: Color(0x29F59E0B),
      border: Color(0x66FBBF24),
    ),
    completedTone: StatusTone(
      foreground: AppColors.emerald,
      background: Color(0x2934D399),
      border: Color(0x6634D399),
    ),
    notAchievedTone: StatusTone(
      foreground: AppColors.accentPinkBright,
      background: Color(0x29EC4899),
      border: Color(0x66F472B6),
    ),
    draftTone: StatusTone(
      foreground: AppColors.darkTextSecondary,
      background: Color(0x2494A3B8),
      border: Color(0x4D94A3B8),
    ),
    archivedTone: StatusTone(
      foreground: AppColors.darkTextMuted,
      background: Color(0x1C64748B),
      border: Color(0x3D64748B),
    ),
  );

  @override
  LiquidGlassThemeExtension copyWith({
    Color? canvasColor,
    Color? surfaceElevated,
    Color? ambientBlueGlow,
    Color? ambientPinkGlow,
    Color? ambientOrangeGlow,
    Color? headerGlassFill,
    Color? headerBorderColor,
    Color? cardFillStart,
    Color? cardFillEnd,
    Color? cardBorderStart,
    Color? cardBorderMid,
    Color? cardBorderEnd,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accentBlue,
    Color? accentViolet,
    Color? accentPink,
    Color? accentOrange,
    Color? trackBackground,
    StatusTone? activeTone,
    StatusTone? pausedTone,
    StatusTone? completedTone,
    StatusTone? notAchievedTone,
    StatusTone? draftTone,
    StatusTone? archivedTone,
  }) {
    return LiquidGlassThemeExtension(
      canvasColor: canvasColor ?? this.canvasColor,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      ambientBlueGlow: ambientBlueGlow ?? this.ambientBlueGlow,
      ambientPinkGlow: ambientPinkGlow ?? this.ambientPinkGlow,
      ambientOrangeGlow: ambientOrangeGlow ?? this.ambientOrangeGlow,
      headerGlassFill: headerGlassFill ?? this.headerGlassFill,
      headerBorderColor: headerBorderColor ?? this.headerBorderColor,
      cardFillStart: cardFillStart ?? this.cardFillStart,
      cardFillEnd: cardFillEnd ?? this.cardFillEnd,
      cardBorderStart: cardBorderStart ?? this.cardBorderStart,
      cardBorderMid: cardBorderMid ?? this.cardBorderMid,
      cardBorderEnd: cardBorderEnd ?? this.cardBorderEnd,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accentBlue: accentBlue ?? this.accentBlue,
      accentViolet: accentViolet ?? this.accentViolet,
      accentPink: accentPink ?? this.accentPink,
      accentOrange: accentOrange ?? this.accentOrange,
      trackBackground: trackBackground ?? this.trackBackground,
      activeTone: activeTone ?? this.activeTone,
      pausedTone: pausedTone ?? this.pausedTone,
      completedTone: completedTone ?? this.completedTone,
      notAchievedTone: notAchievedTone ?? this.notAchievedTone,
      draftTone: draftTone ?? this.draftTone,
      archivedTone: archivedTone ?? this.archivedTone,
    );
  }

  @override
  LiquidGlassThemeExtension lerp(
    covariant ThemeExtension<LiquidGlassThemeExtension>? other,
    double t,
  ) {
    if (other is! LiquidGlassThemeExtension) return this;
    return LiquidGlassThemeExtension(
      canvasColor: Color.lerp(canvasColor, other.canvasColor, t) ?? canvasColor,
      surfaceElevated:
          Color.lerp(surfaceElevated, other.surfaceElevated, t) ??
          surfaceElevated,
      ambientBlueGlow:
          Color.lerp(ambientBlueGlow, other.ambientBlueGlow, t) ??
          ambientBlueGlow,
      ambientPinkGlow:
          Color.lerp(ambientPinkGlow, other.ambientPinkGlow, t) ??
          ambientPinkGlow,
      ambientOrangeGlow:
          Color.lerp(ambientOrangeGlow, other.ambientOrangeGlow, t) ??
          ambientOrangeGlow,
      headerGlassFill:
          Color.lerp(headerGlassFill, other.headerGlassFill, t) ??
          headerGlassFill,
      headerBorderColor:
          Color.lerp(headerBorderColor, other.headerBorderColor, t) ??
          headerBorderColor,
      cardFillStart:
          Color.lerp(cardFillStart, other.cardFillStart, t) ?? cardFillStart,
      cardFillEnd: Color.lerp(cardFillEnd, other.cardFillEnd, t) ?? cardFillEnd,
      cardBorderStart:
          Color.lerp(cardBorderStart, other.cardBorderStart, t) ??
          cardBorderStart,
      cardBorderMid:
          Color.lerp(cardBorderMid, other.cardBorderMid, t) ?? cardBorderMid,
      cardBorderEnd:
          Color.lerp(cardBorderEnd, other.cardBorderEnd, t) ?? cardBorderEnd,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      accentBlue: Color.lerp(accentBlue, other.accentBlue, t) ?? accentBlue,
      accentViolet:
          Color.lerp(accentViolet, other.accentViolet, t) ?? accentViolet,
      accentPink: Color.lerp(accentPink, other.accentPink, t) ?? accentPink,
      accentOrange:
          Color.lerp(accentOrange, other.accentOrange, t) ?? accentOrange,
      trackBackground:
          Color.lerp(trackBackground, other.trackBackground, t) ??
          trackBackground,
      activeTone: StatusTone.lerp(activeTone, other.activeTone, t),
      pausedTone: StatusTone.lerp(pausedTone, other.pausedTone, t),
      completedTone: StatusTone.lerp(completedTone, other.completedTone, t),
      notAchievedTone: StatusTone.lerp(
        notAchievedTone,
        other.notAchievedTone,
        t,
      ),
      draftTone: StatusTone.lerp(draftTone, other.draftTone, t),
      archivedTone: StatusTone.lerp(archivedTone, other.archivedTone, t),
    );
  }
}

extension LiquidGlassBuildContext on BuildContext {
  LiquidGlassThemeExtension get glass =>
      Theme.of(this).extension<LiquidGlassThemeExtension>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? LiquidGlassThemeExtension.dark
          : LiquidGlassThemeExtension.light);
}
