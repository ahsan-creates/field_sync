import 'package:field_sync/core/theme/app_colors.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/features/outbox/presentation/widgets/sync_queue_item.dart';
import 'package:field_sync/shared/application/sync_queue_provider.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:field_sync/shared/widgets/app_cards.dart';
import 'package:field_sync/shared/widgets/confirm_dialog.dart';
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
              title: 'Outbox is empty',
              message: 'There is nothing waiting to upload.',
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
      ScaffoldMessenger.of(context),
      ref.read(syncQueueProvider.notifier).retrySync(id),
      pending: 'Attempting to re-synchronize record...',
    );
  }

  Future<void> _handleRemove(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final queue = ref.read(syncQueueProvider.notifier);
    final confirmed = await confirmDiscard(
      context,
      title: 'Discard upload?',
      message:
          'This record will not be uploaded. '
          'The observation stays in History.',
    );
    if (!confirmed) return;
    await _run(
      messenger,
      queue.remove(id),
      done: 'Removed from the upload queue.',
    );
  }

  void _handleRetryAll(BuildContext context, WidgetRef ref) {
    _run(
      ScaffoldMessenger.of(context),
      ref.read(syncQueueProvider.notifier).retryAll(),
      pending: 'Retrying all failed research logs...',
    );
  }

  /// [pending] is shown while [action] runs, [done] only once it has succeeded.
  Future<void> _run(
    ScaffoldMessengerState messenger,
    Future<void> action, {
    String? pending,
    String? done,
  }) async {
    void show(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));

    if (pending != null) show(pending);
    try {
      await action;
    } on Exception {
      show('Could not update the outbox.');
      return;
    }
    if (done != null) show(done);
  }
}
