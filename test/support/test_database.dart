import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

/// A fresh database in memory, holding the sample data, closed after the test.
AppDatabase testDatabase() {
  // Each test opens its own, which drift would otherwise warn about.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final database = AppDatabase(NativeDatabase.memory());
  addTearDown(database.close);
  return database;
}
