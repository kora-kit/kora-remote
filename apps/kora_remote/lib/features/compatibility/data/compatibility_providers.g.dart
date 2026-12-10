// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'compatibility_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(compatibilityRepository)
final compatibilityRepositoryProvider = CompatibilityRepositoryProvider._();

final class CompatibilityRepositoryProvider
    extends
        $FunctionalProvider<
          CompatibilityRepository,
          CompatibilityRepository,
          CompatibilityRepository
        >
    with $Provider<CompatibilityRepository> {
  CompatibilityRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'compatibilityRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$compatibilityRepositoryHash();

  @$internal
  @override
  $ProviderElement<CompatibilityRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CompatibilityRepository create(Ref ref) {
    return compatibilityRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CompatibilityRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CompatibilityRepository>(value),
    );
  }
}

String _$compatibilityRepositoryHash() =>
    r'3709f760628dd1f222281b59bf932b267322b728';
