import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_session.freezed.dart';
part 'user_session.g.dart';

@freezed
abstract class UserSession with _$UserSession {
  const factory UserSession({
    required String id,
    required String email,
    required String name,
    String? avatarUrl,
    @Default(false) bool isAuthenticated,
  }) = _UserSession;

  factory UserSession.fromJson(Map<String, dynamic> json) =>
      _$UserSessionFromJson(json);

  factory UserSession.anonymous() => const UserSession(
    id: '',
    email: '',
    name: 'Guest Researcher',
    isAuthenticated: false,
  );
}
