import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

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

  /// A photo takes far longer than a few fields on a weak connection.
  static const Duration _fileTimeout = Duration(minutes: 2);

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

  Future<Object?> put(String path, Map<String, Object?> body) =>
      _authorized('PUT', path, body: body);

  Future<void> putFile(String path, Uint8List bytes, String contentType) =>
      _authorized('PUT', path, body: bytes, contentType: contentType);

  Future<Uint8List> getFile(String path) async =>
      (await _authorized('GET', path, responseType: ResponseType.bytes))!
          as Uint8List;

  Future<Object?> _authorized(
    String method,
    String path, {
    Object? body,
    String? contentType,
    ResponseType? responseType,
  }) async {
    Future<Object?> send() => _send(
      method,
      path,
      body: body,
      token: _accessToken,
      contentType: contentType,
      responseType: responseType,
    );

    if (_accessToken == null) await _refresh();
    final used = _accessToken;
    try {
      return await send();
    } on ApiFailure catch (failure) {
      if (failure.code != ApiFailure.invalidSession) rethrow;
      // Another request may have renewed the token meanwhile.
      if (_accessToken == used) {
        _accessToken = null;
        await _refresh();
      }
      return send();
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
    Object? body,
    String? token,
    String? contentType,
    ResponseType? responseType,
  }) async {
    if (_baseUrl.isEmpty) throw const ApiFailure(ApiFailure.notConfigured);
    try {
      final file = body is Uint8List ? body : null;
      final response = await _dio.request<Object?>(
        path,
        // A new stream each time, so that a request can be repeated.
        data: file == null ? body : Stream<List<int>>.value(file),
        options: Options(
          method: method,
          contentType: contentType,
          responseType: responseType,
          sendTimeout: file == null ? null : _fileTimeout,
          receiveTimeout: responseType == null ? null : _fileTimeout,
          headers: {
            if (token != null) 'authorization': 'Bearer $token',
            if (file != null) Headers.contentLengthHeader: file.length,
          },
        ),
      );
      return response.data;
    } on DioException catch (error) {
      var data = error.response?.data;
      // An error to a file request arrives as bytes too.
      if (data is List<int>) data = _decoded(data);
      final code = data is Map ? data['code'] : null;
      // Anything without a code did not come from the server's own handling.
      throw ApiFailure(code is String ? code : ApiFailure.unreachable);
    }
  }

  Object? _decoded(List<int> bytes) {
    try {
      return jsonDecode(utf8.decode(bytes));
    } on FormatException {
      return null;
    }
  }

  void dispose() {
    _expired.close();
    _dio.close();
  }
}
