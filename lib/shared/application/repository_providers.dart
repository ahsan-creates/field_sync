import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/data/repositories/auth_repository.dart';
import 'package:field_sync/shared/data/repositories/observation_repository.dart';
import 'package:field_sync/shared/data/repositories/project_repository.dart';
import 'package:field_sync/shared/data/repositories/settings_repository.dart';
import 'package:field_sync/shared/data/repositories/sync_repository.dart';

part 'repository_providers.g.dart';

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
}

@riverpod
AuthRepository authRepository(Ref ref) {
  return MockAuthRepository();
}

@Riverpod(keepAlive: true)
ProjectRepository projectRepository(Ref ref) {
  return DriftProjectRepository(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
ObservationRepository observationRepository(Ref ref) {
  return DriftObservationRepository(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
SyncRepository syncRepository(Ref ref) {
  return DriftSyncRepository(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) {
  return DriftSettingsRepository(ref.watch(appDatabaseProvider));
}
