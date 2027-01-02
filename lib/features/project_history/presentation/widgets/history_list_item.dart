import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:field_sync/shared/application/projects_provider.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/widgets/app_cards.dart';
import 'package:field_sync/shared/widgets/indicators.dart';
import 'package:field_sync/core/utils/app_utils.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/l10n/l10n.dart';

class HistoryListItem extends ConsumerWidget {
  const HistoryListItem({super.key, required this.observation, this.onTap});

  final Observation observation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    observation.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: context.colors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                StatusBadge(type: _mapStatus(observation.status)),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Text(
                  context.l10n.projectLabel,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.colors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    ref.watch(projectNameProvider(observation.projectId)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              observation.summary,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.colors.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.event_note_outlined,
                        size: 16,
                        color: context.colors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          AppUtils.formatDateTime(observation.timestamp),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: context.colors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: context.colors.textSecondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  StatusType _mapStatus(ObservationStatus status) {
    switch (status) {
      case ObservationStatus.synced:
        return StatusType.synced;
      case ObservationStatus.pending:
        return StatusType.pending;
      case ObservationStatus.failed:
        return StatusType.failed;
      case ObservationStatus.notUploaded:
        return StatusType.notUploaded;
    }
  }
}
