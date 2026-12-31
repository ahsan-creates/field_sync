import 'package:field_sync/app/router.dart';
import 'package:field_sync/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:field_sync/features/settings_auth/presentation/screens/sign_in_screen.dart';
import 'package:field_sync/shared/application/photo_providers.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_photo_store.dart';
import '../../support/fake_server.dart';
import '../../support/server_overrides.dart';
import '../../support/test_database.dart';

void main() {
  late FakeServer server;

  Future<void> openApp(WidgetTester tester, FakeSessionStore store) async {
    server = FakeServer();
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...serverOverrides(server, store),
          appDatabaseProvider.overrideWithValue(testDatabase()),
          photoStoreProvider.overrideWithValue(FakePhotoStore()),
        ],
        child: Consumer(
          builder: (context, ref, _) =>
              MaterialApp.router(routerConfig: ref.watch(routerProvider)),
        ),
      ),
    );
    await settle(tester);
  }

  testWidgets('signed out, only the sign-in screen shows', (tester) async {
    await openApp(tester, FakeSessionStore());

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a wrong password is reported', (tester) async {
    await openApp(tester, FakeSessionStore());

    await tester.enterText(find.byType(TextField).at(0), 'a@example.org');
    await tester.enterText(find.byType(TextField).at(1), 'wrong');
    await tester.tap(find.text('Sign in'));
    await settle(tester);

    expect(find.text('The email or password is wrong.'), findsOneWidget);
  });

  testWidgets('an invite code leads into the app', (tester) async {
    await openApp(tester, FakeSessionStore());
    await tester.tap(find.text('I have an invite code'));
    await tester.pump();

    await tester.enterText(find.byType(TextField).at(0), 'a@example.org');
    await tester.enterText(find.byType(TextField).at(1), 'GOOD-CODE');
    await tester.enterText(find.byType(TextField).at(2), 'a long password');
    await tester.tap(find.text('Set password'));
    await settle(tester);

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Canopy survey'), findsOneWidget);
  });

  testWidgets('an ended session keeps the app open with a banner', (
    tester,
  ) async {
    final store = signedInStore();
    await openApp(tester, store);
    server.rejectsRefresh = true;
    server.expireAccessToken();

    await tester.tap(find.text('Settings'));
    await settle(tester);
    // Pulling to refresh asks the server, which now says no.
    await tester.tap(find.text('Dashboard'));
    await settle(tester);
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 500),
      1000,
    );
    await settle(tester);

    expect(find.text('Sign in again to keep syncing.'), findsOneWidget);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('signing out warns about unsent entries', (tester) async {
    final store = signedInStore();
    await openApp(tester, store);
    await tester.tap(find.text('Settings'));
    await settle(tester);

    await tester.tap(find.text('Sign Out'));
    await settle(tester);
    expect(find.textContaining('have not uploaded'), findsOneWidget);
    await tester.tap(find.text('Delete and sign out'));
    await settle(tester);

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(store.session, isNull);
  });
}

/// The database and the server answer between frames.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  await tester.pumpAndSettle();
}
