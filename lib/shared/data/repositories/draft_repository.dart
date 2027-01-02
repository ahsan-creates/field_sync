import 'dart:convert';

import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/domain/models/observation.dart';

/// The new observation being written, kept so that closing the app does not
/// lose it. Signing out removes it with the rest of the database.
class DraftRepository {
  DraftRepository(this._database);

  static const String _key = 'observation_draft';

  final AppDatabase _database;

  Future<Observation?> read() async {
    final query = _database.select(_database.preferences)
      ..where((row) => row.key.equals(_key));
    final value = (await query.getSingleOrNull())?.value;
    if (value == null) return null;
    return Observation.fromJson(jsonDecode(value) as Map<String, dynamic>);
  }

  Future<void> save(Observation draft) async {
    await _database
        .into(_database.preferences)
        .insertOnConflictUpdate(
          PreferencesCompanion.insert(
            key: _key,
            value: jsonEncode(draft.toJson()),
          ),
        );
  }

  Future<void> clear() async {
    await (_database.delete(
      _database.preferences,
    )..where((row) => row.key.equals(_key))).go();
  }
}
