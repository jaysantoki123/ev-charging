import 'package:flutter/material.dart';
export '../resources/app_resources.dart';

/// Kinetic Energy Design System - Theme Colors, Typography, Shapes & Spacing
class KineticColors {
  KineticColors._();

  static const Color surface = Color(0xFFF4FBF4);
  static const Color surfaceDim = Color(0xFFD4DCD5);
  static const Color surfaceBright = Color(0xFFF4FBF4);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFEEF6EE);
  static const Color surfaceContainer = Color(0xFFE8F0E9);
  static const Color surfaceContainerHigh = Color(0xFFE3EAE3);
  static const Color surfaceContainerHighest = Color(0xFFDDE4DD);

  static const Color onSurface = Color(0xFF161D19);
  static const Color onSurfaceVariant = Color(0xFF3C4A42);
  static const Color inverseSurface = Color(0xFF2B322D);
  static const Color inverseOnSurface = Color(0xFFEBF3EB);

  static const Color outline = Color(0xFF6C7A71);
  static const Color outlineVariant = Color(0xFFBBCABF);
  static const Color surfaceTint = Color(0xFF006C49);

  static const Color primary = Color(0xFF006C49);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF10B981); // Electric Emerald
  static const Color onPrimaryContainer = Color(0xFF00422B);
  static const Color inversePrimary = Color(0xFF4EDEA3);

  static const Color secondary = Color(0xFF565E74);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFDAE2FD);
  static const Color onSecondaryContainer = Color(0xFF5C647A);

  static const Color tertiary = Color(0xFFA43A3A);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFFC7C78);
  static const Color onTertiaryContainer = Color(0xFF711419);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color background = Color(0xFFF4FBF4);
  static const Color onBackground = Color(0xFF161D19);
  static const Color surfaceVariant = Color(0xFFDDE4DD);

  // Extended Brand & UI Colors
  static const Color brandGreen = Color(0xFF1FA463);
  static const Color iconGreen = Color(0xFF22C55E);
  static const Color disabledButton = Color(0xFFACB1B8);
  static const Color infoCardBg = Color(0xFFF7FCF9);
}

class KineticTypography {
  KineticTypography._();

  static const String fontFamily = 'Inter';

  static TextStyle displayLg({Color color = KineticColors.onSurface}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 32.0,
      fontWeight: FontWeight.w700,
      height: 40.0 / 32.0,
      letterSpacing: -0.64,
      color: color,
    );
  }

  static TextStyle displayLgMobile({Color color = KineticColors.primary}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 28.0,
      fontWeight: FontWeight.w700,
      height: 36.0 / 28.0,
      letterSpacing: -0.56,
      color: color,
    );
  }

  static TextStyle headlineMd({Color color = KineticColors.onSurface}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 24.0,
      fontWeight: FontWeight.w700,
      height: 32.0 / 24.0,
      color: color,
    );
  }

  static TextStyle titleSm({Color color = KineticColors.onSurface}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
      height: 24.0 / 18.0,
      color: color,
    );
  }

  static TextStyle bodyLg({Color color = KineticColors.onSurfaceVariant}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 16.0,
      fontWeight: FontWeight.w400,
      height: 24.0 / 16.0,
      color: color,
    );
  }

  static TextStyle bodySm({Color color = KineticColors.onSurfaceVariant}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 14.0,
      fontWeight: FontWeight.w400,
      height: 20.0 / 14.0,
      color: color,
    );
  }

  static TextStyle labelCaps({Color color = KineticColors.onSurfaceVariant}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: 12.0,
      fontWeight: FontWeight.w700,
      height: 16.0 / 12.0,
      letterSpacing: 0.6,
      color: color,
    );
  }
}

class KineticRadius {
  KineticRadius._();

  static const double sm = 4.0;
  static const double borderDefault = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double full = 9999.0;

  static BorderRadius get smRadius => BorderRadius.circular(sm);
  static BorderRadius get mdRadius => BorderRadius.circular(md);
  static BorderRadius get lgRadius => BorderRadius.circular(lg);
  static BorderRadius get xlRadius => BorderRadius.circular(xl);
  static BorderRadius get fullRadius => BorderRadius.circular(full);
}

class KineticSpacing {
  KineticSpacing._();

  static const double unit = 4.0;
  static const double containerPadding = 20.0;
  static const double stackGapSm = 8.0;
  static const double stackGapMd = 16.0;
  static const double stackGapLg = 24.0;
  static const double gutter = 16.0;
}

class KineticThemeData {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: KineticColors.background,
      fontFamily: KineticTypography.fontFamily,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: KineticColors.primary,
        onPrimary: KineticColors.onPrimary,
        primaryContainer: KineticColors.primaryContainer,
        onPrimaryContainer: KineticColors.onPrimaryContainer,
        secondary: KineticColors.secondary,
        onSecondary: KineticColors.onSecondary,
        secondaryContainer: KineticColors.secondaryContainer,
        onSecondaryContainer: KineticColors.onSecondaryContainer,
        tertiary: KineticColors.tertiary,
        onTertiary: KineticColors.onTertiary,
        error: KineticColors.error,
        onError: KineticColors.onError,
        surface: KineticColors.surface,
        onSurface: KineticColors.onSurface,
        onSurfaceVariant: KineticColors.onSurfaceVariant,
        outline: KineticColors.outline,
        outlineVariant: KineticColors.outlineVariant,
      ),
      textTheme: TextTheme(
        displayLarge: KineticTypography.displayLg(),
        headlineMedium: KineticTypography.headlineMd(),
        titleSmall: KineticTypography.titleSm(),
        bodyLarge: KineticTypography.bodyLg(),
        bodyMedium: KineticTypography.bodySm(),
        labelSmall: KineticTypography.labelCaps(),
      ),
    );
  }
}
