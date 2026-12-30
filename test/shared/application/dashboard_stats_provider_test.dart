import 'package:field_sync/shared/application/dashboard_stats_provider.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/data/repositories/observation_repository.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_database.dart';

class _FixedObservationRepository extends DriftObservationRepository {
  _FixedObservationRepository(super.database, this.observations);

  final List<Observation> observations;

  @override
  Future<List<Observation>> getObservations({String? projectId}) async =>
      observations;
}

Observation _synced(String id, DateTime timestamp) => Observation(
  id: id,
  projectId: 'p1',
  title: id,
  summary: '',
  timestamp: timestamp,
  latitude: 0,
  longitude: 0,
  status: ObservationStatus.synced,
);

void main() {
  testWidgets('synced today ignores the same day in other months and years', (
    tester,
  ) async {
    final now = DateTime.now();
    final database = testDatabase();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        observationRepositoryProvider.overrideWithValue(
          _FixedObservationRepository(database, [
            _synced('today', now),
            _synced('last year', DateTime(now.year - 1, now.month, now.day)),
            // Every month has a day 1 to 28 to compare against.
            _synced(
              'another month',
              DateTime(now.year, now.month == 1 ? 2 : 1, now.day.clamp(1, 28)),
            ),
          ]),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(dashboardStatsProvider, (_, _) {});
    await tester.pump(const Duration(seconds: 2));

    final stats = container.read(dashboardStatsProvider).requireValue;
    expect(stats.syncedToday, 1);
    expect(stats.totalObservations, 3);
  });
}
