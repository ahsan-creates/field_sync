import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/data/services/location_service.dart';
import 'package:field_sync/shared/domain/models/location_fix.dart';

part 'location_provider.g.dart';

@Riverpod(keepAlive: true)
LocationService locationService(Ref ref) => GeolocatorLocationService();

/// Riverpod retries failures by default, which would prompt for permission
/// again and again. Only the user should retry.
Duration? _noRetry(int retryCount, Object error) => null;

/// The device position, read once per use. Invalidate to read it again.
@Riverpod(retry: _noRetry)
Future<LocationFix> currentLocation(Ref ref) =>
    ref.watch(locationServiceProvider).currentPosition();
