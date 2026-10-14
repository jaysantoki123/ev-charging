library;

export 'app_colors.dart';
export 'app_images.dart';
export 'app_fonts.dart';
export 'app_themes.dart';

import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_images.dart';
import 'app_fonts.dart';
import 'app_themes.dart';

/// Unified Entrypoint for Application Resources (R)
/// Access colors, images, fonts, themes, and all array lists in one place.
class AppResources {
  AppResources._();

  // ─── Resource Category Classes ───
  static const colors = AppColors;
  static const images = AppImages;
  static const fonts = AppFonts;
  static const themes = AppThemes;

  // ==========================================================================
  // TOP-LEVEL ARRAY & LIST ACCESSORS
  // ==========================================================================

  /// Array list of primary green palette shades
  static const List<Color> colorPalette = AppColors.primaryPalette;

  /// Array list of background surface shades
  static const List<Color> surfaceShades = AppColors.surfaceShades;

  /// Array list of telemetry status colors
  static const List<Color> statusColors = AppColors.statusColorList;

  /// Array list of gradient presets
  static const List<List<Color>> gradientPresets = AppColors.gradientPresets;

  /// Array list of station banner image paths
  static const List<String> stationBanners = AppImages.stationBanners;

  /// Array list of gallery imagery URLs
  static const List<String> galleryImages = AppImages.galleryImages;

  /// Array list of connector standards
  static const List<Map<String, String>> connectorTypes = AppImages.connectorTypes;

  /// Array list of supported EV vehicle brands
  static const List<String> supportedEvBrands = AppImages.supportedEvBrands;

  /// Array list of font sizes in modular scale
  static const List<double> fontSizeScale = AppFonts.fontSizeScale;

  /// Array list of typography hierarchy styles
  static const List<TextStyle> textHierarchy = AppFonts.hierarchyList;

  /// Array list of available themes
  static final List<ThemeData> themeList = AppThemes.availableThemes;

  /// Array list of theme names
  static const List<String> themeNames = AppThemes.themeNameList;
}

/// Shorthand alias R for fast IDE autocomplete (e.g. R.colors.primary, R.images.stationBanners)
typedef R = AppResources;
