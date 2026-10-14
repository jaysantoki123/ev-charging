import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_fonts.dart';

/// Central Theme Resource definitions & Theme Preset Arrays
class AppThemes {
  AppThemes._();

  // ─── 1. Kinetic Emerald Theme (Default Brand Experience) ───
  static final ThemeData kineticTheme = ThemeData(
    useMaterial3: true,
    fontFamily: AppFonts.fontFamily,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      secondary: AppColors.accent,
      onSecondary: Colors.white,
      error: AppColors.error,
      onError: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      surfaceContainerLowest: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: AppColors.onSurface),
      titleTextStyle: TextStyle(
        fontFamily: AppFonts.fontFamily,
        fontSize: 18.0,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.cardBorder, width: 1),
      ),
    ),
  );

  // ─── 2. Crisp Light Theme ───
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: AppFonts.fontFamily,
    scaffoldBackgroundColor: const Color(0xFFF8FAFC),
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF0F172A),
      onPrimary: Colors.white,
      secondary: AppColors.primary,
      onSecondary: Colors.white,
      error: AppColors.error,
      onError: Colors.white,
      surface: Colors.white,
      onSurface: Color(0xFF0F172A),
    ),
  );

  // ─── 3. Midnight Dark Theme ───
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    fontFamily: AppFonts.fontFamily,
    scaffoldBackgroundColor: const Color(0xFF0A0F1D),
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.accent,
      onPrimary: Color(0xFF0C1322),
      secondary: AppColors.primaryContainer,
      onSecondary: Colors.black,
      error: Color(0xFFEF4444),
      onError: Colors.white,
      surface: Color(0xFF131B2E),
      onSurface: Color(0xFFF1F5F9),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF131B2E),
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        fontFamily: AppFonts.fontFamily,
        fontSize: 18.0,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    ),
  );

  // ==========================================================================
  // THEME ARRAYS & LISTS
  // ==========================================================================

  /// Array list of ThemeData options available for dynamic switching
  static final List<ThemeData> availableThemes = [
    kineticTheme,
    lightTheme,
    darkTheme,
  ];

  /// Array list of Human-Readable Theme Titles
  static const List<String> themeNameList = [
    'Kinetic Emerald (Default)',
    'Crisp Light',
    'Midnight Dark',
  ];

  /// Array list of Theme Indicator Icons
  static const List<IconData> themeIconList = [
    Icons.bolt_rounded,
    Icons.light_mode_rounded,
    Icons.dark_mode_rounded,
  ];

  /// Retrieve theme preset safely by index
  static ThemeData getThemeByIndex(int index) {
    return availableThemes[index % availableThemes.length];
  }
}
