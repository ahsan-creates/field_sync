import 'dart:async';

import 'package:field_sync/shared/data/services/location_service.dart';
import 'package:field_sync/shared/domain/models/location_fix.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';

class _FakeGeolocator extends GeolocatorPlatform {
  bool enabled = true;
  LocationPermission current = LocationPermission.denied;
  LocationPermission afterRequest = LocationPermission.whileInUse;
  bool timesOut = false;
  int requests = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => enabled;

  @override
  Future<LocationPermission> checkPermission() async => current;

  @override
  Future<LocationPermission> requestPermission() async {
    requests++;
    return afterRequest;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    if (timesOut) throw TimeoutException('no fix');
    return Position(
      latitude: 1.5,
      longitude: 2.5,
      accuracy: 8,
      timestamp: DateTime(2026),
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}

void main() {
  late _FakeGeolocator platform;
  final service = GeolocatorLocationService();

  setUp(() => GeolocatorPlatform.instance = platform = _FakeGeolocator());

  Matcher failsWith(LocationFailureReason reason) =>
      throwsA(isA<LocationFailure>().having((f) => f.reason, 'reason', reason));

  test('asks for permission, then returns the position', () async {
    final fix = await service.currentPosition();

    expect(platform.requests, 1);
    expect(fix, const LocationFix(latitude: 1.5, longitude: 2.5, accuracy: 8));
  });

  test('does not ask again once allowed', () async {
    platform.current = LocationPermission.always;

    await service.currentPosition();

    expect(platform.requests, 0);
  });

  test('reports why there is no position', () async {
    platform.enabled = false;
    await expectLater(
      service.currentPosition(),
      failsWith(LocationFailureReason.serviceDisabled),
    );

    platform
      ..enabled = true
      ..afterRequest = LocationPermission.denied;
    await expectLater(
      service.currentPosition(),
      failsWith(LocationFailureReason.permissionDenied),
    );

    platform.current = LocationPermission.deniedForever;
    await expectLater(
      service.currentPosition(),
      failsWith(LocationFailureReason.permissionDeniedForever),
    );

    platform
      ..current = LocationPermission.whileInUse
      ..timesOut = true;
    await expectLater(
      service.currentPosition(),
      failsWith(LocationFailureReason.unavailable),
    );
  });
}
