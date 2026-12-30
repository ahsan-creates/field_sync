import 'dart:io';

import 'package:drift/drift.dart';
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
  test('data, settings and selection survive a restart', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final folder = await Directory.systemTemp.createTemp('field_sync_test');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/db.sqlite');
    AppDatabase open() => AppDatabase(NativeDatabase(file));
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
    final connection = await verifier.startAt(1);
    final database = AppDatabase(connection);
    addTearDown(database.close);

    await verifier.migrateAndValidate(database, 1);
  });
}
