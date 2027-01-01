import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/l10n/l10n.dart';

enum StatusType { synced, pending, failed }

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
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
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
        Icon(icon, color: color ?? context.colors.primary, size: 28),
        const SizedBox(height: AppSpacing.sm),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: context.colors.textPrimary,
          ),
        ),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.colors.textSecondary),
        ),
      ],
    );
  }
}
