import 'package:freezed_annotation/freezed_annotation.dart';

part 'location_fix.freezed.dart';

/// A position reported by the device.
@freezed
abstract class LocationFix with _$LocationFix {
  const factory LocationFix({
    required double latitude,
    required double longitude,

    /// Radius in metres within which the true position is likely to be.
    required double accuracy,
  }) = _LocationFix;
}

enum LocationFailureReason {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  unavailable,
}

class LocationFailure implements Exception {
  const LocationFailure(this.reason);

  final LocationFailureReason reason;

  @override
  String toString() => 'LocationFailure(${reason.name})';
}
