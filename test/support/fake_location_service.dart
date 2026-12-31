import 'package:field_sync/shared/data/services/location_service.dart';
import 'package:field_sync/shared/domain/models/location_fix.dart';

/// Reports a fixed position, or [failure] while it is set.
class FakeLocationService implements LocationService {
  FakeLocationService({this.failure});

  LocationFailureReason? failure;
  LocationFailureReason? opened;
  int reads = 0;

  @override
  Future<LocationFix> currentPosition() async {
    reads++;
    final reason = failure;
    if (reason != null) throw LocationFailure(reason);
    return const LocationFix(
      latitude: -3.119,
      longitude: -60.0217,
      accuracy: 6.5,
    );
  }

  @override
  Future<void> openSettings(LocationFailureReason reason) async {
    opened = reason;
  }
}
