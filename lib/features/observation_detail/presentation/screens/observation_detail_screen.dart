import 'package:field_sync/core/theme/app_colors.dart';
import 'package:field_sync/core/theme/app_radius.dart';
import 'package:field_sync/shared/widgets/app_scaffold.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/shared/application/observations_provider.dart';
import 'package:field_sync/shared/application/projects_provider.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/widgets/app_cards.dart';
import 'package:field_sync/shared/widgets/indicators.dart';
import 'package:field_sync/shared/widgets/photo_image.dart';
import 'package:field_sync/shared/widgets/recorded_position.dart';
import 'package:field_sync/shared/widgets/state_views.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_sync/l10n/l10n.dart';

/// One observation, with a way to correct it.
class ObservationDetailScreen extends ConsumerWidget {
  const ObservationDetailScreen({super.key, required this.observationId});

  final String observationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final observations = ref.watch(observationsProvider);
    final observation = observations.value
        ?.where((o) => o.id == observationId)
        .firstOrNull;

    final Widget body;
    if (observation != null) {
      body = _Details(observation: observation);
    } else if (observations.hasError) {
      body = ErrorView(
        message: context.l10n.couldNotLoadObservation,
        onRetry: () => ref.invalidate(observationsProvider),
      );
    } else if (observations.isLoading) {
      body = const LoadingView();
    } else {
      body = EmptyStateView(
        title: context.l10n.notFound,
        message: context.l10n.observationGone,
      );
    }

    return AppScaffold(
      appBar: AppBar(
        title: Text(context.l10n.observationTitle),
        actions: [
          if (observation != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: context.l10n.edit,
              onPressed: () => context.pushNamed(
                'edit_observation',
                pathParameters: {'id': observationId},
              ),
            ),
        ],
      ),
      body: body,
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details({required this.observation});

  final Observation observation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(observation.title, style: textTheme.titleLarge),
            ),
            const SizedBox(width: AppSpacing.sm),
            StatusBadge(type: _statusType(observation.status)),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          ref.watch(projectNameProvider(observation.projectId)),
          style: textTheme.bodySmall,
        ),
        if (observation.status == ObservationStatus.notUploaded) ...[
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () => _upload(context, ref),
            icon: const Icon(Icons.cloud_upload_outlined),
            label: Text(context.l10n.upload),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        RecordedPosition(observation: observation),
        const SizedBox(height: AppSpacing.lg),
        _field(
          context,
          context.l10n.health,
          '${(observation.specimenHealth * 100).toInt()}%',
        ),
        _field(context, context.l10n.summaryFieldNotes, observation.summary),
        _field(context, context.l10n.weather, observation.weather),
        _field(context, context.l10n.additionalNotes, observation.notes),
        if (observation.photos.isNotEmpty) _photos(context),
      ],
    );
  }

  Future<void> _upload(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    var message = l10n.addedToOutbox;
    try {
      await ref.read(observationsProvider.notifier).requeue(observation);
    } on Exception {
      message = l10n.couldNotQueue;
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// A labelled value, left out when there is nothing to show.
  Widget _field(BuildContext context, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(value),
          ],
        ),
      ),
    );
  }

  Widget _photos(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: AppSpacing.sm,
      mainAxisSpacing: AppSpacing.sm,
      children: [
        for (final (index, name) in observation.photos.indexed)
          Semantics(
            button: true,
            label: context.l10n.viewPhoto(index + 1, observation.photos.length),
            child: InkWell(
              onTap: () => _showPhoto(context, name),
              child: ClipRRect(
                borderRadius: AppRadius.md,
                child: PhotoImage(
                  name: name,
                  decodeWidth: PhotoImage.thumbnailWidth,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Full screen and zoomable, to check detail.
  Future<void> _showPhoto(BuildContext context, String name) {
    return showDialog<void>(
      context: context,
      builder: (context) => Dialog.fullscreen(
        backgroundColor: AppColors.photoBackdrop,
        child: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              InteractiveViewer(
                child: PhotoImage(name: name, fit: BoxFit.contain),
              ),
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  tooltip: context.l10n.closePhoto,
                  color: AppColors.onPhoto,
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  StatusType _statusType(ObservationStatus status) => switch (status) {
    ObservationStatus.synced => StatusType.synced,
    ObservationStatus.pending => StatusType.pending,
    ObservationStatus.failed => StatusType.failed,
    ObservationStatus.notUploaded => StatusType.notUploaded,
  };
}
