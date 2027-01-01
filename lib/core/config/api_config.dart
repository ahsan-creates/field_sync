import 'package:flutter/foundation.dart';

/// Where the server is. Set it when building:
/// `flutter run --dart-define=API_URL=http://192.168.1.20:3000`
abstract final class ApiConfig {
  static const String _defined = String.fromEnvironment('API_URL');

  /// Empty when a release build was given no address, or an unencrypted one.
  static String get baseUrl {
    if (kReleaseMode) {
      return _defined.startsWith('https://') ? _defined : '';
    }
    if (_defined.isNotEmpty) return _defined;
    // The development server on this computer, as the emulators see it.
    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:3000'
        : 'http://localhost:3000';
  }
}
