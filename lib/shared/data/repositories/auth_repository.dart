import 'package:field_sync/shared/data/services/api_client.dart';
import 'package:field_sync/shared/data/services/session_store.dart';
import 'package:field_sync/shared/domain/models/api_failure.dart';
import 'package:field_sync/shared/domain/models/user_session.dart';

/// A sign-in the server has accepted but the app has not yet kept.
class PendingSignIn {
  const PendingSignIn(this.user, this.tokens);

  final UserSession user;
  final Tokens tokens;
}

abstract class AuthRepository {
  /// Who is signed in, without asking the server.
  Future<UserSession?> current();

  /// Fires when the server rejects the stored session.
  Stream<void> get sessionExpired;

  Future<PendingSignIn> signIn(String email, String password);

  /// Sets a password using an invite code, then signs in.
  Future<PendingSignIn> acceptInvite(
    String email,
    String code,
    String password,
  );

  /// Stays signed in from now on.
  Future<void> keep(PendingSignIn signIn);

  /// Ends a session on the server that will not be kept.
  Future<void> discard(PendingSignIn signIn);

  /// Signs out. Works offline: the server is told if it can be reached.
  Future<void> signOut();
}

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._client, this._store);

  final ApiClient _client;
  final SessionStore _store;

  @override
  Future<UserSession?> current() async => (await _store.read())?.user;

  @override
  Stream<void> get sessionExpired => _client.sessionExpired;

  @override
  Future<PendingSignIn> signIn(String email, String password) =>
      _start('/auth/login', {'email': email, 'password': password});

  @override
  Future<PendingSignIn> acceptInvite(
    String email,
    String code,
    String password,
  ) => _start('/auth/accept-invite', {
    'email': email,
    'code': code,
    'password': password,
  });

  Future<PendingSignIn> _start(String path, Map<String, Object?> body) async {
    final tokens = Tokens.fromJson(
      (await _client.postPublic(path, body))! as Map<String, dynamic>,
    );
    _client.useAccessToken(tokens.accessToken);
    // Asked with the new token before anything is stored.
    final profile = await _profile(tokens);
    return PendingSignIn(profile, tokens);
  }

  Future<UserSession> _profile(Tokens tokens) async {
    final json = (await _client.get('/me'))! as Map<String, dynamic>;
    return UserSession(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      isAuthenticated: true,
    );
  }

  @override
  Future<void> keep(PendingSignIn signIn) async {
    await _store.write(
      StoredSession(
        user: signIn.user,
        refreshToken: signIn.tokens.refreshToken,
      ),
    );
    _client.useAccessToken(signIn.tokens.accessToken);
  }

  @override
  Future<void> discard(PendingSignIn signIn) async {
    _client.useAccessToken(signIn.tokens.accessToken);
    await _tellServer();
    _client.useAccessToken(null);
  }

  @override
  Future<void> signOut() async {
    await _tellServer();
    await _store.clear();
    _client.useAccessToken(null);
  }

  Future<void> _tellServer() async {
    try {
      await _client.post('/auth/logout');
    } on ApiFailure {
      // The session ends on its own if the server cannot be told.
    }
  }
}
