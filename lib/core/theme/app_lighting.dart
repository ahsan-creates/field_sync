import 'package:material_ui/material_ui.dart';

/// The glass and ambient light settings, kept together so that the look can be
/// tuned, or turned off, in one place. The light comes from the top left.
class AppLighting {
  AppLighting._();

  /// False draws floating layers solid.
  static const bool glassEnabled = true;

  static const double blurSigma = 16;

  /// High enough that text stays readable whatever scrolls behind.
  static const double glassOpacity = 0.92;

  static const double highlightOpacityLight = 0.7;
  static const double highlightOpacityDark = 0.12;

  static const Alignment source = Alignment(-1, -0.8);
  static const Alignment reflection = Alignment(1, 0.8);
  static const double glowRadius = 1.1;

  static const double glowOpacityLight = 0.05;
  static const double glowOpacityDark = 0.10;
  static const double reflectionOpacityLight = 0.03;
  static const double reflectionOpacityDark = 0.04;
}
