// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_project_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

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

String _$activeProjectHash() => r'59de4711a773e23214f66513a8b50bdc3db88da7';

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
