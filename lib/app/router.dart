import 'package:field_sync/shared/widgets/glass/glass_navigation_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:field_sync/features/project_history/presentation/screens/history_screen.dart';
import 'package:field_sync/features/outbox/presentation/screens/outbox_screen.dart';
import 'package:field_sync/features/settings_auth/presentation/screens/settings_screen.dart';
import 'package:field_sync/features/observation_form/presentation/screens/observation_form_screen.dart';
import 'package:field_sync/features/observation_detail/presentation/screens/observation_detail_screen.dart';
import 'package:field_sync/features/settings_auth/presentation/screens/sign_in_screen.dart';
import 'package:field_sync/shared/application/auth_session_provider.dart';
import 'package:field_sync/shared/widgets/state_views.dart';
import 'package:field_sync/l10n/l10n.dart';

part 'router.g.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// The app's routes. Everything but signing in needs a signed-in researcher.
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final sessionChanges = ValueNotifier<int>(0);
  ref.listen(authSessionProvider, (_, _) => sessionChanges.value++);
  final router = createRouter(
    refreshListenable: sessionChanges,
    redirect: (context, state) =>
        redirectFor(ref.read(authSessionProvider), state.matchedLocation),
  );
  ref.onDispose(() {
    router.dispose();
    sessionChanges.dispose();
  });
  return router;
}

/// Where to send a visit to [location], or null to allow it.
String? redirectFor(AsyncValue<Object?> session, String location) {
  if (session.isLoading && !session.hasValue) return '/splash';
  if (session.value == null) return location == '/sign-in' ? null : '/sign-in';
  // An ended session may still visit the sign-in screen, to renew itself.
  return location == '/splash' ? '/' : null;
}

GoRouter createRouter({
  Listenable? refreshListenable,
  GoRouterRedirect? redirect,
}) => GoRouter(
  initialLocation: '/',
  navigatorKey: _rootNavigatorKey,
  refreshListenable: refreshListenable,
  redirect: redirect,
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const Scaffold(body: LoadingView()),
    ),
    GoRoute(
      path: '/sign-in',
      name: 'sign_in',
      builder: (context, state) => const SignInScreen(),
    ),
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

class ScaffoldWithNavBar extends ConsumerWidget {
  const ScaffoldWithNavBar({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authSessionProvider).value;

    return Scaffold(
      // Each screen scrolls under the glass bar, and pads its own end.
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (user != null && !user.isAuthenticated)
            MaterialBanner(
              content: Text(context.l10n.signInAgainBanner),
              actions: [
                TextButton(
                  onPressed: () => context.pushNamed('sign_in'),
                  child: Text(context.l10n.signIn),
                ),
              ],
            ),
          GlassNavigationBar(
            selectedIndex: navigationShell.currentIndex,
            destinations: [
              NavigationDestination(
                label: context.l10n.navDashboard,
                icon: const Icon(Icons.dashboard_outlined),
                selectedIcon: const Icon(Icons.dashboard),
              ),
              NavigationDestination(
                label: context.l10n.navHistory,
                icon: const Icon(Icons.history_outlined),
                selectedIcon: const Icon(Icons.history),
              ),
              NavigationDestination(
                label: context.l10n.navOutbox,
                icon: const Icon(Icons.sync_outlined),
                selectedIcon: const Icon(Icons.sync),
              ),
              NavigationDestination(
                label: context.l10n.settings,
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
              ),
            ],
            onDestinationSelected: (int index) => _onTap(context, index),
          ),
        ],
      ),
      floatingActionButton:
          navigationShell.currentIndex == 0 || navigationShell.currentIndex == 1
          ? FloatingActionButton.extended(
              tooltip: context.l10n.newObservation,
              onPressed: () => context.pushNamed('new_observation'),
              // Solid, as it is the screen's main action.
              backgroundColor: context.colors.primary,
              foregroundColor: context.colors.onPrimary,
              icon: const Icon(Icons.add),
              label: Text(context.l10n.newEntry),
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
