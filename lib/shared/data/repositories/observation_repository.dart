import 'package:field_sync/shared/domain/models/observation.dart';

abstract class ObservationRepository {
  Future<List<Observation>> getObservations({String? projectId});
  Future<void> saveObservation(Observation observation);
}

/// In-memory stand-in for local storage. Changes last until the app closes.
class MockObservationRepository implements ObservationRepository {
  final List<Observation> _observations = _seed();

  @override
  Future<List<Observation>> getObservations({String? projectId}) async {
    // TODO: Replace with Amplify.DataStore.query(Observation.classType)
    await Future.delayed(const Duration(milliseconds: 1200));
    return [
      for (final observation in _observations)
        if (projectId == null || observation.projectId == projectId)
          observation,
    ];
  }

  @override
  Future<void> saveObservation(Observation observation) async {
    // TODO: Replace with Amplify.DataStore.save(observation)
    await Future.delayed(const Duration(milliseconds: 500));
    _observations
      ..removeWhere((saved) => saved.id == observation.id)
      ..add(observation);
  }

  static List<Observation> _seed() {
    return [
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
      // Adding 8-12 more historical items as requested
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
  }
}
