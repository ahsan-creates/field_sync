import 'package:field_sync/core/theme/app_radius.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/l10n/l10n.dart';

enum StatusType { synced, pending, failed, notUploaded }

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.type});

  final StatusType type;

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    IconData icon;

    switch (type) {
      case StatusType.synced:
        color = context.colors.success;
        label = context.l10n.statusSynced;
        icon = Icons.check_circle_outline;
        break;
      case StatusType.pending:
        color = context.colors.pending;
        label = context.l10n.statusPending;
        icon = Icons.access_time;
        break;
      case StatusType.failed:
        color = context.colors.failed;
        label = context.l10n.statusFailed;
        icon = Icons.error_outline;
        break;
      case StatusType.notUploaded:
        color = context.colors.textSecondary;
        label = context.l10n.statusNotUploaded;
        icon = Icons.cloud_off_outlined;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.pill,
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class StatBlock extends StatelessWidget {
  const StatBlock({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color ?? context.colors.primary, size: 24),
        const SizedBox(height: AppSpacing.sm),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(color: context.colors.textPrimary),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.colors.textSecondary),
        ),
      ],
    );
  }
}
