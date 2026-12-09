// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outside_controls.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(controlsText)
final controlsTextProvider = ControlsTextProvider._();

final class ControlsTextProvider
    extends
        $FunctionalProvider<
          AppLocalizations,
          AppLocalizations,
          AppLocalizations
        >
    with $Provider<AppLocalizations> {
  ControlsTextProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'controlsTextProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$controlsTextHash();

  @$internal
  @override
  $ProviderElement<AppLocalizations> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppLocalizations create(Ref ref) {
    return controlsText(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLocalizations value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLocalizations>(value),
    );
  }
}

String _$controlsTextHash() => r'9ebc896cc74ced1ce5137fd0b17413619de8ab22';

@ProviderFor(outsideControls)
final outsideControlsProvider = OutsideControlsProvider._();

final class OutsideControlsProvider
    extends
        $FunctionalProvider<OutsideControls, OutsideControls, OutsideControls>
    with $Provider<OutsideControls> {
  OutsideControlsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'outsideControlsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outsideControlsHash();

  @$internal
  @override
  $ProviderElement<OutsideControls> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OutsideControls create(Ref ref) {
    return outsideControls(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OutsideControls value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OutsideControls>(value),
    );
  }
}

String _$outsideControlsHash() => r'3227a7eafc8a79474292220973a92f93761acd3b';
