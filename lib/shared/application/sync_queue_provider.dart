import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/core/utils/app_utils.dart';

part 'sync_queue_provider.g.dart';

@riverpod
class SyncQueue extends _$SyncQueue {
  @override
  FutureOr<List<SyncItem>> build() async {
    final repository = ref.watch(syncRepositoryProvider);
    return repository.getSyncQueue();
  }

  Future<void> retrySync(String id) async {
    state = const AsyncValue.loading();
    await AsyncValue.guard(() async {
      final repository = ref.read(syncRepositoryProvider);
      await repository.retrySync(id);
      return repository.getSyncQueue();
    });
  }

  Future<void> retryAll() async {
    state = const AsyncValue.loading();
    await AsyncValue.guard(() async {
      final repository = ref.read(syncRepositoryProvider);
      await repository.retryAll();
      return repository.getSyncQueue();
    });
  }

  Future<void> remove(String id) async {
    state = const AsyncValue.loading();
    await AsyncValue.guard(() async {
      final repository = ref.read(syncRepositoryProvider);
      await repository.removeSyncItem(id);
      return repository.getSyncQueue();
    });
  }

  Future<void> addObservation(Observation observation) async {
    state = const AsyncValue.loading();
    await AsyncValue.guard(() async {
      final repository = ref.read(syncRepositoryProvider);
      
      // Future: Amplify.DataStore.save(observation) 
      // Then create/save the sync intent record
      final syncItem = SyncItem(
        id: AppUtils.generateId(),
        recordId: observation.id,
        type: SyncItemType.observation,
        status: SyncStatus.pending,
        createdAt: DateTime.now(),
      );
      
      await repository.addSyncItem(syncItem);
      return repository.getSyncQueue();
    });
  }
}

