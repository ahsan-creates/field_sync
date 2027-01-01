import 'package:material_ui/material_ui.dart';

/// Soft shadows, cast downwards by a light from the top left.
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> floating = [
    BoxShadow(color: Color(0x1F000000), blurRadius: 24, offset: Offset(0, 8)),
  ];
}
