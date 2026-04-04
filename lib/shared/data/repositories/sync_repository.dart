import 'package:field_sync/shared/domain/models/sync_item.dart';

abstract class SyncRepository {
  Future<List<SyncItem>> getSyncQueue();
  Future<void> addSyncItem(SyncItem item);
  Future<void> removeSyncItem(String id);
  Future<void> retrySync(String id);
  Future<void> retryAll();
}

class MockSyncRepository implements SyncRepository {
  @override
  Future<List<SyncItem>> getSyncQueue() async {
    // TODO: Replace with Amplify.Storage logic or local Drift DB
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      SyncItem(
        id: 's1',
        recordId: 'o2',
        type: SyncItemType.observation,
        status: SyncStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
      SyncItem(
        id: 's2',
        recordId: 'o3',
        type: SyncItemType.observation,
        status: SyncStatus.failed,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        errorMessage: 'Invalid GPS coordinates',
        retryCount: 2,
      ),
    ];
  }

  @override
  Future<void> addSyncItem(SyncItem item) async {
    // TODO: Implement mock save
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<void> removeSyncItem(String id) async {
    // TODO: Implement mock delete
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<void> retrySync(String id) async {
    // TODO: Implement mock retry logic
    await Future.delayed(const Duration(seconds: 2));
  }

  @override
  Future<void> retryAll() async {
    // TODO: Implement mock batch retry logic
    await Future.delayed(const Duration(seconds: 2));
  }
}
