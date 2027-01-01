// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(network)
final networkProvider = NetworkProvider._();

final class NetworkProvider
    extends $FunctionalProvider<Network, Network, Network>
    with $Provider<Network> {
  NetworkProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'networkProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$networkHash();

  @$internal
  @override
  $ProviderElement<Network> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Network create(Ref ref) {
    return network(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Network value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Network>(value),
    );
  }
}

String _$networkHash() => r'57a0cd9c3b3e86bb7cac94c7bb9ed8831b9c3d99';

/// Separate from the controller so that signing out can stop a sync without
/// depending on it, which would be a circle.

@ProviderFor(syncRuns)
final syncRunsProvider = SyncRunsProvider._();

/// Separate from the controller so that signing out can stop a sync without
/// depending on it, which would be a circle.

final class SyncRunsProvider
    extends $FunctionalProvider<SyncRuns, SyncRuns, SyncRuns>
    with $Provider<SyncRuns> {
  /// Separate from the controller so that signing out can stop a sync without
  /// depending on it, which would be a circle.
  SyncRunsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncRunsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncRunsHash();

  @$internal
  @override
  $ProviderElement<SyncRuns> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncRuns create(Ref ref) {
    return syncRuns(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncRuns value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncRuns>(value),
    );
  }
}

String _$syncRunsHash() => r'13c9cf3688efc0adae6416d0ee0868b7f812d9b1';
