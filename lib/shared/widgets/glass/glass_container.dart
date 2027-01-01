import 'dart:ui';

import 'package:field_sync/core/theme/app_lighting.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/core/theme/app_shadows.dart';
import 'package:material_ui/material_ui.dart';

/// A translucent surface for layers that float over others. Solid when the
/// phone asks for high contrast.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    required this.borderRadius,
  });

  final Widget child;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final glass =
        AppLighting.glassEnabled && !MediaQuery.highContrastOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = context.colors.surface;

    final Widget panel = DecoratedBox(
      decoration: BoxDecoration(
        color: glass
            ? surface.withValues(alpha: AppLighting.glassOpacity)
            : surface,
        borderRadius: borderRadius,
        // The edge facing the light.
        border: Border.all(
          color: Colors.white.withValues(
            alpha: dark
                ? AppLighting.highlightOpacityDark
                : AppLighting.highlightOpacityLight,
          ),
        ),
      ),
      // So that ink shows on the glass rather than behind it.
      child: Material(type: MaterialType.transparency, child: child),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: AppShadows.floating,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: glass
            ? BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: AppLighting.blurSigma,
                  sigmaY: AppLighting.blurSigma,
                ),
                child: panel,
              )
            : panel,
      ),
    );
  }
}
