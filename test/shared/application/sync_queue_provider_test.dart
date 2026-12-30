import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/application/sync_queue_provider.dart';
import 'package:field_sync/shared/data/repositories/sync_repository.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FailingSyncRepository extends MockSyncRepository {
  @override
  Future<void> removeSyncItem(String id) async => throw Exception('offline');
}

/// Longer than any delay in the mock repository.
const _mockDelay = Duration(seconds: 5);

void main() {
  Future<ProviderContainer> loadQueue(
    WidgetTester tester, {
    SyncRepository? repository,
  }) async {
    final container = ProviderContainer(
      overrides: [
        if (repository != null)
          syncRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    container.listen(syncQueueProvider, (_, _) {});
    await tester.pump(_mockDelay);
    return container;
  }

  Future<void> finish(WidgetTester tester, Future<void> action) async {
    await tester.pump(_mockDelay);
    await tester.pump(_mockDelay);
    await action;
  }

  List<String> recordIds(ProviderContainer container) {
    final state = container.read(syncQueueProvider);
    expect(state.isLoading, isFalse);
    return [for (final item in state.requireValue) item.recordId];
  }

  SyncQueue queue(ProviderContainer container) =>
      container.read(syncQueueProvider.notifier);

  testWidgets('remove drops only that item', (tester) async {
    final container = await loadQueue(tester);

    await finish(tester, queue(container).remove('s1'));

    expect(recordIds(container), ['o3']);
  });

  testWidgets('retrySync uploads only that item', (tester) async {
    final container = await loadQueue(tester);

    await finish(tester, queue(container).retrySync('s2'));

    expect(recordIds(container), ['o2']);
  });

  testWidgets('retryAll empties the queue', (tester) async {
    final container = await loadQueue(tester);

    await finish(tester, queue(container).retryAll());

    expect(recordIds(container), isEmpty);
  });

  testWidgets('addObservation queues the record', (tester) async {
    final container = await loadQueue(tester);
    final observation = Observation(
      id: 'new',
      projectId: 'p1',
      title: 'Title',
      summary: '',
      timestamp: DateTime(2026),
      latitude: 0,
      longitude: 0,
    );

    await finish(tester, queue(container).addObservation(observation));

    expect(recordIds(container), ['o2', 'o3', 'new']);
  });

  testWidgets('an action finishes when nothing watches the queue', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await finish(tester, queue(container).retryAll());

    expect(recordIds(container), isEmpty);
  });

  testWidgets('a failed action throws and keeps the list', (tester) async {
    final container = await loadQueue(
      tester,
      repository: _FailingSyncRepository(),
    );

    await expectLater(queue(container).remove('s1'), throwsException);

    expect(recordIds(container), ['o2', 'o3']);
  });
}
