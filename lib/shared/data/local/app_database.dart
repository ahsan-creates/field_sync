import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:field_sync/shared/data/local/sample_data.dart';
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
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  TextColumn get status => textEnum<ObservationStatus>()();
  TextColumn get weather => text()();
  TextColumn get notes => text()();
  TextColumn get photos => text().map(const StringListConverter())();
  RealColumn get specimenHealth => real()();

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
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'field_sync'));

  /// Bump on every schema change, and add a step to [migration].
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await insertSampleData(this);
    },
  );
}
