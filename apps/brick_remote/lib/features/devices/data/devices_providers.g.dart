// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'devices_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(devicesRepository)
final devicesRepositoryProvider = DevicesRepositoryProvider._();

final class DevicesRepositoryProvider
    extends
        $FunctionalProvider<
          DevicesRepository,
          DevicesRepository,
          DevicesRepository
        >
    with $Provider<DevicesRepository> {
  DevicesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'devicesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$devicesRepositoryHash();

  @$internal
  @override
  $ProviderElement<DevicesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DevicesRepository create(Ref ref) {
    return devicesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DevicesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DevicesRepository>(value),
    );
  }
}

String _$devicesRepositoryHash() => r'7cdc9686da359740d31c1d1a440310725e81cd55';

@ProviderFor(localNetwork)
final localNetworkProvider = LocalNetworkProvider._();

final class LocalNetworkProvider
    extends $FunctionalProvider<LocalNetwork, LocalNetwork, LocalNetwork>
    with $Provider<LocalNetwork> {
  LocalNetworkProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localNetworkProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localNetworkHash();

  @$internal
  @override
  $ProviderElement<LocalNetwork> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LocalNetwork create(Ref ref) {
    return localNetwork(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocalNetwork value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocalNetwork>(value),
    );
  }
}

String _$localNetworkHash() => r'c4d9133a01336d2efc4c1ec813b689b1f54ed4f8';

@ProviderFor(layoutRepository)
final layoutRepositoryProvider = LayoutRepositoryProvider._();

final class LayoutRepositoryProvider
    extends
        $FunctionalProvider<
          LayoutRepository,
          LayoutRepository,
          LayoutRepository
        >
    with $Provider<LayoutRepository> {
  LayoutRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'layoutRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$layoutRepositoryHash();

  @$internal
  @override
  $ProviderElement<LayoutRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LayoutRepository create(Ref ref) {
    return layoutRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LayoutRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LayoutRepository>(value),
    );
  }
}

String _$layoutRepositoryHash() => r'd12ae9becbd876504bec99bca2c71871519754e7';
