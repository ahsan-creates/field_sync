import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:field_sync/core/theme/app_colors.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/widgets/state_views.dart';
import 'package:field_sync/features/project_history/presentation/widgets/history_list_item.dart';
import 'package:field_sync/features/project_history/presentation/widgets/history_filter_bar.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _searchQuery = '';
  ObservationStatus? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    // Refreshing the provider periodically or on pull-to-refresh
    final observationsAsync = ref.watch(_observationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Research History'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(115),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SearchBar(
                  hintText: 'Search Observations...',
                  onChanged: (value) => setState(() => _searchQuery = value),
                  leading: const Icon(Icons.search, size: 20),
                  elevation: WidgetStateProperty.all(0),
                  backgroundColor: WidgetStateProperty.all(Colors.grey.shade100),
                  padding: WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: 16)),
                  shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                ),
              ),
              HistoryFilterBar(
                selectedStatus: _selectedStatus,
                onStatusChanged: (status) => setState(() => _selectedStatus = status),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      body: observationsAsync.when(
        data: (observations) {
          final filtered = observations.where((o) {
            final matchesStatus = _selectedStatus == null || o.status == _selectedStatus;
            final matchesSearch = o.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                o.summary.toLowerCase().contains(_searchQuery.toLowerCase());
            return matchesStatus && matchesSearch;
          }).toList();

          if (filtered.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => ref.refresh(_observationsProvider.future),
              color: AppColors.primary,
              child: ListView(
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                  const EmptyStateView(
                    title: 'No results matched',
                    message: 'Try adjusting your filters or search keywords.',
                    icon: Icons.search_off_outlined,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.refresh(_observationsProvider.future),
            color: AppColors.primary,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final obs = filtered[index];
                return HistoryListItem(
                  observation: obs,
                  onTap: () {
                    // Future: Navigate to detailed log view
                  },
                );
              },
            ),
          );
        },
        loading: () => const LoadingView(message: 'Querying historical research data...'),
        error: (err, _) => ErrorView(
          message: 'Could not load research archives.',
          onRetry: () => ref.refresh(_observationsProvider),
        ),
      ),
    );
  }
}

// Internal provider that fetches all historical records
final _observationsProvider = FutureProvider<List<Observation>>((ref) async {
  final repo = ref.watch(observationRepositoryProvider);
  final all = await repo.getObservations();
  
  // Return records sorted by descending timestamp by default
  all.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  return all;
});

