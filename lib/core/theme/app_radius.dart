import 'package:flutter/widgets.dart';

class AppRadius {
  AppRadius._();

  static const double chip = 8;

  /// Cards, fields and buttons.
  static const double card = 12;

  /// Layers that float over the screen: sheets, dialogs and bars.
  static const double floating = 24;

  static const BorderRadius sm = BorderRadius.all(Radius.circular(chip));
  static const BorderRadius md = BorderRadius.all(Radius.circular(card));
  static const BorderRadius dialog = BorderRadius.all(
    Radius.circular(floating),
  );
  static const BorderRadius sheet = BorderRadius.vertical(
    top: Radius.circular(floating),
  );
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
}
