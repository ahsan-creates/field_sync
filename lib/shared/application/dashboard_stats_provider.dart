import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/domain/models/dashboard_stats.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:field_sync/shared/application/repository_providers.dart';

part 'dashboard_stats_provider.g.dart';

@riverpod
Future<DashboardStats> dashboardStats(Ref ref) async {
  final obsRepo = ref.watch(observationRepositoryProvider);
  final syncRepo = ref.watch(syncRepositoryProvider);

  final observations = await obsRepo.getObservations();
  final syncQueue = await syncRepo.getSyncQueue();

  final pending = syncQueue
      .where((item) => item.status != SyncStatus.completed)
      .length;
  final now = DateTime.now();
  final syncedToday = observations
      .where(
        (obs) =>
            obs.status == ObservationStatus.synced &&
            _isSameDay(obs.timestamp, now),
      )
      .length;

  return DashboardStats(
    pendingUploads: pending,
    syncedToday: syncedToday,
    totalObservations: observations.length,
    syncHealthPercentage: observations.isEmpty
        ? 1.0
        : (observations
                  .where((o) => o.status == ObservationStatus.synced)
                  .length /
              observations.length),
  );
}

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
