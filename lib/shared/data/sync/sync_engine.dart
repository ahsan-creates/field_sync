import 'dart:io';

import 'package:drift/drift.dart';
import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/data/local/mappers.dart';
import 'package:field_sync/shared/data/repositories/settings_repository.dart';
import 'package:field_sync/shared/data/services/api_client.dart';
import 'package:field_sync/shared/data/services/photo_store.dart';
import 'package:field_sync/shared/data/sync/observation_json.dart';
import 'package:field_sync/shared/domain/models/api_failure.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';

/// Thrown inside a run that was stopped, for example by signing out.
class SyncCancelled implements Exception {}

/// Lets a run be stopped. Once cancelled, it writes and sends nothing more.
class SyncRun {
  bool isCancelled = false;

  /// How many entries this run uploaded after they had been waiting a while.
  int delayedUploads = 0;

  void check() {
    if (isCancelled) throw SyncCancelled();
  }
}

/// The run in progress, so that it can be stopped from outside.
class SyncRuns {
  SyncRun _current = SyncRun();

  SyncRun start() => _current = SyncRun();

  void cancel() => _current.isCancelled = true;
}

/// One photo of a queued observation is not on the phone.
class _PhotoMissing implements Exception {}

/// Long enough that the researcher has stopped watching for it.
const Duration _waitingAWhile = Duration(minutes: 2);

/// Failures that are about the connection or the session, not one entry.
const Set<String> _stopsTheRun = {
  ApiFailure.unreachable,
  ApiFailure.notConfigured,
  ApiFailure.invalidSession,
  'refresh_conflict',
  'too_many_requests',
  'internal_error',
};

/// Moves observations and photos between this device and the server.
class SyncEngine {
  SyncEngine(this._database, this._client, this._photos, this._settings);

  final AppDatabase _database;
  final ApiClient _client;
  final PhotoStore _photos;
  final SettingsRepository _settings;

  /// Uploads the queue, downloads changes and removes old uploaded records.
  /// Returns how many entries could not be uploaded. Throws [ApiFailure] when
  /// the server cannot be used at all, leaving the rest for later.
  Future<int> run(SyncRun run, {required int retentionDays}) async {
    final oldest = DateTime.now().subtract(Duration(days: retentionDays));
    final failed = await _upload(run);
    await _download(run, oldest);
    await _removeOld(run, oldest);
    return failed;
  }

  Future<int> _upload(SyncRun run) async {
    final query = _database.select(_database.syncItems)
      ..where((row) => row.status.equalsValue(SyncStatus.failed).not())
      ..orderBy([(row) => OrderingTerm.asc(row.createdAt)]);

    var failed = 0;
    for (final item in await query.get()) {
      run.check();
      final observation = await _find(item.recordId);
      if (observation == null) {
        await _removeItem(item.id);
        continue;
      }
      await _setItem(item.id, SyncStatus.syncing);
      try {
        await _send(run, observation);
        await _finish(run, item);
        if (DateTime.now().difference(item.createdAt) > _waitingAWhile) {
          run.delayedUploads++;
        }
      } on ApiFailure catch (failure) {
        if (_stopsTheRun.contains(failure.code)) {
          run.check();
          await _setItem(item.id, SyncStatus.pending);
          rethrow;
        }
        failed++;
        await _fail(run, item, _reason(failure.code));
      } on _PhotoMissing {
        failed++;
        await _fail(run, item, SyncFailureCode.photoMissing);
      }
    }
    return failed;
  }

  Future<void> _send(SyncRun run, Observation local) async {
    run.check();
    final json =
        (await _client.put(
              '/observations/${local.id}',
              observationToJson(local),
            ))!
            as Map<String, dynamic>;
    run.check();
    final remote = RemoteObservation.fromJson(
      json['observation'] as Map<String, dynamic>,
    );

    // Edited elsewhere more recently: that version replaces this one, unless
    // this one has been edited again meanwhile.
    final lost =
        json['applied'] == false &&
        editTime(remote.observation).isAfter(editTime(local));
    if (lost) {
      final current = await _find(local.id);
      if (current != null && editTime(current) == editTime(local)) {
        await _store(run, remote);
      }
      return;
    }

    final folder = await _photos.directory();
    for (final name in local.photos) {
      if (remote.uploadedPhotos.contains(name)) continue;
      final file = File('${folder.path}/$name');
      if (!await file.exists()) throw _PhotoMissing();
      final bytes = await file.readAsBytes();
      run.check();
      await _client.putFile(
        '/observations/${local.id}/photos/$name',
        bytes,
        name.endsWith('.png') ? 'image/png' : 'image/jpeg',
      );
    }
  }

