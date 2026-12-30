import 'package:field_sync/shared/application/dashboard_stats_provider.dart';
import 'package:field_sync/shared/application/observations_provider.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/application/sync_queue_provider.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_database.dart';

final _observation = Observation(
  id: 'new',
  projectId: 'p1',
  title: 'Title',
  summary: '',
  timestamp: DateTime(2100),
  latitude: 0,
  longitude: 0,
);

void main() {
  Future<ProviderContainer> load() async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(testDatabase())],
    );
    addTearDown(container.dispose);
    container.listen(observationsProvider, (_, _) {});
    container.listen(syncQueueProvider, (_, _) {});
    container.listen(dashboardStatsProvider, (_, _) {});
    await container.read(observationsProvider.future);
    await container.read(syncQueueProvider.future);
    await container.read(dashboardStatsProvider.future);
    return container;
  }

  test('submit reaches history, outbox and dashboard', () async {
    final container = await load();
    final before = await container.read(dashboardStatsProvider.future);

    await container.read(observationsProvider.notifier).submit(_observation);

    final observations = await container.read(observationsProvider.future);
    expect(observations.first.id, 'new');
    final queue = await container.read(syncQueueProvider.future);
    expect(queue.where((item) => item.recordId == 'new'), hasLength(1));
    final after = await container.read(dashboardStatsProvider.future);
    expect(after.totalObservations, before.totalObservations + 1);
    expect(after.pendingUploads, before.pendingUploads + 1);
  });

  test('submitting twice does not duplicate', () async {
    final container = await load();
    final observations = container.read(observationsProvider.notifier);

    await observations.submit(_observation);
    await observations.submit(_observation);

    final saved = await container.read(observationsProvider.future);
    expect(saved.where((o) => o.id == 'new'), hasLength(1));
    final queue = await container.read(syncQueueProvider.future);
    expect(queue.where((item) => item.recordId == 'new'), hasLength(1));
  });
}
