// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'controls_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(controlSurface)
final controlSurfaceProvider = ControlSurfaceProvider._();

final class ControlSurfaceProvider
    extends $FunctionalProvider<ControlSurface, ControlSurface, ControlSurface>
    with $Provider<ControlSurface> {
  ControlSurfaceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'controlSurfaceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$controlSurfaceHash();

  @$internal
  @override
  $ProviderElement<ControlSurface> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ControlSurface create(Ref ref) {
    return controlSurface(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ControlSurface value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ControlSurface>(value),
    );
  }
}

String _$controlSurfaceHash() => r'fbd8a387df414190ed91b10882f7e875032c970e';
