import 'package:field_sync/core/theme/app_radius.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/core/theme/app_spacing.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.color,
    this.borderSide,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final BorderSide? borderSide;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: color ?? context.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.md,
        // An edge keeps cards apart from the background in bright light.
        side: borderSide ?? BorderSide(color: context.colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
          child: child,
        ),
      ),
    );
  }
}
