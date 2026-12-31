import 'package:field_sync/shared/application/auth_session_provider.dart';
import 'package:field_sync/shared/application/observations_provider.dart';
import 'package:field_sync/shared/application/photo_providers.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/application/settings_provider.dart';
import 'package:field_sync/shared/application/sync_controller.dart';
import 'package:field_sync/shared/data/services/network.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_network.dart';
import '../../support/fake_photo_store.dart';
import '../../support/fake_server.dart';
import '../../support/server_overrides.dart';
import '../../support/test_database.dart';

void main() {
  late FakeServer server;
  late FakeNetwork network;
  late ProviderContainer container;

  Future<void> start(WidgetTester tester, {NetworkKind? kind}) async {
    server = FakeServer();
    network = FakeNetwork()..kind = kind ?? NetworkKind.wifi;
    container = ProviderContainer(
      overrides: [
        ...serverOverrides(server, signedInStore(), network: network),
        appDatabaseProvider.overrideWithValue(testDatabase()),
        photoStoreProvider.overrideWithValue(FakePhotoStore()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(syncControllerProvider, (_, _) {});
    await settle(tester);
  }

  SyncController controller() =>
      container.read(syncControllerProvider.notifier);

  Future<void> submit(WidgetTester tester) async {
    final saved = container
        .read(observationsProvider.notifier)
        .submit(
          Observation(
            id: 'new',
            projectId: 'server-project',
            title: 'Orchid',
            summary: '',
            timestamp: DateTime.now(),
          ),
        );
    await settle(tester);
    await saved;
  }

  testWidgets('a new entry is uploaded without being asked', (tester) async {
    await start(tester);

    await submit(tester);

    expect(server.observations, contains('new'));
  });

  testWidgets('waits for Wi-Fi, then sends when it arrives', (tester) async {
    await start(tester, kind: NetworkKind.other);
    await submit(tester);
    expect(server.observations, isEmpty);

    final asked = controller().sync(manual: true);
    await settle(tester);
    expect(await asked, SyncOutcome.waitingForWifi);

    network.change(NetworkKind.wifi);
    await settle(tester);

    expect(server.observations, contains('new'));
  });

  testWidgets('offline mode syncs only when asked', (tester) async {
    await start(tester, kind: NetworkKind.none);
    final saved = container
        .read(settingsProvider.notifier)
        .toggleOfflineMode(true);
    await settle(tester);
    await saved;
    network.kind = NetworkKind.wifi;
    await submit(tester);
    expect(server.observations, isEmpty);

    final asked = controller().sync(manual: true);
    await settle(tester);
    await asked;

    expect(server.observations, contains('new'));
  });

  testWidgets('tries again after longer waits', (tester) async {
    await start(tester);
    server.offline = true;
    await submit(tester);
    int attempts() => server.requests.where((r) => r.contains('new')).length;
    final first = attempts();

    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(attempts(), first + 1);

    server.offline = false;
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);

    expect(server.observations, contains('new'));
  });

  testWidgets('signing out stops syncing', (tester) async {
    await start(tester);
    final done = container.read(authSessionProvider.notifier).signOut();
    await settle(tester);
    await done;
    server.requests.clear();

    final asked = controller().sync(manual: true);
    await settle(tester);

    expect(await asked, SyncOutcome.signInNeeded);
    expect(server.requests, isEmpty);
  });
}

/// Lets the database and the server answer, without reaching the first retry.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}
