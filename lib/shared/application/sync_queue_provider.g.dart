// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_queue_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SyncQueue)
final syncQueueProvider = SyncQueueProvider._();

final class SyncQueueProvider
    extends $AsyncNotifierProvider<SyncQueue, List<SyncItem>> {
  SyncQueueProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncQueueProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncQueueHash();

  @$internal
  @override
  SyncQueue create() => SyncQueue();
}

String _$syncQueueHash() => r'4c720711371248450b330f33f6641e0b088967ea';

abstract class _$SyncQueue extends $AsyncNotifier<List<SyncItem>> {
  FutureOr<List<SyncItem>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<SyncItem>>, List<SyncItem>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<SyncItem>>, List<SyncItem>>,
              AsyncValue<List<SyncItem>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
