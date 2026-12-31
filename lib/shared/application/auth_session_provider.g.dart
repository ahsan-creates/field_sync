// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_session_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Who is signed in on this device, or null. `isAuthenticated` is false when
/// the server wants the password again; the app stays usable meanwhile.

@ProviderFor(AuthSession)
final authSessionProvider = AuthSessionProvider._();

/// Who is signed in on this device, or null. `isAuthenticated` is false when
/// the server wants the password again; the app stays usable meanwhile.
final class AuthSessionProvider
    extends $AsyncNotifierProvider<AuthSession, UserSession?> {
  /// Who is signed in on this device, or null. `isAuthenticated` is false when
  /// the server wants the password again; the app stays usable meanwhile.
  AuthSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authSessionHash();

  @$internal
  @override
  AuthSession create() => AuthSession();
}

String _$authSessionHash() => r'1d40be8fd75b99980d174314d5c135ce4739ba1d';

/// Who is signed in on this device, or null. `isAuthenticated` is false when
/// the server wants the password again; the app stays usable meanwhile.

abstract class _$AuthSession extends $AsyncNotifier<UserSession?> {
  FutureOr<UserSession?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<UserSession?>, UserSession?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<UserSession?>, UserSession?>,
              AsyncValue<UserSession?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
