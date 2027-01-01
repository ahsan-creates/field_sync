import 'package:field_sync/core/theme/app_colors.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/core/utils/app_utils.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:field_sync/shared/widgets/app_cards.dart';
import 'package:field_sync/shared/widgets/indicators.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:field_sync/shared/application/observations_provider.dart';
import 'package:material_ui/material_ui.dart';

class SyncQueueItem extends ConsumerWidget {
  const SyncQueueItem({
    super.key,
    required this.item,
    required this.onRetry,
    required this.onRemove,
  });

  final SyncItem item;
  final VoidCallback onRetry;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = ref
        .watch(observationsProvider)
        .value
        ?.where((o) => o.id == item.recordId)
        .firstOrNull
        ?.title;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      _getTypeIcon(item.type),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.type.name.toUpperCase(),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                    color: AppColors.textSecondary,
                                  ),
                            ),
                            Text(
                              title ?? 'Record: ${item.recordId}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(type: _mapStatus(item.status)),
              ],
            ),
            if (item.errorMessage != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.failed.withValues(alpha: 0.1),
                  borderRadius: AppSpacing.radiusSm,
                  border: Border.all(
                    color: AppColors.failed.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  item.errorMessage!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.failed,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Created: ${AppUtils.formatDateTime(item.createdAt)}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: onRemove,
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 16,
                        color: AppColors.failed,
                      ),
                      label: const Text(
                        'Discard',
                        style: TextStyle(color: AppColors.failed),
                      ),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    const SizedBox(width: 1),
                    ElevatedButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_outlined, size: 16),
                      label: const Text('Retry Now'),
                      style: ElevatedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _getTypeIcon(SyncItemType type) {
    switch (type) {
      case SyncItemType.observation:
        return const Icon(Icons.description_outlined, color: AppColors.primary);
      case SyncItemType.photo:
        return const Icon(
          Icons.photo_library_outlined,
          color: AppColors.primary,
        );
      case SyncItemType.projectUpdate:
        return const Icon(
          Icons.folder_shared_outlined,
          color: AppColors.primary,
        );
    }
  }

  StatusType _mapStatus(SyncStatus status) {
    switch (status) {
      case SyncStatus.pending:
        return StatusType.pending;
      case SyncStatus.syncing:
        return StatusType.pending; // Use pending badge for active syncing
      case SyncStatus.completed:
      case SyncStatus.synced:
        return StatusType.synced;
      case SyncStatus.failed:
        return StatusType.failed;
    }
  }
}
