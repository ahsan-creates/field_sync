import 'package:field_sync/core/theme/app_radius.dart';
import 'package:field_sync/shared/widgets/app_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/shared/application/observations_provider.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/widgets/state_views.dart';
import 'package:field_sync/features/project_history/presentation/widgets/history_list_item.dart';
import 'package:field_sync/features/project_history/presentation/widgets/history_filter_bar.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/l10n/l10n.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  static const double _searchHeight = 56;

  /// The search field with its padding, the filter chips and the gap below.
  static const double _headerHeight =
      AppSpacing.sm +
      _searchHeight +
      AppSpacing.sm +
      HistoryFilterBar.height +
      AppSpacing.sm;

  String _searchQuery = '';
  ObservationStatus? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    // Refreshing the provider periodically or on pull-to-refresh
    final observationsAsync = ref.watch(observationsProvider);

    return AppScaffold(
      appBar: AppBar(
        title: Text(context.l10n.historyTitle),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(_headerHeight),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: SearchBar(
                  constraints: const BoxConstraints.tightFor(
                    height: _searchHeight,
                  ),
                  hintText: context.l10n.searchHint,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  leading: const Icon(Icons.search, size: 20),
                  elevation: WidgetStateProperty.all(0),
                  backgroundColor: WidgetStateProperty.all(context.colors.fill),
                  padding: WidgetStateProperty.all(
                    const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  ),
                  shape: WidgetStateProperty.all(
                    const RoundedRectangleBorder(borderRadius: AppRadius.md),
                  ),
                ),
              ),
              HistoryFilterBar(
                selectedStatus: _selectedStatus,
                onStatusChanged: (status) =>
                    setState(() => _selectedStatus = status),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
      body: observationsAsync.when(
        data: (observations) {
          final filtered = observations.where((o) {
            final matchesStatus =
                _selectedStatus == null || o.status == _selectedStatus;
            final matchesSearch =
                o.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                o.summary.toLowerCase().contains(_searchQuery.toLowerCase());
            return matchesStatus && matchesSearch;
          }).toList();

          if (filtered.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => ref.refresh(observationsProvider.future),
              color: context.colors.primary,
              child: ListView(
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                  EmptyStateView(
                    title: context.l10n.noResults,
                    message: context.l10n.noResultsHint,
                    icon: Icons.search_off_outlined,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.refresh(observationsProvider.future),
            color: context.colors.primary,
            child: ListView.builder(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                MediaQuery.paddingOf(context).bottom + AppSpacing.fabClearance,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final obs = filtered[index];
                return HistoryListItem(
                  observation: obs,
                  onTap: () => context.pushNamed(
                    'observation',
                    pathParameters: {'id': obs.id},
                  ),
                );
              },
            ),
          );
        },
        loading: () => LoadingView(message: context.l10n.loadingHistory),
        error: (err, _) => ErrorView(
          message: context.l10n.couldNotLoadHistory,
          onRetry: () => ref.refresh(observationsProvider),
        ),
      ),
    );
  }
}
