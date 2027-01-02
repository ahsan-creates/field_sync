import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:field_sync/core/config/api_config.dart';
import 'package:field_sync/shared/data/local/app_database.dart';
import 'package:field_sync/shared/data/repositories/auth_repository.dart';
import 'package:field_sync/shared/data/repositories/draft_repository.dart';
import 'package:field_sync/shared/data/repositories/observation_repository.dart';
import 'package:field_sync/shared/data/repositories/project_repository.dart';
import 'package:field_sync/shared/data/repositories/settings_repository.dart';
import 'package:field_sync/shared/data/repositories/sync_repository.dart';
import 'package:field_sync/shared/data/services/api_client.dart';
import 'package:field_sync/shared/data/services/session_store.dart';

part 'repository_providers.g.dart';

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
}

@Riverpod(keepAlive: true)
SessionStore sessionStore(Ref ref) => SecureSessionStore();

@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) {
  final client = ApiClient(
    baseUrl: ApiConfig.baseUrl,
    store: ref.watch(sessionStoreProvider),
  );
  ref.onDispose(client.dispose);
  return client;
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return ApiAuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(sessionStoreProvider),
  );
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

@Riverpod(keepAlive: true)
DraftRepository draftRepository(Ref ref) {
  return DraftRepository(ref.watch(appDatabaseProvider));
}
