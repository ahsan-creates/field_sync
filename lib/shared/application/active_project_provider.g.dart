// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_project_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The project the user picked, or null if they have not picked one.
// Kept apart from [ActiveProject] so that reloading projects cannot reset it.

@ProviderFor(SelectedProjectId)
final selectedProjectIdProvider = SelectedProjectIdProvider._();

/// The project the user picked, or null if they have not picked one.
// Kept apart from [ActiveProject] so that reloading projects cannot reset it.
final class SelectedProjectIdProvider
    extends $NotifierProvider<SelectedProjectId, String?> {
  /// The project the user picked, or null if they have not picked one.
  // Kept apart from [ActiveProject] so that reloading projects cannot reset it.
  SelectedProjectIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedProjectIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedProjectIdHash();

  @$internal
  @override
  SelectedProjectId create() => SelectedProjectId();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$selectedProjectIdHash() => r'280f9c2c39b1bb6cc48059f2ff0c55de43a86689';

/// The project the user picked, or null if they have not picked one.
// Kept apart from [ActiveProject] so that reloading projects cannot reset it.

abstract class _$SelectedProjectId extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ActiveProject)
final activeProjectProvider = ActiveProjectProvider._();

final class ActiveProjectProvider
    extends $AsyncNotifierProvider<ActiveProject, Project?> {
  ActiveProjectProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeProjectProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeProjectHash();

  @$internal
  @override
  ActiveProject create() => ActiveProject();
}

String _$activeProjectHash() => r'9e8ddd2df16550db78c679ffa4ef548644150be4';

abstract class _$ActiveProject extends $AsyncNotifier<Project?> {
  FutureOr<Project?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Project?>, Project?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Project?>, Project?>,
              AsyncValue<Project?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
