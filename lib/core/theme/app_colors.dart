import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1B5E20); // Forest Green
  static const Color secondary = Color(0xFF2E7D32);
  static const Color accent = Color(0xFFFF6D00); // Safety Orange

  /// [accent] darkened until text in it is readable on a light background.
  static const Color accentText = Color(0xFFB34700);

  static const Color background = Color(0xFFF5F5F5);
  static const Color error = Color(0xFFD32F2F);

  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);

  // Neutral grays for fills, borders and placeholder icons.
  static const Color fillSubtle = Color(0xFFFAFAFA);
  static const Color fill = Color(0xFFF5F5F5);
  static const Color fillStrong = Color(0xFFEEEEEE);
  static const Color border = Color(0xFFE0E0E0);
  static const Color placeholder = Color(0xFFBDBDBD);
  static const Color muted = Color(0xFF9E9E9E);

  static const Color success = Color(0xFF388E3C);
  static const Color pending = Color(0xFFFF6D00);
  static const Color failed = Color(0xFFD32F2F);
}
