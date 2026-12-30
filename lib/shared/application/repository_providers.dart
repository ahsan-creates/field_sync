import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:field_sync/shared/data/repositories/auth_repository.dart';
import 'package:field_sync/shared/data/repositories/observation_repository.dart';
import 'package:field_sync/shared/data/repositories/project_repository.dart';
import 'package:field_sync/shared/data/repositories/sync_repository.dart';

part 'repository_providers.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) {
  return MockAuthRepository();
}

@riverpod
ProjectRepository projectRepository(Ref ref) {
  return MockProjectRepository();
}

// Kept alive: the mock holds saved observations in memory.
@Riverpod(keepAlive: true)
ObservationRepository observationRepository(Ref ref) {
  return MockObservationRepository();
}

// Kept alive: the mock holds the queue in memory.
@Riverpod(keepAlive: true)
SyncRepository syncRepository(Ref ref) {
  return MockSyncRepository();
}
