import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/core/utils/app_utils.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:field_sync/shared/data/repositories/observation_repository.dart';
import 'package:field_sync/shared/application/dashboard_stats_provider.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/application/sync_queue_provider.dart';

part 'observations_provider.g.dart';

/// All observations, newest first.
// Kept alive so that a submission can finish after the form is closed.
@Riverpod(keepAlive: true)
class Observations extends _$Observations {
  @override
  FutureOr<List<Observation>> build() {
    return _load(ref.watch(observationRepositoryProvider));
  }

  /// Saves [observation] and queues it for upload. Throws if it cannot;
  /// submitting the same observation again does not duplicate it.
  Future<void> submit(Observation observation) =>
      _queue(observation.copyWith(editedAt: DateTime.now()));

  /// Puts an observation that was taken out of the outbox back in it. It is not
  /// counted as a new edit, so a later one made elsewhere still wins.
  Future<void> requeue(Observation observation) =>
      _queue(observation.copyWith(status: ObservationStatus.pending));

  Future<void> _queue(Observation observation) async {
    final repository = ref.read(observationRepositoryProvider);
    await repository.saveAndQueue(
      observation,
      SyncItem(
        id: AppUtils.generateId(),
        recordId: observation.id,
        type: SyncItemType.observation,
        status: SyncStatus.pending,
        createdAt: DateTime.now(),
      ),
    );
    ref.invalidate(syncQueueProvider);
    ref.invalidate(dashboardStatsProvider);
    state = AsyncData(await _load(repository));
  }

  Future<List<Observation>> _load(ObservationRepository repository) async {
    final observations = await repository.getObservations();
    return [...observations]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }
}
