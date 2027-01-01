import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/data/services/network.dart';
import 'package:field_sync/shared/data/sync/sync_engine.dart';

part 'sync_providers.g.dart';

@Riverpod(keepAlive: true)
Network network(Ref ref) => DeviceNetwork();

/// Separate from the controller so that signing out can stop a sync without
/// depending on it, which would be a circle.
@Riverpod(keepAlive: true)
SyncRuns syncRuns(Ref ref) => SyncRuns();
