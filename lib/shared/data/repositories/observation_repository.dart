import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/data/local/mappers.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';

abstract class ObservationRepository {
  Future<List<Observation>> getObservations({String? projectId});

  /// Stores [observation] and its upload record together: both or neither.
  Future<void> saveAndQueue(Observation observation, SyncItem item);
}

class DriftObservationRepository implements ObservationRepository {
  DriftObservationRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<Observation>> getObservations({String? projectId}) async {
    final query = _database.select(_database.observations);
    if (projectId != null) {
      query.where((row) => row.projectId.equals(projectId));
    }
    return [for (final row in await query.get()) row.toModel()];
  }

  @override
  Future<void> saveAndQueue(Observation observation, SyncItem item) {
    return _database.transaction(() async {
      await _database
          .into(_database.observations)
          .insertOnConflictUpdate(observation.toRow());
      // Submitting the same observation again must not queue it twice.
      await (_database.delete(
        _database.syncItems,
      )..where((row) => row.recordId.equals(observation.id))).go();
      await _database.into(_database.syncItems).insert(item.toRow());
    });
  }
}
