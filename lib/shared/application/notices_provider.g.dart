// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(notifier)
final notifierProvider = NotifierProvider._();

final class NotifierProvider
    extends $FunctionalProvider<Notifier, Notifier, Notifier>
    with $Provider<Notifier> {
  NotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notifierHash();

  @$internal
  @override
  $ProviderElement<Notifier> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Notifier create(Ref ref) {
    return notifier(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Notifier value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Notifier>(value),
    );
  }
}

String _$notifierHash() => r'a445a15be4efe10b7e96b417f1b85cdaf649ed06';

@ProviderFor(notices)
final noticesProvider = NoticesProvider._();

final class NoticesProvider
    extends $FunctionalProvider<Notices, Notices, Notices>
    with $Provider<Notices> {
  NoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesHash();

  @$internal
  @override
  $ProviderElement<Notices> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Notices create(Ref ref) {
    return notices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Notices value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Notices>(value),
    );
  }
}

String _$noticesHash() => r'd5cac460ece970db6063ccd7cb16257e88f1a369';
