// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_session_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AuthSession)
final authSessionProvider = AuthSessionProvider._();

final class AuthSessionProvider
    extends $AsyncNotifierProvider<AuthSession, UserSession> {
  AuthSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authSessionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authSessionHash();

  @$internal
  @override
  AuthSession create() => AuthSession();
}

String _$authSessionHash() => r'cc6f7a057a828a4918219daf00d7fe58ff8a0b09';

abstract class _$AuthSession extends $AsyncNotifier<UserSession> {
  FutureOr<UserSession> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<UserSession>, UserSession>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<UserSession>, UserSession>,
              AsyncValue<UserSession>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
