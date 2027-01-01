import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/core/theme/app_radius.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_spacing.dart';

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    // Read as one item, so a switch is announced with its title.
    return MergeSemantics(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: (iconColor ?? Theme.of(context).colorScheme.primary)
                .withValues(alpha: 0.1),
            borderRadius: AppRadius.sm,
          ),
          child: Icon(
            icon,
            size: 24,
            color: iconColor ?? Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: subtitle != null
            ? Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.colors.textSecondary,
                ),
              )
            : null,
        trailing:
            trailing ??
            (onTap != null ? const Icon(Icons.chevron_right, size: 24) : null),
        onTap: onTap,
      ),
    );
  }
}
