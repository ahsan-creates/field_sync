// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observations_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// All observations, newest first.
// Kept alive so that a submission can finish after the form is closed.

@ProviderFor(Observations)
final observationsProvider = ObservationsProvider._();

/// All observations, newest first.
// Kept alive so that a submission can finish after the form is closed.
final class ObservationsProvider
    extends $AsyncNotifierProvider<Observations, List<Observation>> {
  /// All observations, newest first.
  // Kept alive so that a submission can finish after the form is closed.
  ObservationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'observationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$observationsHash();

  @$internal
  @override
  Observations create() => Observations();
}

String _$observationsHash() => r'd79375a2c2a8019eb7d04372c7c005840ac81723';

/// All observations, newest first.
// Kept alive so that a submission can finish after the form is closed.

abstract class _$Observations extends $AsyncNotifier<List<Observation>> {
  FutureOr<List<Observation>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<Observation>>, List<Observation>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Observation>>, List<Observation>>,
              AsyncValue<List<Observation>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
