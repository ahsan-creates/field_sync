import 'dart:async';

import 'package:dio/dio.dart';
import 'package:field_sync/shared/data/services/session_store.dart';
import 'package:field_sync/shared/domain/models/api_failure.dart';

class Tokens {
  const Tokens({required this.accessToken, required this.refreshToken});

  factory Tokens.fromJson(Map<String, dynamic> json) => Tokens(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
  );

  final String accessToken;
  final String refreshToken;
}

/// Talks to the FieldSync server, renewing the access token as needed.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this.store,
    HttpClientAdapter? adapter,
  }) : _baseUrl = baseUrl,
       _dio = Dio(
         BaseOptions(
           // Dio rejects a path on its own, and requests stop before using it.
           baseUrl: baseUrl.isEmpty ? '' : '$baseUrl/v1',
           connectTimeout: _timeout,
           sendTimeout: _timeout,
           receiveTimeout: _timeout,
         ),
       ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  static const Duration _timeout = Duration(seconds: 15);

  final String _baseUrl;
  final Dio _dio;
  final SessionStore store;

  String? _accessToken;
  Future<void>? _refreshing;
  final StreamController<void> _expired = StreamController.broadcast();

  /// Fires when the server no longer accepts the stored session.
  Stream<void> get sessionExpired => _expired.stream;

  void useAccessToken(String? token) => _accessToken = token;

  /// A request that needs no signed-in researcher.
  Future<Object?> postPublic(String path, Map<String, Object?> body) =>
      _send('POST', path, body: body);

  Future<Object?> get(String path) => _authorized('GET', path);

  Future<Object?> post(String path) => _authorized('POST', path);

  Future<Object?> _authorized(String method, String path) async {
    if (_accessToken == null) await _refresh();
    final used = _accessToken;
    try {
      return await _send(method, path, token: used);
    } on ApiFailure catch (failure) {
      if (failure.code != ApiFailure.invalidSession) rethrow;
      // Another request may have renewed the token meanwhile.
      if (_accessToken == used) {
        _accessToken = null;
        await _refresh();
      }
      return _send(method, path, token: _accessToken);
    }
  }

  /// Requests that arrive together share one refresh: a second one would use
  /// a token that has just been replaced.
  Future<void> _refresh() =>
      _refreshing ??= _renew().whenComplete(() => _refreshing = null);

  Future<void> _renew() async {
    final session = await store.read();
    if (session == null || !session.user.isAuthenticated) {
      throw const ApiFailure(ApiFailure.invalidSession);
    }
    try {
      final json = await _send(
        'POST',
        '/auth/refresh',
        body: {'refreshToken': session.refreshToken},
      );
      final tokens = Tokens.fromJson(json! as Map<String, dynamic>);
      // Signed out while waiting: the new tokens must not bring it back.
      if (await store.read() == null) {
        throw const ApiFailure(ApiFailure.invalidSession);
      }
      await store.write(
        StoredSession(user: session.user, refreshToken: tokens.refreshToken),
      );
      _accessToken = tokens.accessToken;
    } on ApiFailure catch (failure) {
      // Only the server can end a session. Being offline never does.
      if (failure.code == ApiFailure.invalidSession &&
          await store.read() != null) {
        await store.write(
          StoredSession(
            user: session.user.copyWith(isAuthenticated: false),
            refreshToken: session.refreshToken,
          ),
        );
        _expired.add(null);
      }
      rethrow;
    }
  }

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, Object?>? body,
    String? token,
  }) async {
    if (_baseUrl.isEmpty) throw const ApiFailure(ApiFailure.notConfigured);
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        options: Options(
          method: method,
          headers: {if (token != null) 'authorization': 'Bearer $token'},
        ),
      );
      return response.data;
    } on DioException catch (error) {
      final data = error.response?.data;
      final code = data is Map ? data['code'] : null;
      // Anything without a code did not come from the server's own handling.
      throw ApiFailure(code is String ? code : ApiFailure.unreachable);
    }
  }

  void dispose() {
    _expired.close();
    _dio.close();
  }
}
