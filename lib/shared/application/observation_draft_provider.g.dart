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

String _$observationDraftHash() => r'68306158854664202189aa56ea863d6592219f4d';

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
