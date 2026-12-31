import 'package:field_sync/shared/application/auth_session_provider.dart';
import 'package:field_sync/shared/application/photo_providers.dart';
import 'package:field_sync/shared/application/projects_provider.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/domain/models/api_failure.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_photo_store.dart';
import '../../support/fake_server.dart';
import '../../support/server_overrides.dart';
import '../../support/test_database.dart';

void main() {
  late FakeServer server;
  late FakeSessionStore store;
  late FakePhotoStore photos;
  late ProviderContainer container;

  /// A device holding the sample data, as left by the version before sign-in.
  Future<void> start({FakeSessionStore? session}) async {
    server = FakeServer();
    store = session ?? FakeSessionStore();
    photos = FakePhotoStore();
    container = ProviderContainer(
      overrides: [
        ...serverOverrides(server, store),
        appDatabaseProvider.overrideWithValue(testDatabase()),
        photoStoreProvider.overrideWithValue(photos),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authSessionProvider.future);
  }

  AuthSession session() => container.read(authSessionProvider.notifier);

  Future<int> observations() async =>
      (await container.read(observationRepositoryProvider).getObservations())
          .length;

  Future<bool> never(int unsent) async => fail('Should not ask');

  Future<void> signIn({ConfirmReplace? confirmReplace}) => session().signIn(
    'user-a@example.org',
    server.password,
    confirmReplace: confirmReplace ?? never,
  );

  Future<void> addEntry() async {
    final repository = container.read(observationRepositoryProvider);
    final database = container.read(appDatabaseProvider);
    await database.customStatement(
      'INSERT INTO observations (id, project_id, title, summary, timestamp, '
      'status, weather, notes, photos, specimen_health) VALUES '
      "('mine', 'server-project', 'Kept', '', '2026-05-04T03:02:01.000Z', "
      "'pending', '', '', '[]', 0.5)",
    );
    await database.customStatement(
      'INSERT INTO sync_items (id, record_id, type, status, created_at, '
      "retry_count) VALUES ('q', 'mine', 'observation', 'pending', "
      "'2026-05-04T03:02:01.000Z', 0)",
    );
    expect((await repository.getObservations()).single.id, 'mine');
  }

  test('a first sign-in removes test data and loads the projects', () async {
    await start();
    expect(await observations(), isPositive);

    await signIn();

    expect(container.read(authSessionProvider).value?.id, 'user-a');
    expect(store.session?.refreshToken, 'refresh-1');
    expect(await observations(), 0);
    expect(photos.deletedAll, isTrue);
    final projects = await container.read(projectsProvider.future);
    expect(projects.single.name, 'Canopy survey');
  });

  test('signing in again as the same account keeps its data', () async {
    await start();
    await signIn();
    await addEntry();

    await signIn();

    expect(await observations(), 1);
  });

  test('another account is asked before unsent data is deleted', () async {
    await start();
    await signIn();
    await addEntry();
    server.userId = 'user-b';
    int? asked;

    await signIn(
      confirmReplace: (unsent) async {
        asked = unsent;
        return false;
      },
    );

    expect(asked, 1);
    expect(await observations(), 1);
    expect(store.session?.user.id, 'user-a');

    await signIn(confirmReplace: (_) async => true);

    expect(await observations(), 0);
    expect(store.session?.user.id, 'user-b');
  });

  test('a wrong password changes nothing', () async {
    await start();
    final before = await observations();

    await expectLater(
      session().signIn('a@example.org', 'wrong', confirmReplace: never),
      throwsA(isA<ApiFailure>()),
    );

    expect(store.session, isNull);
    expect(await observations(), before);
  });

  test('signing out offline removes the data and the session', () async {
    await start();
    await signIn();
    await addEntry();
    server.offline = true;

    await session().signOut();

    expect(container.read(authSessionProvider).value, isNull);
    expect(store.session, isNull);
    expect(await observations(), 0);
  });

  test('stays signed in when started offline', () async {
    await start(session: signedInStore());
    server.offline = true;

    container.invalidate(authSessionProvider);
    final user = await container.read(authSessionProvider.future);

    expect(user?.isAuthenticated, isTrue);
  });
}
