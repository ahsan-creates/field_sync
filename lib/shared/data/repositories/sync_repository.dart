import 'package:field_sync/shared/domain/models/sync_item.dart';

abstract class SyncRepository {
  Future<List<SyncItem>> getSyncQueue();
  Future<void> addSyncItem(SyncItem item);
  Future<void> removeSyncItem(String id);
  Future<void> retrySync(String id);
  Future<void> retryAll();
}

/// In-memory stand-in for the upload service. Changes last until the app closes.
class MockSyncRepository implements SyncRepository {
  final List<SyncItem> _queue = [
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

  @override
  Future<List<SyncItem>> getSyncQueue() async {
    // TODO: Replace with Amplify.Storage logic or local Drift DB
    await Future.delayed(const Duration(milliseconds: 500));
    return List.unmodifiable(_queue);
  }

  @override
  Future<void> addSyncItem(SyncItem item) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _queue.add(item);
  }

  @override
  Future<void> removeSyncItem(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _queue.removeWhere((item) => item.id == id);
  }

  // A retried item always uploads here, so it leaves the outbox.
  @override
  Future<void> retrySync(String id) async {
    await Future.delayed(const Duration(seconds: 2));
    _queue.removeWhere((item) => item.id == id);
  }

  @override
  Future<void> retryAll() async {
    await Future.delayed(const Duration(seconds: 2));
    _queue.clear();
  }
}
