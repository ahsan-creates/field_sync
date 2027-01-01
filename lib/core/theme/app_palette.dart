import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_colors.dart';

/// The colors that differ between light and dark. Widgets read them as
/// `context.colors`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.accentText,
    required this.success,
    required this.pending,
    required this.failed,
    required this.error,
    required this.fillSubtle,
    required this.fill,
    required this.fillStrong,
    required this.border,
    required this.placeholder,
    required this.muted,
  });

  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color accentText;
  final Color success;
  final Color pending;
  final Color failed;
  final Color error;
  final Color fillSubtle;
  final Color fill;
  final Color fillStrong;
  final Color border;
  final Color placeholder;
  final Color muted;

  static const AppPalette light = AppPalette(
    background: AppColors.background,
    surface: Color(0xFFFFFFFF),
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    primary: AppColors.primary,
    onPrimary: Color(0xFFFFFFFF),
    accent: AppColors.accent,
    accentText: AppColors.accentText,
    success: AppColors.success,
    pending: AppColors.pending,
    failed: AppColors.failed,
    error: AppColors.error,
    fillSubtle: AppColors.fillSubtle,
    fill: AppColors.fill,
    fillStrong: AppColors.fillStrong,
    border: AppColors.border,
    placeholder: AppColors.placeholder,
    muted: AppColors.muted,
  );

  static const AppPalette dark = AppPalette(
    background: Color(0xFF121412),
    surface: Color(0xFF1E211E),
    textPrimary: Color(0xFFE6E8E6),
    textSecondary: Color(0xFFA8ADA8),
    primary: Color(0xFF81C784),
    onPrimary: Color(0xFF0B2A10),
    accent: Color(0xFFFFA04D),
    accentText: Color(0xFFFFA04D),
    success: Color(0xFF81C784),
    pending: Color(0xFFFFA04D),
    failed: Color(0xFFFF8A80),
    error: Color(0xFFFF8A80),
    fillSubtle: Color(0xFF1B1E1B),
    fill: Color(0xFF242824),
    fillStrong: Color(0xFF2E332E),
    border: Color(0xFF3A403A),
    placeholder: Color(0xFF6B726B),
    muted: Color(0xFF8A918A),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      success: Color.lerp(success, other.success, t)!,
      pending: Color.lerp(pending, other.pending, t)!,
      failed: Color.lerp(failed, other.failed, t)!,
      error: Color.lerp(error, other.error, t)!,
      fillSubtle: Color.lerp(fillSubtle, other.fillSubtle, t)!,
      fill: Color.lerp(fill, other.fill, t)!,
      fillStrong: Color.lerp(fillStrong, other.fillStrong, t)!,
      border: Color.lerp(border, other.border, t)!,
      placeholder: Color.lerp(placeholder, other.placeholder, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
