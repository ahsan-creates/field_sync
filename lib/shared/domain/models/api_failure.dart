/// Why a request to the server did not succeed.
class ApiFailure implements Exception {
  const ApiFailure(this.code);

  /// The server's `code`, or [unreachable] or [notConfigured].
  final String code;

  static const String unreachable = 'unreachable';
  static const String notConfigured = 'not_configured';
  static const String invalidSession = 'invalid_session';

  @override
  String toString() => 'ApiFailure($code)';
}
