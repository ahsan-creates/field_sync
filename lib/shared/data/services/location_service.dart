import 'package:field_sync/shared/domain/models/location_fix.dart';
import 'package:geolocator/geolocator.dart';

abstract class LocationService {
  /// Asks for permission if needed. Throws [LocationFailure].
  Future<LocationFix> currentPosition();

  /// Opens the system screen where [reason] can be put right.
  Future<void> openSettings(LocationFailureReason reason);
}

class GeolocatorLocationService implements LocationService {
  /// A first fix without network help can take a while.
  static const Duration _timeLimit = Duration(seconds: 30);

  @override
  Future<LocationFix> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(LocationFailureReason.serviceDisabled);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationFailure(LocationFailureReason.permissionDenied);
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(
        LocationFailureReason.permissionDeniedForever,
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: _timeLimit,
        ),
      );
      return LocationFix(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
      );
    } on Exception {
      // Timed out, or the platform could not produce a position.
      throw const LocationFailure(LocationFailureReason.unavailable);
    }
  }

  @override
  Future<void> openSettings(LocationFailureReason reason) async {
    if (reason == LocationFailureReason.serviceDisabled) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}
