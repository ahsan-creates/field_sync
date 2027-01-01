import 'package:material_ui/material_ui.dart';

/// The only four text sizes. Weight and color make any further difference.
class AppTypography {
  AppTypography._();

  static const double display = 32;
  static const double title = 24;
  static const double body = 16;
  static const double caption = 12;

  static const List<double> sizes = [display, title, body, caption];

  static const TextStyle _display = TextStyle(
    fontSize: display,
    height: 1.25,
    letterSpacing: 0,
    fontWeight: FontWeight.w700,
  );
  static const TextStyle _title = TextStyle(
    fontSize: title,
    height: 4 / 3,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle _body = TextStyle(
    fontSize: body,
    height: 1.5,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle _strong = TextStyle(
    fontSize: body,
    height: 1.5,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle _caption = TextStyle(
    fontSize: caption,
    height: 4 / 3,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle _label = TextStyle(
    fontSize: caption,
    height: 4 / 3,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
  );

  /// Every Material style, so that widgets' defaults keep to the four sizes.
  static const TextTheme textTheme = TextTheme(
    displayLarge: _display,
    displayMedium: _display,
    displaySmall: _display,
    headlineLarge: _display,
    headlineMedium: _display,
    headlineSmall: _title,
    titleLarge: _title,
    titleMedium: _strong,
    titleSmall: _strong,
    bodyLarge: _body,
    bodyMedium: _body,
    bodySmall: _caption,
    labelLarge: _strong,
    labelMedium: _label,
    labelSmall: _label,
  );
}
