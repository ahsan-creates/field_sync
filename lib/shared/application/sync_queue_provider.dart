import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/data/repositories/sync_repository.dart';
import 'package:field_sync/shared/application/dashboard_stats_provider.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/core/utils/app_utils.dart';

part 'sync_queue_provider.g.dart';

// Kept alive so that an action started from a screen that does not watch the
// queue (Force Sync, the observation form) can still finish.
@Riverpod(keepAlive: true)
class SyncQueue extends _$SyncQueue {
  @override
  FutureOr<List<SyncItem>> build() async {
    final repository = ref.watch(syncRepositoryProvider);
    return repository.getSyncQueue();
  }

  Future<void> retrySync(String id) =>
      _change((repository) => repository.retrySync(id));

  Future<void> retryAll() => _change((repository) => repository.retryAll());

  Future<void> remove(String id) =>
      _change((repository) => repository.removeSyncItem(id));

  Future<void> addObservation(Observation observation) {
    // Future: Amplify.DataStore.save(observation)
    // Then create/save the sync intent record
    final syncItem = SyncItem(
      id: AppUtils.generateId(),
      recordId: observation.id,
      type: SyncItemType.observation,
      status: SyncStatus.pending,
      createdAt: DateTime.now(),
    );
    return _change((repository) => repository.addSyncItem(syncItem));
  }

  /// Applies [change], then publishes the new queue. The old list stays on
  /// screen meanwhile, and a failure is thrown to the caller.
  Future<void> _change(
    Future<void> Function(SyncRepository repository) change,
  ) async {
    final repository = ref.read(syncRepositoryProvider);
    await change(repository);
    state = AsyncData(await repository.getSyncQueue());
    ref.invalidate(dashboardStatsProvider);
  }
}
