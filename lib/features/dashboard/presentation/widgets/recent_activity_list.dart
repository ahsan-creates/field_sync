import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:field_sync/core/theme/app_colors.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/core/utils/app_utils.dart';

class RecentActivityList extends ConsumerWidget {
  const RecentActivityList({super.key, this.itemCount = 3});

  final int itemCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We use a future to get the latest observations
    final observationsAsync = ref.watch(_recentObservationsProvider(itemCount));

    return observationsAsync.when(
      data: (observations) {
        if (observations.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'No recent research activities.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          );
        }

        return Column(
          children: observations.map((obs) => _ActivityItem(observation: obs)).toList(),
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (_, _) => const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Text('Failed to load recent activity.'),
        ),
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  const _ActivityItem({required this.observation});

  final Observation observation;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.description_outlined,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          title: Text(
            observation.title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              '${observation.projectId} • ${AppUtils.formatDateTime(observation.timestamp)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          trailing: _StatusIndicator(status: observation.status),
          onTap: () {
            // Future: Navigate to observation detail
          },
        ),
        const Divider(height: 1, indent: 64),
      ],
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  const _StatusIndicator({required this.status});

  final ObservationStatus status;

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case ObservationStatus.synced:
        color = AppColors.success;
        break;
      case ObservationStatus.pending:
        color = AppColors.pending;
        break;
      case ObservationStatus.failed:
        color = AppColors.failed;
        break;
    }

    return Container(
      height: 8,
      width: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}

// Local provider for the activity list
final _recentObservationsProvider = FutureProvider.family<List<Observation>, int>((ref, count) async {
  final repository = ref.watch(observationRepositoryProvider);
  final all = await repository.getObservations();
  
  // Sort by timestamp desc and take requested count
  all.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  return all.take(count).toList();
});
