import 'dart:convert';

import 'package:field_sync/shared/domain/models/user_session.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// What is kept to stay signed in.
class StoredSession {
  const StoredSession({required this.user, required this.refreshToken});

  /// `isAuthenticated` is false once the server has rejected the session.
  final UserSession user;
  final String refreshToken;
}

abstract class SessionStore {
  Future<StoredSession?> read();
  Future<void> write(StoredSession session);
  Future<void> clear();
}

/// Keeps the session in the platform's encrypted storage.
class SecureSessionStore implements SessionStore {
  SecureSessionStore([this._storage = const FlutterSecureStorage()]);

  static const String _key = 'session';

  final FlutterSecureStorage _storage;

  @override
  Future<StoredSession?> read() async {
    try {
      final value = await _storage.read(key: _key);
      if (value == null) return null;
      final json = jsonDecode(value) as Map<String, dynamic>;
      return StoredSession(
        user: UserSession.fromJson(json['user'] as Map<String, dynamic>),
        refreshToken: json['refreshToken'] as String,
      );
    } on PlatformException {
      // Unreadable, for example after a restore onto another device.
      return null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(StoredSession session) => _storage.write(
    key: _key,
    value: jsonEncode({
      'user': session.user.toJson(),
      'refreshToken': session.refreshToken,
    }),
  );

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
