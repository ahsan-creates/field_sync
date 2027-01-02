import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/data/repositories/observation_repository.dart';
import 'package:field_sync/shared/data/repositories/settings_repository.dart';
import 'package:field_sync/shared/data/repositories/sync_repository.dart';
import 'package:field_sync/shared/data/services/api_client.dart';
import 'package:field_sync/shared/data/services/photo_store.dart';
import 'package:field_sync/shared/data/sync/observation_json.dart';
import 'package:field_sync/shared/data/sync/sync_engine.dart';
import 'package:field_sync/shared/domain/models/api_failure.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_server.dart';
import '../../../support/server_overrides.dart';

const _jpeg = [0xff, 0xd8, 0xff, 0xe0, 1, 2];

/// One phone: its database, photo folder and connection to the server.
class _Phone {
  _Phone(FakeServer server) {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    database = AppDatabase(NativeDatabase.memory());
    folder = Directory.systemTemp.createTempSync('sync_test');
    photos = DevicePhotoStore(documentsDirectory: () async => folder);
    client = ApiClient(
      baseUrl: 'http://server',
      store: signedInStore(),
      adapter: server,
    );
    observations = DriftObservationRepository(database);
    queue = DriftSyncRepository(database);
    settings = DriftSettingsRepository(database);
    engine = SyncEngine(database, client, photos, settings);
    addTearDown(() async {
      await database.close();
      client.dispose();
      folder.deleteSync(recursive: true);
    });
  }

  late final AppDatabase database;
  late final Directory folder;
  late final PhotoStore photos;
  late final ApiClient client;
  late final DriftObservationRepository observations;
  late final DriftSyncRepository queue;
  late final DriftSettingsRepository settings;
  late final SyncEngine engine;

  Future<int> sync({int retentionDays = 30}) =>
      engine.run(SyncRun(), retentionDays: retentionDays);

  Future<void> save(Observation observation, [String? itemId]) =>
      observations.saveAndQueue(
        observation,
        SyncItem(
          id: itemId ?? 'q-${observation.id}',
          recordId: observation.id,
          type: SyncItemType.observation,
          status: SyncStatus.pending,
          createdAt: DateTime.now(),
        ),
      );

  Future<File> photo(String name) async =>
      File('${(await photos.directory()).path}/$name');

  Future<Observation> get(String id) async =>
      (await observations.getObservations()).singleWhere((o) => o.id == id);
}

Observation _observation({
  String id = 'a',
  String title = 'Orchid',
  List<String> photos = const [],
  DateTime? editedAt,
}) {
  final now = editedAt ?? DateTime.now();
  return Observation(
    id: id,
    projectId: 'server-project',
    title: title,
    summary: 'By the river',
    timestamp: now,
    editedAt: now,
    photos: photos,
  );
}

