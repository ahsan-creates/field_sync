import 'package:drift/drift.dart';
import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/data/local/mappers.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';

abstract class SyncRepository {
  Future<List<SyncItem>> getSyncQueue();
  Future<void> removeSyncItem(String id);
  Future<void> retrySync(String id);
  Future<void> retryAll();
}

/// The upload queue on this device. There is no server yet, so a retry puts
/// items back to pending; it never drops them as if they had been uploaded.
class DriftSyncRepository implements SyncRepository {
  DriftSyncRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<SyncItem>> getSyncQueue() async {
    final query = _database.select(_database.syncItems)
      ..orderBy([(item) => OrderingTerm.desc(item.createdAt)]);
    return [for (final row in await query.get()) row.toModel()];
  }

  @override
  Future<void> removeSyncItem(String id) {
    return _database.transaction(() async {
      final query = _database.select(_database.syncItems)
        ..where((row) => row.id.equals(id));
      final item = await query.getSingleOrNull();
      if (item == null) return;
      await (_database.delete(
        _database.syncItems,
      )..where((row) => row.id.equals(id))).go();
      // No longer waiting for anything, and must not look as if it were.
      await (_database.update(_database.observations)..where(
            (row) =>
                row.id.equals(item.recordId) &
                row.status.equalsValue(ObservationStatus.synced).not(),
          ))
          .write(
            const ObservationsCompanion(
              status: Value(ObservationStatus.notUploaded),
            ),
          );
    });
  }

  @override
  Future<void> retrySync(String id) => _requeue(id: id);

  @override
  Future<void> retryAll() => _requeue();

  /// Resets the failed item [id], or every failed item, and its observation.
  Future<void> _requeue({String? id}) {
    return _database.transaction(() async {
      final query = _database.select(_database.syncItems)
        ..where((row) => row.status.equalsValue(SyncStatus.failed));
      if (id != null) query.where((row) => row.id.equals(id));

      for (final item in await query.get()) {
        await (_database.update(
          _database.syncItems,
        )..where((row) => row.id.equals(item.id))).write(
          SyncItemsCompanion(
            status: const Value(SyncStatus.pending),
            retryCount: Value(item.retryCount + 1),
            errorMessage: const Value(null),
          ),
        );
        await (_database.update(
          _database.observations,
        )..where((row) => row.id.equals(item.recordId))).write(
          const ObservationsCompanion(status: Value(ObservationStatus.pending)),
        );
      }
    });
  }
}
