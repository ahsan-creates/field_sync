import 'dart:convert';

import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/domain/models/app_settings.dart';

abstract class SettingsRepository {
  Future<AppSettings> getSettings();
  Future<void> saveSettings(AppSettings settings);
  Future<String?> getSelectedProjectId();
  Future<void> saveSelectedProjectId(String id);

  /// Whose data is on this device. Null before anyone has signed in.
  Future<String?> getOwnerId();
  Future<void> saveOwnerId(String id);

  /// The last server change that has been downloaded.
  Future<int> getSyncCursor();
  Future<void> saveSyncCursor(int cursor);
}

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._database);

  static const String _settingsKey = 'settings';
  static const String _projectKey = 'selected_project_id';
  static const String _ownerKey = 'owner_user_id';
  static const String _cursorKey = 'sync_cursor';

  final AppDatabase _database;

  @override
  Future<AppSettings> getSettings() async {
    final value = await _read(_settingsKey);
    if (value == null) return const AppSettings();
    return AppSettings.fromJson(jsonDecode(value) as Map<String, dynamic>);
  }

  @override
  Future<void> saveSettings(AppSettings settings) =>
      _write(_settingsKey, jsonEncode(settings.toJson()));

  @override
  Future<String?> getSelectedProjectId() => _read(_projectKey);

  @override
  Future<void> saveSelectedProjectId(String id) => _write(_projectKey, id);

  @override
  Future<String?> getOwnerId() => _read(_ownerKey);

  @override
  Future<void> saveOwnerId(String id) => _write(_ownerKey, id);

  @override
  Future<int> getSyncCursor() async =>
      int.tryParse(await _read(_cursorKey) ?? '') ?? 0;

  @override
  Future<void> saveSyncCursor(int cursor) => _write(_cursorKey, '$cursor');

  Future<String?> _read(String key) async {
    final query = _database.select(_database.preferences)
      ..where((row) => row.key.equals(key));
    return (await query.getSingleOrNull())?.value;
  }

  Future<void> _write(String key, String value) async {
    await _database
        .into(_database.preferences)
        .insertOnConflictUpdate(
          PreferencesCompanion.insert(key: key, value: value),
        );
  }
}
