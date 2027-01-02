import 'package:field_sync/shared/widgets/glass/glass_bottom_sheet.dart';
import 'package:field_sync/core/theme/app_radius.dart';
import 'package:field_sync/shared/widgets/app_scaffold.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/features/dashboard/presentation/widgets/active_project_card.dart';
import 'package:field_sync/features/dashboard/presentation/widgets/recent_activity_list.dart';
import 'package:field_sync/features/dashboard/presentation/widgets/sync_health_card.dart';
import 'package:field_sync/shared/application/active_project_provider.dart';
import 'package:field_sync/shared/application/dashboard_stats_provider.dart';
import 'package:field_sync/shared/application/projects_provider.dart';
import 'package:field_sync/shared/application/sync_controller.dart';
import 'package:field_sync/shared/domain/models/api_failure.dart';
import 'package:field_sync/shared/widgets/app_cards.dart';
import 'package:field_sync/shared/application/observations_provider.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/widgets/indicators.dart';
import 'package:field_sync/shared/widgets/state_views.dart';
import 'package:field_sync/shared/application/sync_queue_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/l10n/l10n.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final activeProjectAsync = ref.watch(activeProjectProvider);
    final observations = ref.watch(observationsProvider).value ?? [];

    return AppScaffold(
      appBar: AppBar(title: Text(context.l10n.dashboardTitle)),
      body: statsAsync.when(
        data: (stats) => RefreshIndicator(
          color: context.colors.primary,
          onRefresh: () async {
            ref.invalidate(dashboardStatsProvider);
            ref.invalidate(activeProjectProvider);
            final messenger = ScaffoldMessenger.of(context);
            final l10n = context.l10n;
            try {
              await ref.read(projectsProvider.notifier).refresh();
            } on ApiFailure {
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.couldNotReachServer)),
              );
            }
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  MediaQuery.paddingOf(context).bottom +
                      AppSpacing.fabClearance,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    SyncHealthCard(percentage: stats.syncHealthPercentage),
                    const SizedBox(height: AppSpacing.xl),

                    activeProjectAsync.when(
                      data: (project) => project != null
                          ? ActiveProjectCard(
                              project: project,
                              syncStatus: _syncStatus(observations, project.id),
                              onSwitch: () => _showProjectPicker(context, ref),
                            )
                          : AppCard(child: Text(context.l10n.noProjects)),
                      loading: () => const _ShimmerPlaceholder(height: 140),
                      error: (_, _) => const SizedBox.shrink(),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    _buildForceSync(context, ref),
                    const SizedBox(height: AppSpacing.xl),

                    _buildStatsGrid(context, stats),
                    const SizedBox(height: AppSpacing.xl),

                    _buildSectionHeader(
                      context,
                      title: context.l10n.recentActivity,
                      onAction: () => context.go('/history'),
                    ),
                    const RecentActivityList(itemCount: 4),
                  ]),
                ),
              ),
            ],
          ),
        ),
        loading: () => LoadingView(message: context.l10n.loadingStats),
        error: (err, stack) => ErrorView(
          message: context.l10n.couldNotLoadDashboard,
          onRetry: () => ref.refresh(dashboardStatsProvider),
        ),
      ),
    );
  }

  /// The least synced state among the project's observations.
  StatusType? _syncStatus(List<Observation> observations, String projectId) {
    final statuses = {
      for (final observation in observations)
        if (observation.projectId == projectId) observation.status,
    };
    if (statuses.isEmpty) return null;
    if (statuses.contains(ObservationStatus.failed)) return StatusType.failed;
    if (statuses.contains(ObservationStatus.pending)) return StatusType.pending;
    if (statuses.contains(ObservationStatus.notUploaded)) {
      return StatusType.notUploaded;
    }
    return StatusType.synced;
  }

  void _showProjectPicker(BuildContext context, WidgetRef ref) async {
    final projects = await ref.read(projectRepositoryProvider).getProjects();
    if (!context.mounted) return;

    showGlassBottomSheet<void>(
      context,
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.sm,
              ),
              child: Text(
                context.l10n.selectProject,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ...projects.map(
              (project) => ListTile(
                leading: Icon(Icons.folder_open, color: context.colors.primary),
                title: Text(
                  project.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(project.location),
                onTap: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final l10n = context.l10n;
                  final saved = ref
                      .read(activeProjectProvider.notifier)
                      .selectProject(project);
                  Navigator.pop(context);
                  var message = l10n.switchedTo(project.name);
                  try {
                    await saved;
                  } on Exception {
                    message = l10n.switchNotSaved;
                  }
                  messenger.showSnackBar(SnackBar(content: Text(message)));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Secondary to recording an observation, which the floating button does.
  Widget _buildForceSync(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          final l10n = context.l10n;
          try {
            await ref.read(syncQueueProvider.notifier).retryAll();
          } on Exception {
            messenger.showSnackBar(SnackBar(content: Text(l10n.syncFailed)));
            return;
          }

          if (!context.mounted) return;
          final outcome = await ref
              .read(syncControllerProvider.notifier)
              .sync(manual: true);
          messenger.showSnackBar(
            SnackBar(content: Text(syncMessage(l10n, outcome))),
          );
        },
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        ),
        icon: const Icon(Icons.sync, size: 24),
        label: Text(context.l10n.forceSync),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, dynamic stats) {
    return Row(
      children: [
        Expanded(
          child: StatBlock(
            label: context.l10n.statusPending,
            value: stats.pendingUploads.toString(),
            icon: Icons.cloud_upload_outlined,
            color: context.colors.pending,
          ),
        ),
        Expanded(
          child: StatBlock(
            label: context.l10n.statusSynced,
            value: stats.syncedToday.toString(),
            icon: Icons.check_circle_outline,
            color: context.colors.success,
          ),
        ),
        Expanded(
          child: StatBlock(
            label: context.l10n.totalObservations,
            value: stats.totalObservations.toString(),
            icon: Icons.analytics_outlined,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    required VoidCallback onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
          ),
          TextButton(onPressed: onAction, child: Text(context.l10n.viewAll)),
        ],
      ),
    );
  }
}

class _ShimmerPlaceholder extends StatelessWidget {
  const _ShimmerPlaceholder({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: AppRadius.md,
      ),
    );
  }
}
