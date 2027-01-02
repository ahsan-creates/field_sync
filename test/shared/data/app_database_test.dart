import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/data/repositories/observation_repository.dart';
import 'package:field_sync/shared/data/repositories/settings_repository.dart';
import 'package:field_sync/shared/data/repositories/sync_repository.dart';
import 'package:field_sync/shared/domain/models/app_settings.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../drift/generated/schema.dart';
import '../../support/sample_data.dart';
import '../../support/test_database.dart';

final _observation = Observation(
  id: 'new',
  projectId: 'p1',
  title: 'Orchid',
  summary: 'By the river',
  timestamp: DateTime.utc(2026, 5, 4, 3, 2, 1, 123),
  latitude: -3.119,
  longitude: -60.0217,
  photos: ['a.jpg', 'b.jpg'],
  specimenHealth: 0.8,
);

SyncItem _item(String id) => SyncItem(
  id: id,
  recordId: 'new',
  type: SyncItemType.observation,
  status: SyncStatus.pending,
  createdAt: DateTime.utc(2026, 5, 4),
);

void main() {
  test('entries discarded earlier stop looking as if they wait', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final folder = await Directory.systemTemp.createTemp('field_sync_test');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/db.sqlite');

    final first = AppDatabase(NativeDatabase(file));
    final repository = DriftObservationRepository(first);
    await repository.saveAndQueue(_observation, _item('q1'));
    // What an earlier version did on discard: only the queue item went.
    await first.delete(first.syncItems).go();
    await first.close();

    final second = AppDatabase(NativeDatabase(file));
    addTearDown(second.close);
    final observation = (await DriftObservationRepository(
      second,
    ).getObservations()).single;

    expect(observation.status, ObservationStatus.notUploaded);
  });

  test('data, settings and selection survive a restart', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final folder = await Directory.systemTemp.createTemp('field_sync_test');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/db.sqlite');
    AppDatabase open() => AppDatabase(NativeDatabase(file), insertSampleData);
    const settings = AppSettings(isOfflineMode: true, retentionDays: 90);

    final first = open();
    await DriftObservationRepository(
      first,
    ).saveAndQueue(_observation, _item('q1'));
    await DriftSyncRepository(first).removeSyncItem('s1');
    final firstSettings = DriftSettingsRepository(first);
    await firstSettings.saveSettings(settings);
    await firstSettings.saveSelectedProjectId('p2');
    await first.close();

    final second = open();
    addTearDown(second.close);
    final observations = await DriftObservationRepository(
      second,
    ).getObservations();
    final queue = await DriftSyncRepository(second).getSyncQueue();
    final secondSettings = DriftSettingsRepository(second);

    expect(observations.singleWhere((o) => o.id == 'new'), _observation);
    // Sample data is added once, so what was removed stays removed.
    expect(queue.map((item) => item.id), unorderedEquals(['q1', 's2']));
    expect(await secondSettings.getSettings(), settings);
    expect(await secondSettings.getSelectedProjectId(), 'p2');
  });

  test('nothing is saved if the observation cannot be queued', () async {
    final repository = DriftObservationRepository(testDatabase());

    // The sample queue already uses this id, so the second insert fails.
    await expectLater(
      repository.saveAndQueue(_observation, _item('s1')),
      throwsException,
    );

    final observations = await repository.getObservations();
    expect(observations.where((o) => o.id == 'new'), isEmpty);
  });

  test('a new database matches the recorded schema', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final connection = await verifier.startAt(3);
    final database = AppDatabase(connection);
    addTearDown(database.close);

    await verifier.migrateAndValidate(database, 3);
  });

  test('upgrading from version 1 keeps the data', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase.execute(
      'INSERT INTO observations (id, project_id, title, summary, timestamp, '
      'latitude, longitude, status, weather, notes, photos, specimen_health) '
      "VALUES ('old', 'p1', 'Kept', 'Text', '2026-05-04T03:02:01.000Z', "
      "-3.1, -60.0, 'pending', '', '', '[]', 0.5)",
    );
    final database = AppDatabase(schema.newConnection());
    addTearDown(database.close);

    await verifier.migrateAndValidate(database, 3);

    final observations = await DriftObservationRepository(
      database,
    ).getObservations();
    final old = observations.single;
    expect(old.title, 'Kept');
    expect(old.latitude, -3.1);
    expect(old.longitude, -60.0);
    expect(old.accuracy, isNull);
    expect(old.editedAt, isNull);
  });

  test('upgrading from version 2 keeps the data', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(2);
    schema.rawDatabase.execute(
      'INSERT INTO observations (id, project_id, title, summary, timestamp, '
      'status, weather, notes, photos, specimen_health) '
      "VALUES ('old', 'p1', 'Kept', 'Text', '2026-05-04T03:02:01.000Z', "
      "'pending', '', '', '[]', 0.5)",
    );
    final database = AppDatabase(schema.newConnection());
    addTearDown(database.close);

    await verifier.migrateAndValidate(database, 3);

    final repository = DriftObservationRepository(database);
    expect((await repository.getObservations()).single.title, 'Kept');
  });

  test('an observation without a position stays without one', () async {
    final repository = DriftObservationRepository(testDatabase());

    await repository.saveAndQueue(
      _observation.copyWith(latitude: null, longitude: null),
      _item('q1'),
    );

    final saved = (await repository.getObservations()).singleWhere(
      (o) => o.id == 'new',
    );
    expect(saved.latitude, isNull);
    expect(saved.longitude, isNull);
  });
}
