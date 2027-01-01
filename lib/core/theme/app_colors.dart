import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1B5E20); // Forest Green
  static const Color secondary = Color(0xFF2E7D32);
  static const Color accent = Color(0xFFFF6D00); // Safety Orange

  /// [accent] darkened until text in it is readable on a light background.
  static const Color accentText = Color(0xFFB34700);

  static const Color background = Color(0xFFF5F5F5);
  static const Color error = Color(0xFFC62828);

  // Text and status colors are dark enough for small text (4.5:1).
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF5F5F5F);

  // Neutral grays for fills, borders and placeholder icons.
  static const Color fillSubtle = Color(0xFFFAFAFA);
  static const Color fill = Color(0xFFF5F5F5);
  static const Color fillStrong = Color(0xFFEEEEEE);
  static const Color border = Color(0xFFE0E0E0);
  static const Color placeholder = Color(0xFFBDBDBD);
  static const Color muted = Color(0xFF9E9E9E);

  static const Color success = Color(0xFF1F6B23);
  static const Color pending = Color(0xFF9E3F00);
  static const Color failed = Color(0xFFB71C1C);

  // Over photos, whatever the theme.
  static const Color photoBackdrop = Color(0xFF000000);
  static const Color onPhoto = Color(0xFFFFFFFF);
  static const Color photoScrim = Color(0x8A000000);

  /// Text on [primary] where it is used as a fill in both themes.
  static const Color onBrand = Color(0xFFFFFFFF);
}
