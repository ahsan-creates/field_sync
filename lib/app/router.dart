import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

// Placeholder screen imports (will create these next)
import 'package:field_sync/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:field_sync/features/project_history/presentation/screens/history_screen.dart';
import 'package:field_sync/features/outbox/presentation/screens/outbox_screen.dart';
import 'package:field_sync/features/settings_auth/presentation/screens/settings_screen.dart';
import 'package:field_sync/features/observation_form/presentation/screens/observation_form_screen.dart';
import 'package:field_sync/features/observation_detail/presentation/screens/observation_detail_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);
// final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

final goRouter = GoRouter(
  initialLocation: '/',
  navigatorKey: _rootNavigatorKey,
  debugLogDiagnostics: true,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              name: 'dashboard',
              builder: (context, state) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/history',
              name: 'history',
              builder: (context, state) => const HistoryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/outbox',
              name: 'outbox',
              builder: (context, state) => const OutboxScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              name: 'settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/new-observation',
      name: 'new_observation',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ObservationFormScreen(),
    ),
    GoRoute(
      path: '/observations/:id',
      name: 'observation',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          ObservationDetailScreen(observationId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/observations/:id/edit',
      name: 'edit_observation',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          ObservationFormScreen(observationId: state.pathParameters['id']),
    ),
  ],
);

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        destinations: const [
          NavigationDestination(
            label: 'Dashboard',
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
          ),
          NavigationDestination(
            label: 'History',
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
          ),
          NavigationDestination(
            label: 'Outbox',
            icon: Icon(Icons.sync_outlined),
            selectedIcon: Icon(Icons.sync),
          ),
          NavigationDestination(
            label: 'Settings',
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
          ),
        ],
        onDestinationSelected: (int index) => _onTap(context, index),
      ),
      floatingActionButton:
          navigationShell.currentIndex == 0 || navigationShell.currentIndex == 1
          ? FloatingActionButton(
              onPressed: () => context.pushNamed('new_observation'),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  void _onTap(BuildContext context, int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}
