import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_colors.dart';
import 'package:field_sync/shared/widgets/app_cards.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/l10n/l10n.dart';

class SyncHealthCard extends StatelessWidget {
  const SyncHealthCard({super.key, required this.percentage, this.onTap});

  final double percentage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Determine status message based on percentage
    final statusMsg = percentage >= 1.0
        ? context.l10n.allSynced
        : context.l10n.someUnsynced;

    return AppCard(
      color: AppColors.primary,
      borderSide: BorderSide.none,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.syncHealth,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: AppColors.onBrand),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  statusMsg,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.onBrand),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 64,
                width: 64,
                child: CircularProgressIndicator(
                  value: percentage,
                  backgroundColor: AppColors.onBrand.withValues(alpha: 0.2),
                  strokeWidth: 8,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.onBrand,
                  ),
                ),
              ),
              // Shrinks rather than spill over the ring with large text.
              SizedBox.square(
                dimension: 40,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${(percentage * 100).toInt()}%',
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: AppColors.onBrand),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
