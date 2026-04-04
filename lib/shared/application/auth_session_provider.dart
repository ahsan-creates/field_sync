import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/domain/models/user_session.dart';
import 'package:field_sync/shared/application/repository_providers.dart';

part 'auth_session_provider.g.dart';

@riverpod
class AuthSession extends _$AuthSession {
  @override
  FutureOr<UserSession> build() async {
    final repository = ref.watch(authRepositoryProvider);
    return repository.getCurrentUser();
  }

  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(authRepositoryProvider);
      return repository.login(email, password);
    });
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(authRepositoryProvider);
      await repository.logout();
      return UserSession.anonymous();
    });
  }
}
