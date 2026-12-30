// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'location_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(locationService)
final locationServiceProvider = LocationServiceProvider._();

final class LocationServiceProvider
    extends
        $FunctionalProvider<LocationService, LocationService, LocationService>
    with $Provider<LocationService> {
  LocationServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'locationServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$locationServiceHash();

  @$internal
  @override
  $ProviderElement<LocationService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LocationService create(Ref ref) {
    return locationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocationService>(value),
    );
  }
}

String _$locationServiceHash() => r'f7fd0ffb4698d96772b6ac4b6d14a429632720b2';

/// The device position, read once per use. Invalidate to read it again.

@ProviderFor(currentLocation)
final currentLocationProvider = CurrentLocationProvider._();

/// The device position, read once per use. Invalidate to read it again.

final class CurrentLocationProvider
    extends
        $FunctionalProvider<
          AsyncValue<LocationFix>,
          LocationFix,
          FutureOr<LocationFix>
        >
    with $FutureModifier<LocationFix>, $FutureProvider<LocationFix> {
  /// The device position, read once per use. Invalidate to read it again.
  CurrentLocationProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'currentLocationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentLocationHash();

  @$internal
  @override
  $FutureProviderElement<LocationFix> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LocationFix> create(Ref ref) {
    return currentLocation(ref);
  }
}

String _$currentLocationHash() => r'0928d5b45b705cdbac38e9b855978c94d2c2b625';
