import 'package:field_sync/shared/application/observations_provider.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/application/sync_queue_provider.dart';
import 'package:field_sync/shared/data/repositories/sync_repository.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_database.dart';

class _FailingSyncRepository extends DriftSyncRepository {
  _FailingSyncRepository(super.database);

  @override
  Future<void> removeSyncItem(String id) async => throw Exception('disk full');
}

void main() {
  Future<ProviderContainer> loadQueue({bool failing = false}) async {
    final database = testDatabase();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        if (failing)
          syncRepositoryProvider.overrideWithValue(
            _FailingSyncRepository(database),
          ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(syncQueueProvider, (_, _) {});
    await container.read(syncQueueProvider.future);
    return container;
  }

  Map<String, SyncStatus> statuses(ProviderContainer container) => {
    for (final item in container.read(syncQueueProvider).requireValue)
      item.recordId: item.status,
  };

  SyncQueue queue(ProviderContainer container) =>
      container.read(syncQueueProvider.notifier);

  test('remove drops only that item', () async {
    final container = await loadQueue();

    await queue(container).remove('s1');

    expect(statuses(container).keys, ['o3']);
  });

  test(
    'retry keeps the item and marks it and its observation pending',
    () async {
      final container = await loadQueue();

      await queue(container).retrySync('s2');

      final item = container
          .read(syncQueueProvider)
          .requireValue
          .singleWhere((item) => item.id == 's2');
      expect(item.status, SyncStatus.pending);
      expect(item.errorMessage, isNull);
      expect(item.retryCount, 3);
      final observations = await container.read(observationsProvider.future);
      expect(
        observations.singleWhere((o) => o.id == 'o3').status,
        ObservationStatus.pending,
      );
    },
  );

  test('retryAll drops nothing', () async {
    final container = await loadQueue();

    await queue(container).retryAll();

    expect(statuses(container), {
      'o2': SyncStatus.pending,
      'o3': SyncStatus.pending,
    });
  });

  test('a failed action throws and keeps the list', () async {
    final container = await loadQueue(failing: true);

    await expectLater(queue(container).remove('s1'), throwsException);

    expect(statuses(container).keys, ['o2', 'o3']);
  });
}
