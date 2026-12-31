// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observation_draft_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ObservationDraft)
final observationDraftProvider = ObservationDraftProvider._();

final class ObservationDraftProvider
    extends $NotifierProvider<ObservationDraft, Observation?> {
  ObservationDraftProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'observationDraftProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$observationDraftHash();

  @$internal
  @override
  ObservationDraft create() => ObservationDraft();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Observation? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Observation?>(value),
    );
  }
}

String _$observationDraftHash() => r'804f3efc62e6dc7c2530965c3494ce2c6a0e1d4f';

abstract class _$ObservationDraft extends $Notifier<Observation?> {
  Observation? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Observation?, Observation?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Observation?, Observation?>,
              Observation?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
