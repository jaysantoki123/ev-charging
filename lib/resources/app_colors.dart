import 'package:flutter/material.dart';

/// Central Color Resource definitions & Palette Arrays
class AppColors {
  AppColors._();

  // ─── Primary Kinetic Colors ───
  static const Color primary = Color(0xFF006C49);
  static const Color primaryHover = Color(0xFF00573A);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF10B981);
  static const Color onPrimaryContainer = Color(0xFF00422B);
  static const Color inversePrimary = Color(0xFF4EDEA3);

  // ─── Accent & UI Colors ───
  static const Color accent = Color(0xFF10B981);
  static const Color accentLight = Color(0xFFD1FAE5);
  static const Color brandGreen = Color(0xFF1FA463);
  static const Color iconGreen = Color(0xFF22C55E);

  // ─── Surfaces & Backgrounds ───
  static const Color background = Color(0xFFF4FBF4);
  static const Color surface = Color(0xFFF4FBF4);
  static const Color surfaceDim = Color(0xFFD4DCD5);
  static const Color surfaceBright = Color(0xFFF4FBF4);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFE2EBE2);
  static const Color onSurface = Color(0xFF161D19);
  static const Color onSurfaceVariant = Color(0xFF3C4A42);

  // ─── Dark Sidebar & Navigation ───
  static const Color sidebarBg = Color(0xFF0C1322);
  static const Color sidebarHover = Color(0xFF152238);
  static const Color sidebarBorder = Color(0xFF1E293B);
  static const Color textMuted = Color(0xFF94A3B8);

  // ─── Status & Telemetry Indicators ───
  static const Color success = Color(0xFF15803D);
  static const Color successBg = Color(0xFFDCFCE7);
  static const Color charging = Color(0xFF1D4ED8);
  static const Color chargingBg = Color(0xFFDBEAFE);
  static const Color warning = Color(0xFFB45309);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorBg = Color(0xFFFEE2E2);
  static const Color offline = Color(0xFF64748B);
  static const Color offlineBg = Color(0xFFF1F5F9);

  // ==========================================================================
  // COLOR ARRAYS & LISTS
  // ==========================================================================

  /// Array list of Primary Green Gradient & Shades (Lightest to Darkest)
  static const List<Color> primaryPalette = [
    Color(0xFFE6F4EA), // 50
    Color(0xFFC3E3D1), // 100
    Color(0xFF86CCA9), // 200
    Color(0xFF4EDEA3), // 300
    Color(0xFF10B981), // 400 (Electric Emerald)
    Color(0xFF1FA463), // 500 (Brand Green)
    Color(0xFF006C49), // 600 (Primary Kinetic)
    Color(0xFF00573A), // 700
    Color(0xFF00422B), // 800
    Color(0xFF002919), // 900
  ];

  /// Array list of Surface Elevations & Background Tones
  static const List<Color> surfaceShades = [
    Color(0xFFFFFFFF), // Lowest / Card
    Color(0xFFF8FAF8), // Ultra light
    Color(0xFFF4FBF4), // Base surface
    Color(0xFFEEF6EE), // Container low
    Color(0xFFE8F0E9), // Container medium
    Color(0xFFDDE4DD), // Container highest
  ];

  /// Array list of Status Colors for live charging telemetry
  static const List<Color> statusColorList = [
    Color(0xFF15803D), // [0] Available / Active
    Color(0xFF1D4ED8), // [1] Charging / In-Session
    Color(0xFFB45309), // [2] Maintenance / Warning
    Color(0xFFDC2626), // [3] Fault / Error
    Color(0xFF64748B), // [4] Offline / Idle
  ];

  /// Array list of Status Background Tint Colors
  static const List<Color> statusBgColorList = [
    Color(0xFFDCFCE7), // [0] Available Tint
    Color(0xFFDBEAFE), // [1] Charging Tint
    Color(0xFFFEF3C7), // [2] Maintenance Tint
    Color(0xFFFEE2E2), // [3] Fault Tint
    Color(0xFFF1F5F9), // [4] Offline Tint
  ];

  /// Array list of Gradient Color Pairs for Cards and Banners
  static const List<List<Color>> gradientPresets = [
    [Color(0xFF006C49), Color(0xFF10B981)], // Kinetic Emerald
    [Color(0xFF0C1322), Color(0xFF152238)], // Midnight Dark Slate
    [Color(0xFF0284C7), Color(0xFF0EA5E9)], // Electric Sky Blue
    [Color(0xFF059669), Color(0xFF34D399)], // Spring Green
    [Color(0xFF7C3AED), Color(0xFFA855F7)], // Cyber Purple
    [Color(0xFFD97706), Color(0xFFF59E0B)], // Solar Amber
  ];

  /// Array list of Battery Level Colors (Critical -> Low -> Medium -> Full)
  static const List<Color> batteryLevelColors = [
    Color(0xFFDC2626), // 0% - 20% (Critical Red)
    Color(0xFFF59E0B), // 21% - 50% (Warning Amber)
    Color(0xFF3B82F6), // 51% - 80% (Charging Blue)
    Color(0xFF10B981), // 81% - 100% (Full Emerald)
  ];

  /// Pick battery level color from array based on percentage
  static Color getBatteryColor(int percentage) {
    if (percentage <= 20) return batteryLevelColors[0];
    if (percentage <= 50) return batteryLevelColors[1];
    if (percentage <= 80) return batteryLevelColors[2];
    return batteryLevelColors[3];
  }
}
