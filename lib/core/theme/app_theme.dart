import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:field_sync/core/theme/app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light = FlexThemeData.light(
    colors: const FlexSchemeColor(
      primary: AppColors.primary,
      primaryContainer: Color(0xFFD0E1D2),
      secondary: AppColors.secondary,
      secondaryContainer: Color(0xFFE8F5E9),
      tertiary: AppColors.accent,
      tertiaryContainer: Color(0xFFFFCCBC),
      appBarColor: Color(0xFFE8F5E9),
      error: AppColors.error,
    ),
    surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
    blendLevel: 7,
    subThemesData: const FlexSubThemesData(
      blendOnLevel: 10,
      blendOnColors: false,
      useMaterial3Typography: true,
      useM2StyleDividerInM3: true,
      alignedDropdown: true,
      useInputDecoratorThemeInDialogs: true,
      cardRadius: 16,
      outlinedButtonRadius: 12,
      elevatedButtonRadius: 12,
      filledButtonRadius: 12,
      textButtonRadius: 12,
      inputDecoratorRadius: 12,
      inputDecoratorBorderType: FlexInputBorderType.outline,
    ),
    visualDensity: FlexColorScheme.comfortablePlatformDensity,
    useMaterial3: true,
    // Buttons and switches keep a touch area of at least 48 pixels.
    materialTapTargetSize: MaterialTapTargetSize.padded,
    fontFamily: GoogleFonts.outfit().fontFamily,
  );
}
