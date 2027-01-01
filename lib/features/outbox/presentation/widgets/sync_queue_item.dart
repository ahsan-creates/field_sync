import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/core/utils/app_utils.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:field_sync/shared/widgets/app_cards.dart';
import 'package:field_sync/shared/widgets/indicators.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:field_sync/shared/application/observations_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/l10n/l10n.dart';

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
                      _getTypeIcon(context, item.type),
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
                                    color: context.colors.textSecondary,
                                  ),
                            ),
                            Text(
                              title ?? context.l10n.recordId(item.recordId),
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
                  color: context.colors.failed.withValues(alpha: 0.1),
                  borderRadius: AppSpacing.radiusSm,
                  border: Border.all(
                    color: context.colors.failed.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  _errorText(context.l10n, item.errorMessage!),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: context.colors.failed,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Text(
              context.l10n.createdAt(AppUtils.formatDateTime(item.createdAt)),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            // One above the other when large text leaves no room side by side.
            Align(
              alignment: Alignment.centerRight,
              child: OverflowBar(
                spacing: 1,
                overflowAlignment: OverflowBarAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: onRemove,
                    icon: Icon(
                      Icons.delete_outline,
                      size: 16,
                      color: context.colors.failed,
                    ),
                    label: Text(
                      context.l10n.discard,
                      style: TextStyle(color: context.colors.failed),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_outlined, size: 16),
                    label: Text(context.l10n.retryNow),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.colors.primary,
                      foregroundColor: context.colors.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Rows saved by earlier versions hold the sentence itself.
  String _errorText(AppLocalizations l10n, String code) => switch (code) {
    SyncFailureCode.photoMissing => l10n.errorPhotoMissing,
    SyncFailureCode.unknownProject => l10n.errorUnknownProject,
    SyncFailureCode.photoTooLarge => l10n.errorPhotoTooLarge,
    SyncFailureCode.rejected => l10n.errorRejected,
    _ => code,
  };

  Widget _getTypeIcon(BuildContext context, SyncItemType type) {
    switch (type) {
      case SyncItemType.observation:
        return Icon(Icons.description_outlined, color: context.colors.primary);
      case SyncItemType.photo:
        return Icon(
          Icons.photo_library_outlined,
          color: context.colors.primary,
        );
      case SyncItemType.projectUpdate:
        return Icon(
          Icons.folder_shared_outlined,
          color: context.colors.primary,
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
