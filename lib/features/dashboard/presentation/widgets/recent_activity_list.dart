import 'package:field_sync/core/theme/app_radius.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:field_sync/shared/application/observations_provider.dart';
import 'package:field_sync/shared/application/projects_provider.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/core/utils/app_utils.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/l10n/l10n.dart';

class RecentActivityList extends ConsumerWidget {
  const RecentActivityList({super.key, this.itemCount = 3});

  final int itemCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final observationsAsync = ref.watch(observationsProvider);

    return observationsAsync.when(
      data: (observations) {
        if (observations.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Text(
                context.l10n.noRecentActivity,
                style: TextStyle(color: context.colors.textSecondary),
              ),
            ),
          );
        }

        return Column(
          children: observations
              .take(itemCount)
              .map((obs) => _ActivityItem(observation: obs))
              .toList(),
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (_, _) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: Text(context.l10n.recentActivityFailed),
        ),
      ),
    );
  }
}

class _ActivityItem extends ConsumerWidget {
  const _ActivityItem({required this.observation});

  final Observation observation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectNameProvider(observation.projectId));
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xs,
          ),
          leading: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.1),
              borderRadius: AppRadius.md,
            ),
            child: Icon(
              Icons.description_outlined,
              color: context.colors.primary,
              size: 24,
            ),
          ),
          title: Text(
            observation.title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: context.colors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              '$project • ${AppUtils.formatDateTime(observation.timestamp)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
          trailing: _StatusIndicator(status: observation.status),
          onTap: () => context.pushNamed(
            'observation',
            pathParameters: {'id': observation.id},
          ),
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
        color = context.colors.success;
        break;
      case ObservationStatus.pending:
        color = context.colors.pending;
        break;
      case ObservationStatus.failed:
        color = context.colors.failed;
        break;
      case ObservationStatus.notUploaded:
        color = context.colors.textSecondary;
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
