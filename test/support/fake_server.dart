import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:field_sync/shared/data/services/session_store.dart';

/// Answers like the FieldSync server, without a network.
class FakeServer implements HttpClientAdapter {
  bool offline = false;
  bool rejectsRefresh = false;

  /// Who the next sign-in is for.
  String userId = 'user-a';
  String password = 'correct horse battery';
  final List<String> requests = [];

  String? _accessToken;
  int _issued = 0;

  int count(String path) => requests.where((r) => r == path).length;

  /// As if 15 minutes had passed.
  void expireAccessToken() => _accessToken = null;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.path);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final body = options.data as Map<String, Object?>?;
    final signedIn =
        _accessToken != null &&
        options.headers['authorization'] == 'Bearer $_accessToken';

    switch (options.path) {
      case '/auth/login':
        return body?['password'] == password
            ? _tokens()
            : _error(401, 'invalid_credentials');
      case '/auth/accept-invite':
        return body?['code'] == 'GOOD-CODE'
            ? _tokens()
            : _error(401, 'invalid_invite');
      case '/auth/refresh':
        return rejectsRefresh ? _error(401, 'invalid_session') : _tokens();
    }
    if (!signedIn) return _error(401, 'invalid_session');
    return switch (options.path) {
      '/auth/logout' => ResponseBody.fromString('', 204),
      '/me' => _json(200, {
        'id': userId,
        'email': '$userId@example.org',
        'name': 'Jane Smith',
      }),
      '/projects' => _json(200, [
        {
          'id': 'server-project',
          'name': 'Canopy survey',
          'location': 'Manaus',
          'status': 'active',
        },
      ]),
      _ => _error(404, 'not_found'),
    };
  }

  ResponseBody _tokens() {
    _issued++;
    _accessToken = 'access-$_issued';
    return _json(200, {
      'accessToken': _accessToken,
      'refreshToken': 'refresh-$_issued',
    });
  }

  ResponseBody _error(int status, String code) =>
      _json(status, {'code': code, 'message': code});

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

class FakeSessionStore implements SessionStore {
  StoredSession? session;

  @override
  Future<StoredSession?> read() async => session;

  @override
  Future<void> write(StoredSession value) async => session = value;

  @override
  Future<void> clear() async => session = null;
}
