import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:field_sync/shared/data/local/schema_versions.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/domain/models/project.dart';
import 'package:field_sync/shared/domain/models/sync_item.dart';

part 'app_database.g.dart';

class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<Object?>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

@DataClassName('ProjectRow')
class Projects extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get location => text()();
  DateTimeColumn get lastSyncTime => dateTime()();
  TextColumn get status => textEnum<ProjectStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ObservationRow')
class Observations extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text()();
  TextColumn get title => text()();
  TextColumn get summary => text()();
  DateTimeColumn get timestamp => dateTime()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get status => textEnum<ObservationStatus>()();
  TextColumn get weather => text()();
  TextColumn get notes => text()();
  TextColumn get photos => text().map(const StringListConverter())();
  RealColumn get specimenHealth => real()();
  RealColumn get accuracy => real().nullable()();
  DateTimeColumn get editedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SyncItemRow')
class SyncItems extends Table {
  TextColumn get id => text()();
  TextColumn get recordId => text()();
  TextColumn get type => textEnum<SyncItemType>()();
  TextColumn get status => textEnum<SyncStatus>()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get retryCount => integer()();
  TextColumn get errorMessage => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Settings and other single values, so adding one needs no migration.
@DataClassName('PreferenceRow')
class Preferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [Projects, Observations, SyncItems, Preferences])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor, this.seed])
    : super(executor ?? driftDatabase(name: 'field_sync'));

  /// Fills a newly created database. Only tests use it.
  final Future<void> Function(AppDatabase database)? seed;

  /// Bump on every schema change, and add a step to [migration].
  @override
  int get schemaVersion => 3;

  /// Removes everything, including settings.
  Future<void> clear() {
    return transaction(() async {
      for (final table in allTables) {
        await delete(table).go();
      }
    });
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await seed?.call(this);
    },
    // Entries discarded by earlier versions were left looking as if they were
    // still waiting.
    beforeOpen: (_) async {
      await customUpdate(
        "UPDATE observations SET status = 'notUploaded' "
        "WHERE status IN ('pending', 'failed') "
        'AND id NOT IN (SELECT record_id FROM sync_items)',
        updates: {observations},
      );
    },
    onUpgrade: stepByStep(
      // Adds accuracy and lets an observation have no position. Rebuilding the
      // table keeps every row.
      from1To2: (migrator, schema) async {
        await migrator.alterTable(
          TableMigration(
            schema.observations,
            newColumns: [schema.observations.accuracy],
          ),
        );
      },
      from2To3: (migrator, schema) async {
        await migrator.addColumn(
          schema.observations,
          schema.observations.editedAt,
        );
      },
    ),
  );
}
