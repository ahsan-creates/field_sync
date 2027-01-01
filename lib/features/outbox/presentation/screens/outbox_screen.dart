import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/features/outbox/presentation/widgets/sync_queue_item.dart';
import 'package:field_sync/shared/application/sync_controller.dart';
import 'package:field_sync/shared/application/sync_queue_provider.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:field_sync/shared/widgets/app_cards.dart';
import 'package:field_sync/shared/widgets/confirm_dialog.dart';
import 'package:field_sync/shared/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/l10n/l10n.dart';

class OutboxScreen extends ConsumerWidget {
  const OutboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncQueueAsync = ref.watch(syncQueueProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: Text(context.l10n.outboxTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: context.l10n.syncNow,
            onPressed: () => _syncNow(context, ref),
          ),
        ],
      ),
      body: syncQueueAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return EmptyStateView(
              title: context.l10n.outboxEmpty,
              message: context.l10n.outboxEmptyHint,
              icon: Icons.cloud_done_outlined,
            );
          }

          return Column(
            children: [
              _buildSyncSummaryCard(context, ref, items),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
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
        loading: () => LoadingView(message: context.l10n.loadingOutbox),
        error: (err, _) => ErrorView(
          message: context.l10n.outboxUnavailable,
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
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        borderSide: BorderSide(color: context.colors.primary, width: 2),
        // The button moves below the counts when large text leaves no room.
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              IntrinsicHeight(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildStat(
                      context,
                      context.l10n.pendingCaps,
                      pendingCount.toString(),
                      context.colors.pending,
                    ),
                    const VerticalDivider(width: 32, thickness: 1),
                    _buildStat(
                      context,
                      context.l10n.failedCaps,
                      failedCount.toString(),
                      context.colors.failed,
                    ),
                  ],
                ),
              ),
              if (failedCount > 0)
                ElevatedButton(
                  onPressed: () => _handleRetryAll(context, ref),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.primary,
                    foregroundColor: context.colors.onPrimary,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppSpacing.radiusSm,
                    ),
                  ),
                  child: Text(context.l10n.retryAll),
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
            color: context.colors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Future<void> _handleRetry(BuildContext context, WidgetRef ref, String id) =>
      _retryThenSync(
        context,
        ref,
        ref.read(syncQueueProvider.notifier).retrySync(id),
      );

  Future<void> _syncNow(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final outcome = await ref
        .read(syncControllerProvider.notifier)
        .sync(manual: true);
    messenger.showSnackBar(SnackBar(content: Text(syncMessage(l10n, outcome))));
  }

  Future<void> _retryThenSync(
    BuildContext context,
    WidgetRef ref,
    Future<void> retry,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final sync = ref.read(syncControllerProvider.notifier);
    try {
      await retry;
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l10n.couldNotRetry)));
      return;
    }
    final outcome = await sync.sync(manual: true);
    messenger.showSnackBar(SnackBar(content: Text(syncMessage(l10n, outcome))));
  }

  Future<void> _handleRemove(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final queue = ref.read(syncQueueProvider.notifier);
    final confirmed = await confirmDiscard(
      context,
      title: l10n.discardUploadTitle,
      message: l10n.discardUploadBody,
    );
    if (!confirmed) return;
    await _run(
      messenger,
      queue.remove(id),
      done: l10n.removedFromQueue,
      failed: l10n.couldNotUpdateOutbox,
    );
  }

  Future<void> _handleRetryAll(BuildContext context, WidgetRef ref) =>
      _retryThenSync(
        context,
        ref,
        ref.read(syncQueueProvider.notifier).retryAll(),
      );

  /// [done] is shown only once [action] has succeeded.
  Future<void> _run(
    ScaffoldMessengerState messenger,
    Future<void> action, {
    required String done,
    required String failed,
  }) async {
    void show(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));

    try {
      await action;
    } on Exception {
      show(failed);
      return;
    }
    show(done);
  }
}
