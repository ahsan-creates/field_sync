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

  /// Stored observations by ID, as sent, and the photo files received.
  final Map<String, Map<String, Object?>> observations = {};
  final Map<String, Uint8List> photos = {};

  /// Refuses any upload, with this code.
  String? rejectsUploads;

  int _changes = 0;

  /// Names of projects added since the first one.
  final List<String> addedProjects = [];

  /// An observation saved by another device.
  void put(String id, Map<String, Object?> body) =>
      observations[id] = {...body, 'id': id, 'change': ++_changes};

  Map<String, Object?> _view(Map<String, Object?> stored) => {
    ...stored,
    'uploadedPhotos': [
      for (final name in stored['photos']! as List)
        if (photos.containsKey('${stored['id']}/$name')) name,
    ],
  }..remove('change');

  ResponseBody? _sync(RequestOptions options, Uint8List? bytes) {
    final parts = options.path.split('?').first.split('/');
    if (parts[1] != 'observations') return null;

    // /observations
    if (parts.length == 2) {
      final after = int.parse(
        Uri.parse(options.path).queryParameters['after']!,
      );
      final changed =
          observations.values
              .where((o) => (o['change']! as int) > after)
              .toList()
            ..sort((a, b) => (a['change']! as int) - (b['change']! as int));
      return _json(200, {
        'observations': [for (final o in changed) _view(o)],
        'next': changed.isEmpty ? after : changed.last['change'],
        'hasMore': false,
      });
    }

    final id = parts[2];
    // /observations/{id}/photos/{name}
    if (parts.length == 5) {
      final key = '$id/${parts[4]}';
      if (options.method == 'PUT') {
        photos[key] = bytes!;
        return ResponseBody.fromString('', 204);
      }
      final data = photos[key];
      return data == null
          ? _error(404, 'not_found')
          : ResponseBody.fromBytes(data, 200);
    }

    final rejection = rejectsUploads;
    if (rejection != null) return _error(422, rejection);
    final body = options.data as Map<String, Object?>;
    final stored = observations[id];
    final applied =
        stored == null ||
        DateTime.parse(
          body['editedAt']! as String,
        ).isAfter(DateTime.parse(stored['editedAt']! as String));
    if (applied) put(id, body);
    return _json(200, {
      'applied': applied,
      'observation': _view(observations[id]!),
    });
  }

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
    final isFile = options.method == 'PUT' && options.path.contains('/photos/');
    final bytes = isFile && requestStream != null
        ? Uint8List.fromList(
            await requestStream.expand((chunk) => chunk).toList(),
          )
        : null;
    final data = options.data;
    final body = data is Map<String, Object?> ? data : null;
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
    final synced = _sync(options, bytes);
    if (synced != null) return synced;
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
        for (final name in addedProjects)
          {'id': name, 'name': name, 'location': 'Belem', 'status': 'active'},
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
