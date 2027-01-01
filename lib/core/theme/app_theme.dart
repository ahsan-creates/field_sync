import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';

import 'package:field_sync/core/theme/app_colors.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/core/theme/app_radius.dart';
import 'package:field_sync/core/theme/app_typography.dart';

class AppTheme {
  AppTheme._();

  static final ThemeData light = FlexThemeData.light(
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
      appBarCenterTitle: false,
      fabRadius: AppRadius.floating,
      useM2StyleDividerInM3: true,
      alignedDropdown: true,
      useInputDecoratorThemeInDialogs: true,
      cardRadius: AppRadius.card,
      outlinedButtonRadius: AppRadius.card,
      elevatedButtonRadius: AppRadius.card,
      filledButtonRadius: AppRadius.card,
      textButtonRadius: AppRadius.card,
      inputDecoratorRadius: AppRadius.card,
      inputDecoratorBorderType: FlexInputBorderType.outline,
    ),
    visualDensity: FlexColorScheme.comfortablePlatformDensity,
    useMaterial3: true,
    // Buttons and switches keep a touch area of at least 48 pixels.
    materialTapTargetSize: MaterialTapTargetSize.padded,
    fontFamily: 'Outfit',
    textTheme: AppTypography.textTheme,
    primaryTextTheme: AppTypography.textTheme,
  ).copyWith(extensions: const [AppPalette.light]);

  static final ThemeData dark = FlexThemeData.dark(
    colors: FlexSchemeColor(
      primary: AppPalette.dark.primary,
      primaryContainer: const Color(0xFF1F4D23),
      secondary: const Color(0xFFA5D6A7),
      secondaryContainer: const Color(0xFF24402A),
      tertiary: AppPalette.dark.accent,
      tertiaryContainer: const Color(0xFF5C2E00),
      appBarColor: const Color(0xFF24402A),
      error: AppPalette.dark.error,
    ),
    surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
    blendLevel: 7,
    subThemesData: const FlexSubThemesData(
      blendOnLevel: 10,
      blendOnColors: false,
      useMaterial3Typography: true,
      appBarCenterTitle: false,
      fabRadius: AppRadius.floating,
      useM2StyleDividerInM3: true,
      alignedDropdown: true,
      useInputDecoratorThemeInDialogs: true,
      cardRadius: AppRadius.card,
      outlinedButtonRadius: AppRadius.card,
      elevatedButtonRadius: AppRadius.card,
      filledButtonRadius: AppRadius.card,
      textButtonRadius: AppRadius.card,
      inputDecoratorRadius: AppRadius.card,
      inputDecoratorBorderType: FlexInputBorderType.outline,
    ),
    visualDensity: FlexColorScheme.comfortablePlatformDensity,
    useMaterial3: true,
    // Buttons and switches keep a touch area of at least 48 pixels.
    materialTapTargetSize: MaterialTapTargetSize.padded,
    fontFamily: 'Outfit',
    textTheme: AppTypography.textTheme,
    primaryTextTheme: AppTypography.textTheme,
  ).copyWith(extensions: const [AppPalette.dark]);
}
