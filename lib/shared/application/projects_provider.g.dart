// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'projects_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The researcher's projects, as stored on this device.

@ProviderFor(Projects)
final projectsProvider = ProjectsProvider._();

/// The researcher's projects, as stored on this device.
final class ProjectsProvider
    extends $AsyncNotifierProvider<Projects, List<Project>> {
  /// The researcher's projects, as stored on this device.
  ProjectsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectsHash();

  @$internal
  @override
  Projects create() => Projects();
}

String _$projectsHash() => r'acaa1cd779731fe590c91410c9405f70bfdcbc7c';

/// The researcher's projects, as stored on this device.

abstract class _$Projects extends $AsyncNotifier<List<Project>> {
  FutureOr<List<Project>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Project>>, List<Project>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Project>>, List<Project>>,
              AsyncValue<List<Project>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// A project's name, or its ID if it is no longer on the device.

@ProviderFor(projectName)
final projectNameProvider = ProjectNameFamily._();

/// A project's name, or its ID if it is no longer on the device.

final class ProjectNameProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// A project's name, or its ID if it is no longer on the device.
  ProjectNameProvider._({
    required ProjectNameFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectNameProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectNameHash();

  @override
  String toString() {
    return r'projectNameProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    final argument = this.argument as String;
    return projectName(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectNameProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectNameHash() => r'a7273c61a752698e483af7b3306cba944d7d0c8c';

/// A project's name, or its ID if it is no longer on the device.

final class ProjectNameFamily extends $Family
    with $FunctionalFamilyOverride<String, String> {
  ProjectNameFamily._()
    : super(
        retry: null,
        name: r'projectNameProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A project's name, or its ID if it is no longer on the device.

  ProjectNameProvider call(String id) =>
      ProjectNameProvider._(argument: id, from: this);

  @override
  String toString() => r'projectNameProvider';
}
