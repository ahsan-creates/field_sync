import 'package:field_sync/shared/application/dashboard_stats_provider.dart';
import 'package:field_sync/shared/application/observations_provider.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/application/sync_queue_provider.dart';
import 'package:field_sync/shared/data/repositories/sync_repository.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fails the first attempt to queue an item, then works.
class _FlakySyncRepository extends MockSyncRepository {
  bool _failed = false;

  @override
  Future<void> addSyncItem(SyncItem item) {
    if (_failed) return super.addSyncItem(item);
    _failed = true;
    return Future.error(Exception('disk full'));
  }
}

/// Longer than any delay in the mock repositories.
const _mockDelay = Duration(seconds: 5);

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
  Future<ProviderContainer> load(
    WidgetTester tester, {
    SyncRepository? syncRepository,
  }) async {
    final container = ProviderContainer(
      overrides: [
        if (syncRepository != null)
          syncRepositoryProvider.overrideWithValue(syncRepository),
      ],
    );
    addTearDown(container.dispose);
    container.listen(observationsProvider, (_, _) {});
    container.listen(syncQueueProvider, (_, _) {});
    container.listen(dashboardStatsProvider, (_, _) {});
    await tester.pump(_mockDelay);
    return container;
  }

  Future<void> submit(WidgetTester tester, ProviderContainer container) async {
    final action = container
        .read(observationsProvider.notifier)
        .submit(_observation);
    // Subscribe before time moves, so a failure is never left unhandled.
    final result = expectLater(action, completes);
    for (var i = 0; i < 4; i++) {
      await tester.pump(_mockDelay);
    }
    await result;
  }

  int saved(ProviderContainer container) => container
      .read(observationsProvider)
      .requireValue
      .where((o) => o.id == 'new')
      .length;

  int queued(ProviderContainer container) => container
      .read(syncQueueProvider)
      .requireValue
      .where((item) => item.recordId == 'new')
      .length;

  testWidgets('submit reaches history, outbox and dashboard', (tester) async {
    final container = await load(tester);
    final before = container.read(dashboardStatsProvider).requireValue;

    await submit(tester, container);

    expect(container.read(observationsProvider).requireValue.first.id, 'new');
    expect(queued(container), 1);
    final after = container.read(dashboardStatsProvider).requireValue;
    expect(after.totalObservations, before.totalObservations + 1);
    expect(after.pendingUploads, before.pendingUploads + 1);
  });

  testWidgets('submitting again after a failure does not duplicate', (
    tester,
  ) async {
    final container = await load(
      tester,
      syncRepository: _FlakySyncRepository(),
    );

    final failure = expectLater(
      container.read(observationsProvider.notifier).submit(_observation),
      throwsException,
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(_mockDelay);
    }
    await failure;
    expect(saved(container), 1);
    expect(queued(container), 0);

    await submit(tester, container);

    expect(saved(container), 1);
    expect(queued(container), 1);
  });
}
