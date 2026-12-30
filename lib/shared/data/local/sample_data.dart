import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/data/local/mappers.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/project.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';

// TODO: Remove before release, once a backend supplies projects.

/// Fills a newly created database so the screens have something to show.
Future<void> insertSampleData(AppDatabase database) {
  return database.batch((batch) {
    batch
      ..insertAll(database.projects, [for (final p in _projects()) p.toRow()])
      ..insertAll(database.observations, [
        for (final o in _observations()) o.toRow(),
      ])
      ..insertAll(database.syncItems, [
        for (final s in _syncItems()) s.toRow(),
      ]);
  });
}

List<Project> _projects() => [
  Project(
    id: 'p1',
    name: 'Amazon Rainforest Biodiversity',
    location: 'Manaus, Brazil',
    lastSyncTime: DateTime.now().subtract(const Duration(hours: 2)),
  ),
  Project(
    id: 'p2',
    name: 'Arctic Ice Core Sampling',
    location: 'Svalbard, Norway',
    lastSyncTime: DateTime.now().subtract(const Duration(days: 1)),
  ),
  Project(
    id: 'p3',
    name: 'Great Barrier Reef Health',
    location: 'Queensland, Australia',
    lastSyncTime: DateTime.now().subtract(const Duration(minutes: 45)),
    status: ProjectStatus.completed,
  ),
];

List<Observation> _observations() => [
  Observation(
    id: 'o1',
    projectId: 'p1',
    title: 'New Specimen Found',
    summary: 'Detected a rare orchid species in the Amazon rainforest.',
    timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    latitude: -3.1190,
    longitude: -60.0217,
    status: ObservationStatus.synced,
    specimenHealth: 0.9,
  ),
  Observation(
    id: 'o2',
    projectId: 'p1',
    title: 'Soil pH Measurement',
    summary: 'Taken near the river bank. Soil is slightly acidic.',
    timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
    latitude: -3.1195,
    longitude: -60.0220,
    status: ObservationStatus.pending,
    specimenHealth: 0.7,
  ),
  Observation(
    id: 'o3',
    projectId: 'p2',
    title: 'Ice Core Breakdown',
    summary: 'Small crack in core 4B during extraction.',
    timestamp: DateTime.now().subtract(const Duration(days: 1)),
    latitude: 78.2232,
    longitude: 15.6267,
    status: ObservationStatus.failed,
    specimenHealth: 0.4,
  ),
  Observation(
    id: 'o4',
    projectId: 'p1',
    title: 'Avian Activity Log',
    summary: 'High activity at dawn.',
    timestamp: DateTime.now().subtract(const Duration(days: 2)),
    latitude: -3.11,
    longitude: -60.02,
    status: ObservationStatus.synced,
  ),
  Observation(
    id: 'o5',
    projectId: 'p1',
    title: 'Rainfall Collection',
    summary: 'Collected 12mm rain.',
    timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 4)),
    latitude: -3.12,
    longitude: -60.01,
    status: ObservationStatus.synced,
  ),
  Observation(
    id: 'o6',
    projectId: 'p2',
    title: 'Temperature Sensor Check',
    summary: 'Calibrated successfully.',
    timestamp: DateTime.now().subtract(const Duration(days: 3)),
    latitude: 78.2,
    longitude: 15.6,
    status: ObservationStatus.synced,
  ),
  Observation(
    id: 'o7',
    projectId: 'p2',
    title: 'Glacial Movement Data',
    summary: 'Recorded 2cm shift.',
    timestamp: DateTime.now().subtract(const Duration(days: 4)),
    latitude: 78.3,
    longitude: 15.7,
    status: ObservationStatus.synced,
  ),
  Observation(
    id: 'o8',
    projectId: 'p3',
    title: 'Coral Bleaching Survey',
    summary: 'Moderate bleaching observed.',
    timestamp: DateTime.now().subtract(const Duration(days: 5)),
    latitude: -18.2,
    longitude: 147.9,
    status: ObservationStatus.synced,
  ),
  Observation(
    id: 'o9',
    projectId: 'p3',
    title: 'Water Temp Log',
    summary: 'Consistently 28C.',
    timestamp: DateTime.now().subtract(const Duration(days: 6)),
    latitude: -18.3,
    longitude: 147.8,
    status: ObservationStatus.synced,
  ),
  Observation(
    id: 'o10',
    projectId: 'p1',
    title: 'Insect Population Count',
    summary: 'Found 4 new species.',
    timestamp: DateTime.now().subtract(const Duration(days: 7)),
    latitude: -3.1,
    longitude: -60.0,
    status: ObservationStatus.synced,
  ),
];

List<SyncItem> _syncItems() => [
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