  /// Marks the entry synced, unless it was edited again while uploading; then
  /// a newer queue item has replaced this one.
  Future<void> _finish(SyncRun run, SyncItemRow item) {
    run.check();
    return _database.transaction(() async {
      if (await _removeItem(item.id) == 0) return;
      await _setStatus(item.recordId, ObservationStatus.synced);
    });
  }

  Future<void> _fail(SyncRun run, SyncItemRow item, String reason) {
    run.check();
    return _database.transaction(() async {
      final updated =
          await (_database.update(
            _database.syncItems,
          )..where((row) => row.id.equals(item.id))).write(
            SyncItemsCompanion(
              status: const Value(SyncStatus.failed),
              errorMessage: Value(reason),
            ),
          );
      if (updated == 0) return;
      await _setStatus(item.recordId, ObservationStatus.failed);
    });
  }

  String _reason(String code) => switch (code) {
    'unknown_project' => SyncFailureCode.unknownProject,
    'file_too_large' => SyncFailureCode.photoTooLarge,
    _ => SyncFailureCode.rejected,
  };

  Future<void> _download(SyncRun run, DateTime oldest) async {
    var after = await _settings.getSyncCursor();
    var hasMore = true;
    while (hasMore) {
      run.check();
      final page =
          (await _client.get('/observations?after=$after'))!
              as Map<String, dynamic>;
      for (final json in (page['observations'] as List<dynamic>)) {
        final remote = RemoteObservation.fromJson(json as Map<String, dynamic>);
        final id = remote.observation.id;
        // A change waiting here is settled by uploading it.
        if (await _isQueued(id)) continue;
        // Not worth fetching only to remove it again.
        if (editTime(remote.observation).isBefore(oldest) &&
            await _find(id) == null) {
          continue;
        }
        await _store(run, remote);
      }
      after = page['next'] as int;
      hasMore = page['hasMore'] as bool;
      run.check();
      // Only once the page is stored, so an interrupted one is fetched again.
      await _settings.saveSyncCursor(after);
    }
  }

  /// Keeps the server's version, with its photos.
  Future<void> _store(SyncRun run, RemoteObservation remote) async {
    final observation = remote.observation;
    final before = await _find(observation.id);
    final folder = await _photos.directory();

    for (final name in observation.photos) {
      final file = File('${folder.path}/$name');
      if (!remote.uploadedPhotos.contains(name) || await file.exists()) {
        continue;
      }
      run.check();
      try {
        final bytes = await _client.getFile(
          '/observations/${observation.id}/photos/$name',
        );
        run.check();
        final partial = File('${file.path}.part');
        await partial.writeAsBytes(bytes);
        await partial.rename(file.path);
      } on ApiFailure catch (failure) {
        if (failure.code != 'not_found') rethrow;
      }
    }

    run.check();
    await _database
        .into(_database.observations)
        .insertOnConflictUpdate(observation.toRow());
    for (final name in before?.photos ?? const <String>[]) {
      if (!observation.photos.contains(name)) await _photos.delete(name);
    }
  }

  /// Uploaded records older than the retention setting leave the phone. They
  /// stay on the server. Anything not uploaded is never touched.
  Future<void> _removeOld(SyncRun run, DateTime oldest) async {
    final query = _database.select(_database.observations)
      ..where((row) => row.status.equalsValue(ObservationStatus.synced));
    for (final row in await query.get()) {
      final observation = row.toModel();
      if (!editTime(observation).isBefore(oldest)) continue;
      if (await _isQueued(observation.id)) continue;
      run.check();
      await (_database.delete(
        _database.observations,
      )..where((r) => r.id.equals(observation.id))).go();
      for (final name in observation.photos) {
        await _photos.delete(name);
      }
    }
  }

  Future<Observation?> _find(String id) async {
    final query = _database.select(_database.observations)
      ..where((row) => row.id.equals(id));
    return (await query.getSingleOrNull())?.toModel();
  }

  Future<bool> _isQueued(String recordId) async {
    final query = _database.select(_database.syncItems)
      ..where((row) => row.recordId.equals(recordId));
    return (await query.get()).isNotEmpty;
  }

  Future<int> _removeItem(String id) => (_database.delete(
    _database.syncItems,
  )..where((row) => row.id.equals(id))).go();

  Future<void> _setItem(String id, SyncStatus status) async {
    await (_database.update(_database.syncItems)
          ..where((row) => row.id.equals(id)))
        .write(SyncItemsCompanion(status: Value(status)));
  }

  Future<void> _setStatus(String id, ObservationStatus status) async {
    await (_database.update(_database.observations)
          ..where((row) => row.id.equals(id)))
        .write(ObservationsCompanion(status: Value(status)));
  }
}
