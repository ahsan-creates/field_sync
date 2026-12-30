import 'package:field_sync/core/theme/app_colors.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/features/outbox/presentation/widgets/sync_queue_item.dart';
import 'package:field_sync/shared/application/sync_queue_provider.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:field_sync/shared/widgets/app_cards.dart';
import 'package:field_sync/shared/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OutboxScreen extends ConsumerWidget {
  const OutboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncQueueAsync = ref.watch(syncQueueProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Synchronization Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Refresh Queue',
            onPressed: () => ref.refresh(syncQueueProvider),
          ),
        ],
      ),
      body: syncQueueAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const EmptyStateView(
              title: 'All Data Synchronized',
              message:
                  'Your field research logs are securely backed up to the cloud.',
              icon: Icons.cloud_done_outlined,
            );
          }

          return Column(
            children: [
              _buildSyncSummaryCard(context, ref, items),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return SyncQueueItem(
                      item: item,
                      onRetry: () => _handleRetry(context, ref, item.id),
                      onRemove: () => _handleRemove(context, ref, item.id),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () =>
            const LoadingView(message: 'Accessing local research outbox...'),
        error: (err, _) => ErrorView(
          message: 'Local sync queue unavailable.',
          onRetry: () => ref.refresh(syncQueueProvider),
        ),
      ),
    );
  }

  Widget _buildSyncSummaryCard(
    BuildContext context,
    WidgetRef ref,
    List<SyncItem> items,
  ) {
    final pendingCount = items
        .where((i) => i.status == SyncStatus.pending)
        .length;
    final failedCount = items
        .where((i) => i.status == SyncStatus.failed)
        .length;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
        child: IntrinsicHeight(
          child: Row(
            children: [
              _buildStat(
                context,
                'PENDING',
                pendingCount.toString(),
                AppColors.accent,
              ),
              const VerticalDivider(width: 32, thickness: 1),
              _buildStat(
                context,
                'FAILED',
                failedCount.toString(),
                AppColors.failed,
              ),
              const Spacer(),
              if (failedCount > 0)
                ElevatedButton(
                  onPressed: () => _handleRetryAll(context, ref),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('RETRY ALL'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  void _handleRetry(BuildContext context, WidgetRef ref, String id) {
    _run(
      context,
      ref.read(syncQueueProvider.notifier).retrySync(id),
      'Attempting to re-synchronize record...',
    );
  }

  void _handleRemove(BuildContext context, WidgetRef ref, String id) {
    _run(
      context,
      ref.read(syncQueueProvider.notifier).remove(id),
      'Record draft discarded from outbox.',
    );
  }

  void _handleRetryAll(BuildContext context, WidgetRef ref) {
    _run(
      context,
      ref.read(syncQueueProvider.notifier).retryAll(),
      'Retrying all failed research logs...',
    );
  }

  Future<void> _run(
    BuildContext context,
    Future<void> action,
    String message,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(SnackBar(content: Text(message)));
    try {
      await action;
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not update the outbox.')),
      );
    }
  }
}
