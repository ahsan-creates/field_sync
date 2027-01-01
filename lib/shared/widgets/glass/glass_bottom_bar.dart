import 'package:field_sync/core/theme/app_radius.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/shared/widgets/glass/glass_container.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps a screen's main action within reach of a thumb.
class GlassBottomBar extends StatelessWidget {
  const GlassBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: AppRadius.sheet,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: child,
        ),
      ),
    );
  }
}
