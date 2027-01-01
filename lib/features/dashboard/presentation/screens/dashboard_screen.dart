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

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: Text(context.l10n.dashboardTitle),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: context.l10n.notifications,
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
                          : AppCard(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Text(context.l10n.noProjects),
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
                context.l10n.selectProject,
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
            label: context.l10n.newEntry,
            icon: Icons.add_circle_outline,
            color: context.colors.primary,
            onPressed: () => context.pushNamed('new_observation'),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _QuickActionButton(
            label: context.l10n.forceSync,
            icon: Icons.sync,
            color: context.colors.accentText,
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final l10n = context.l10n;
              try {
                await ref.read(syncQueueProvider.notifier).retryAll();
              } on Exception {
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.syncFailed)),
                );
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
            child: Text(context.l10n.viewAll),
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
