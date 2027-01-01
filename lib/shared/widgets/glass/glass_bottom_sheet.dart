import 'package:field_sync/core/theme/app_radius.dart';
import 'package:field_sync/shared/widgets/glass/glass_container.dart';
import 'package:material_ui/material_ui.dart';

/// A bottom sheet as tall as its contents, scrolling when that is not enough.
Future<T?> showGlassBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  builder: (context) => GlassContainer(
    borderRadius: AppRadius.sheet,
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(child: Builder(builder: builder)),
    ),
  ),
);
