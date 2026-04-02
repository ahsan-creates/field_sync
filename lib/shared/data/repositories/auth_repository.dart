import 'package:field_sync/shared/domain/models/user_session.dart';

abstract class AuthRepository {
  Future<UserSession> login(String email, String password);
  Future<void> logout();
  Future<UserSession> getCurrentUser();
}

class MockAuthRepository implements AuthRepository {
  @override
  Future<UserSession> login(String email, String password) async {
    // TODO: Replace with Amplify.Auth.signIn
    await Future.delayed(const Duration(seconds: 1));
    return UserSession(
      id: 'mock-user-123',
      email: email,
      name: 'Dr. Jane Smith',
      isAuthenticated: true,
    );
  }

  @override
  Future<void> logout() async {
    // TODO: Replace with Amplify.Auth.signOut
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<UserSession> getCurrentUser() async {
    // TODO: Replace with Amplify.Auth.getCurrentUser
    return UserSession.anonymous();
  }
}