void main() {
  test('counts uploads that had been waiting', () async {
    final phone = _Phone(FakeServer());
    await phone.observations.saveAndQueue(
      Observation(
        id: 'old',
        projectId: 'server-project',
        title: 'Orchid',
        summary: '',
        timestamp: DateTime.now(),
      ),
      SyncItem(
        id: 'q-old',
        recordId: 'old',
        type: SyncItemType.observation,
        status: SyncStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    );
    final run = SyncRun();

    await phone.engine.run(run, retentionDays: 30);

    expect(run.delayedUploads, 1);
  });

  test('a discarded upload is marked, and can be sent again', () async {
    final server = FakeServer();
    final phone = _Phone(server);
    final edited = DateTime.now().subtract(const Duration(days: 1));
    await phone.save(
      Observation(
        id: 'a',
        projectId: 'server-project',
        title: 'Orchid',
        summary: '',
        timestamp: edited,
        editedAt: edited,
      ),
    );

    await phone.queue.removeSyncItem('q-a');
    await phone.sync();

    expect((await phone.get('a')).status, ObservationStatus.notUploaded);
    expect(server.observations, isEmpty);

    await phone.save(
      (await phone.get('a')).copyWith(status: ObservationStatus.pending),
    );
    await phone.sync();

    expect((await phone.get('a')).status, ObservationStatus.synced);
    expect(server.observations.keys, ['a']);
  });

  late FakeServer server;
  late _Phone phone;

  setUp(() {
    server = FakeServer();
    phone = _Phone(server);
  });

  test('uploads an entry and its photos, then marks it synced', () async {
    (await phone.photo('p.jpg')).writeAsBytesSync(_jpeg);
    await phone.save(_observation(photos: ['p.jpg']));

    expect(await phone.sync(), 0);

    expect(server.observations['a']?['title'], 'Orchid');
    expect(server.photos['a/p.jpg'], _jpeg);
    expect(await phone.queue.getSyncQueue(), isEmpty);
    expect((await phone.get('a')).status, ObservationStatus.synced);
  });

  test('sends only the photos the server lacks', () async {
    (await phone.photo('p.jpg')).writeAsBytesSync(_jpeg);
    await phone.save(_observation(photos: ['p.jpg']));
    await phone.sync();
    server.requests.clear();

    await phone.save(_observation(photos: ['p.jpg'], title: 'Renamed'));
    await phone.sync();

    expect(server.requests.where((r) => r.contains('/photos/')), isEmpty);
    expect(server.observations['a']?['title'], 'Renamed');
  });

  test('keeps the entry queued when the server cannot be reached', () async {
    await phone.save(_observation());
    server.offline = true;

    await expectLater(phone.sync(), throwsA(isA<ApiFailure>()));

    final item = (await phone.queue.getSyncQueue()).single;
    expect(item.status, SyncStatus.pending);
    server.offline = false;
    await phone.sync();
    expect(server.observations, contains('a'));
  });

  test('a refused entry is marked failed and not sent again', () async {
    await phone.save(_observation());
    server.rejectsUploads = 'unknown_project';

    expect(await phone.sync(), 1);
    server.requests.clear();
    await phone.sync();

    final item = (await phone.queue.getSyncQueue()).single;
    expect(item.status, SyncStatus.failed);
    expect(item.errorMessage, SyncFailureCode.unknownProject);
    expect((await phone.get('a')).status, ObservationStatus.failed);
    expect(server.requests, isNot(contains('/observations/a')));
  });

  test('a lost photo file fails the entry rather than hiding it', () async {
    await phone.save(_observation(photos: ['gone.jpg']));

    expect(await phone.sync(), 1);

    final item = (await phone.queue.getSyncQueue()).single;
    expect(item.errorMessage, SyncFailureCode.photoMissing);
  });

  test('downloads what another phone uploaded, with photos', () async {
    final other = _Phone(server);
    (await other.photo('p.jpg')).writeAsBytesSync(_jpeg);
    await other.save(_observation(photos: ['p.jpg']));
    await other.sync();

    await phone.sync();

    final copy = await phone.get('a');
    expect(copy.status, ObservationStatus.synced);
    expect(copy.title, 'Orchid');
    expect((await phone.photo('p.jpg')).readAsBytesSync(), _jpeg);
    expect(await phone.settings.getSyncCursor(), 1);
  });

  test('the newer edit wins over an older one still queued', () async {
    final old = DateTime.now().subtract(const Duration(hours: 1));
    server.put('a', observationToJson(_observation(title: 'Newer')));
    await phone.save(_observation(title: 'Older', editedAt: old));

    await phone.sync();

    expect((await phone.get('a')).title, 'Newer');
    expect((await phone.get('a')).status, ObservationStatus.synced);
    expect(await phone.queue.getSyncQueue(), isEmpty);
  });

  test('removes old uploaded records but never unsent ones', () async {
    final old = DateTime.now().subtract(const Duration(days: 60));
    (await phone.photo('p.jpg')).writeAsBytesSync(_jpeg);
    await phone.save(_observation(photos: ['p.jpg'], editedAt: old));
    await phone.save(_observation(id: 'b', editedAt: old));
    await phone.queue.removeSyncItem('q-b');

    await phone.sync(retentionDays: 30);

    final left = await phone.observations.getObservations();
    expect(left.map((o) => o.id), ['b']);
    expect((await phone.photo('p.jpg')).existsSync(), isFalse);
    expect(server.observations, contains('a'));
  });

  test('a stopped run writes and sends nothing', () async {
    await phone.save(_observation());
    final run = SyncRun()..isCancelled = true;

    await expectLater(
      phone.engine.run(run, retentionDays: 30),
      throwsA(isA<SyncCancelled>()),
    );

    expect(server.observations, isEmpty);
  });
}
