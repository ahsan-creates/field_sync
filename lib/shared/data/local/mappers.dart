import 'package:drift/drift.dart';
import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/project.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';

extension ProjectRowMapper on ProjectRow {
  Project toModel() => Project(
    id: id,
    name: name,
    location: location,
    lastSyncTime: lastSyncTime,
    status: status,
  );
}

extension ProjectMapper on Project {
  ProjectsCompanion toRow() => ProjectsCompanion.insert(
    id: id,
    name: name,
    location: location,
    lastSyncTime: lastSyncTime,
    status: status,
  );
}

extension ObservationRowMapper on ObservationRow {
  Observation toModel() => Observation(
    id: id,
    projectId: projectId,
    title: title,
    summary: summary,
    timestamp: timestamp,
    editedAt: editedAt,
    latitude: latitude,
    longitude: longitude,
    accuracy: accuracy,
    status: status,
    weather: weather,
    notes: notes,
    photos: photos,
    specimenHealth: specimenHealth,
  );
}

extension ObservationMapper on Observation {
  ObservationsCompanion toRow() => ObservationsCompanion.insert(
    id: id,
    projectId: projectId,
    title: title,
    summary: summary,
    timestamp: timestamp,
    editedAt: Value(editedAt),
    latitude: Value(latitude),
    longitude: Value(longitude),
    accuracy: Value(accuracy),
    status: status,
    weather: weather,
    notes: notes,
    photos: photos,
    specimenHealth: specimenHealth,
  );
}

extension SyncItemRowMapper on SyncItemRow {
  SyncItem toModel() => SyncItem(
    id: id,
    recordId: recordId,
    type: type,
    status: status,
    createdAt: createdAt,
    retryCount: retryCount,
    errorMessage: errorMessage,
  );
}

extension SyncItemMapper on SyncItem {
  SyncItemsCompanion toRow() => SyncItemsCompanion.insert(
    id: id,
    recordId: recordId,
    type: type,
    status: status,
    createdAt: createdAt,
    retryCount: retryCount,
    errorMessage: Value(errorMessage),
  );
}
