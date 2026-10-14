import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Central Typography Resource definitions & Text Style Arrays
class AppFonts {
  AppFonts._();

  // ─── Font Families ───
  static const String fontFamily = 'Inter';
  static const String headingFontFamily = 'Outfit';
  static const String fallbackFontFamily = 'Roboto';

  // ==========================================================================
  // TYPOGRAPHY ARRAYS & LISTS
  // ==========================================================================

  /// Array list of font families supported in the app
  static const List<String> availableFontFamilies = [
    'Inter',
    'Outfit',
    'Roboto',
    'sans-serif',
  ];

  /// Array list of font weights used throughout the design system
  static const List<FontWeight> weightList = [
    FontWeight.w300, // Light
    FontWeight.w400, // Regular
    FontWeight.w500, // Medium
    FontWeight.w600, // SemiBold
    FontWeight.w700, // Bold
    FontWeight.w800, // ExtraBold
  ];

  /// Array list of modular font scale sizes (in pt / dp)
  static const List<double> fontSizeScale = [
    10.0, // Caption mini
    12.0, // Caption standard
    13.5, // Body compact
    14.0, // Body regular
    16.0, // Body large / Subtitle
    18.0, // Title small
    20.0, // Title medium
    24.0, // Headline medium
    32.0, // Display large
    40.0, // Display hero
  ];

  // ─── Individual Text Style Presets ───
  static const TextStyle displayLarge = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: 32.0,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: AppColors.onSurface,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24.0,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: AppColors.onSurface,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18.0,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    color: AppColors.textMuted,
  );

  /// Array list of text styles representing the full design hierarchy
  static const List<TextStyle> hierarchyList = [
    displayLarge,
    headlineMedium,
    titleMedium,
    bodyLarge,
    bodyMedium,
    labelSmall,
  ];

  /// Get text style by hierarchy index (0 = DisplayLarge ... 5 = LabelSmall)
  static TextStyle getStyleByIndex(int index, {Color? overrideColor}) {
    final baseStyle = hierarchyList[index % hierarchyList.length];
    if (overrideColor != null) {
      return baseStyle.copyWith(color: overrideColor);
    }
    return baseStyle;
  }
}
