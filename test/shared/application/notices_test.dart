import 'package:field_sync/shared/application/observations_provider.dart';
import 'package:field_sync/shared/application/photo_providers.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/application/settings_provider.dart';
import 'package:field_sync/shared/application/sync_controller.dart';
import 'package:field_sync/shared/data/services/notifier.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_notifier.dart';
import '../../support/fake_photo_store.dart';
import '../../support/fake_server.dart';
import '../../support/server_overrides.dart';
import '../../support/test_database.dart';

void main() {
  late FakeServer server;
  late FakeNotifier notifier;
  late ProviderContainer container;

  Future<void> start(WidgetTester tester) async {
    server = FakeServer();
    notifier = FakeNotifier();
    container = ProviderContainer(
      overrides: [
        ...serverOverrides(server, signedInStore(), notifier: notifier),
        appDatabaseProvider.overrideWithValue(testDatabase()),
        photoStoreProvider.overrideWithValue(FakePhotoStore()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(syncControllerProvider, (_, _) {});
    await settle(tester);
  }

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
    await settle(tester);
  }

  testWidgets('asks to show notifications once signed in', (tester) async {
    await start(tester);

    expect(notifier.asked, 1);
  });

  testWidgets('a refused upload is announced', (tester) async {
    await start(tester);
    // The sample data held entries that had been waiting.
    notifier.shown.clear();
    server.rejectsUploads = 'validation_failed';

    await submit(tester);

    expect(notifier.shown.map((n) => n.$1), [NoticeKind.uploadFailed]);
  });

  testWidgets('an upload that did not wait is not announced', (tester) async {
    await start(tester);
    notifier.shown.clear();

    await submit(tester);

    expect(notifier.shown, isEmpty);
  });

  testWidgets('nothing is shown when notifications are off', (tester) async {
    await start(tester);
    await container.read(settingsProvider.notifier).toggleNotifications(false);
    notifier.shown.clear();
    server.rejectsUploads = 'validation_failed';

    await submit(tester);

    expect(notifier.shown, isEmpty);
  });

  testWidgets('a project added later is announced', (tester) async {
    await start(tester);
    notifier.shown.clear();

    server.addedProjects.add('River study');
    final synced = container.read(syncControllerProvider.notifier).sync();
    await settle(tester);
    await synced;
    await settle(tester);

    expect(notifier.shown.map((n) => n.$2), ['You were added to River study.']);
  });
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
