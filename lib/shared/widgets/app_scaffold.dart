import 'package:field_sync/core/theme/app_lighting.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// A [Scaffold] lit from the top left, behind its content only.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        // The content passes under the bar, and shows through its glass.
        extendBody: bottomNavigationBar != null,
        appBar: appBar,
        body: body,
        bottomNavigationBar: bottomNavigationBar,
      ),
    );
  }
}

/// Two faint glows over the background color: the light, and its reflection.
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (MediaQuery.highContrastOf(context)) {
      return ColoredBox(color: colors.background, child: child);
    }
    final dark = Theme.of(context).brightness == Brightness.dark;

    return ColoredBox(
      color: colors.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _glow(
                  AppLighting.source,
                  colors.primary,
                  dark
                      ? AppLighting.glowOpacityDark
                      : AppLighting.glowOpacityLight,
                ),
                _glow(
                  AppLighting.reflection,
                  colors.accent,
                  dark
                      ? AppLighting.reflectionOpacityDark
                      : AppLighting.reflectionOpacityLight,
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }

  Widget _glow(Alignment center, Color color, double opacity) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: center,
        radius: AppLighting.glowRadius,
        colors: [
          color.withValues(alpha: opacity),
          color.withValues(alpha: 0),
        ],
      ),
    ),
  );
}
