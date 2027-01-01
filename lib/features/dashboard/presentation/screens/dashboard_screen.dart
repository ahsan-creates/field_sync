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

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final activeProjectAsync = ref.watch(activeProjectProvider);
    final observations = ref.watch(observationsProvider).value ?? [];

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: const Text('FieldSync Dashboard'),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications_none_outlined),
            onPressed: () {
              // Notification feature placeholder
            },
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: statsAsync.when(
        data: (stats) => RefreshIndicator(
          color: context.colors.primary,
          onRefresh: () async {
            ref.invalidate(dashboardStatsProvider);
            ref.invalidate(activeProjectProvider);
            final messenger = ScaffoldMessenger.of(context);
            try {
              await ref.read(projectsProvider.notifier).refresh();
            } on ApiFailure {
              messenger.showSnackBar(
                const SnackBar(content: Text('Could not reach the server.')),
              );
            }
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.lg),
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
                          : const AppCard(
                              padding: EdgeInsets.all(AppSpacing.md),
                              child: Text(
                                'No projects yet. Ask to be added to one, '
                                'then pull down to refresh.',
                              ),
                            ),
                      loading: () => const _ShimmerPlaceholder(height: 140),
                      error: (_, _) => const SizedBox.shrink(),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    _buildQuickActions(context, ref),
                    const SizedBox(height: AppSpacing.xl),

                    _buildStatsGrid(context, stats),
                    const SizedBox(height: AppSpacing.xl),

                    _buildSectionHeader(
                      context,
                      title: 'Recent Activity',
                      onAction: () => context.go('/history'),
                    ),
                    const RecentActivityList(itemCount: 4),
                  ]),
                ),
              ),
            ],
          ),
        ),
        loading: () => const LoadingView(message: 'Loading research stats...'),
        error: (err, stack) => ErrorView(
          message: 'Could not sync dashboard data.',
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
    return StatusType.synced;
  }

  void _showProjectPicker(BuildContext context, WidgetRef ref) async {
    final projects = await ref.read(projectRepositoryProvider).getProjects();
    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      // As tall as its contents need, and scrollable when that is not enough.
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(
                'Select Active Project',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            ...projects.map(
              (project) => ListTile(
                leading: Icon(Icons.folder_open, color: context.colors.primary),
                title: Text(
                  project.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(project.location),
                onTap: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final saved = ref
                      .read(activeProjectProvider.notifier)
                      .selectProject(project);
                  Navigator.pop(context);
                  var message = 'Switched to ${project.name}';
                  try {
                    await saved;
                  } on Exception {
                    message = 'Switched, but the choice could not be saved.';
                  }
                  messenger.showSnackBar(SnackBar(content: Text(message)));
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionButton(
            label: 'New Entry',
            icon: Icons.add_circle_outline,
            color: context.colors.primary,
            onPressed: () => context.pushNamed('new_observation'),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _QuickActionButton(
            label: 'Force Sync',
            icon: Icons.sync,
            color: context.colors.accentText,
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                await ref.read(syncQueueProvider.notifier).retryAll();
              } on Exception {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Sync failed. Try again.')),
                );
                return;
              }

              if (!context.mounted) return;
              final outcome = await ref
                  .read(syncControllerProvider.notifier)
                  .sync(manual: true);
              messenger.showSnackBar(
                SnackBar(content: Text(syncMessage(outcome))),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(BuildContext context, dynamic stats) {
    return Row(
      children: [
        Expanded(
          child: StatBlock(
            label: 'Pending',
            value: stats.pendingUploads.toString(),
            icon: Icons.cloud_upload_outlined,
            color: context.colors.accent,
          ),
        ),
        Expanded(
          child: StatBlock(
            label: 'Synced',
            value: stats.syncedToday.toString(),
            icon: Icons.check_circle_outline,
            color: context.colors.success,
          ),
        ),
        Expanded(
          child: StatBlock(
            label: 'Total Observations',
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
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: context.colors.primary,
              textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            child: const Text('View All'),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        shape: const RoundedRectangleBorder(borderRadius: AppSpacing.radiusMd),
      ),
      icon: Icon(icon, size: 20),
      label: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.4),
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
        borderRadius: AppSpacing.radiusMd,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }
}
