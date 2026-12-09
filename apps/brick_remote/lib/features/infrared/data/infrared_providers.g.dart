// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'infrared_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(infraredEmitter)
final infraredEmitterProvider = InfraredEmitterProvider._();

final class InfraredEmitterProvider
    extends
        $FunctionalProvider<InfraredEmitter, InfraredEmitter, InfraredEmitter>
    with $Provider<InfraredEmitter> {
  InfraredEmitterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'infraredEmitterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$infraredEmitterHash();

  @$internal
  @override
  $ProviderElement<InfraredEmitter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  InfraredEmitter create(Ref ref) {
    return infraredEmitter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InfraredEmitter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InfraredEmitter>(value),
    );
  }
}

String _$infraredEmitterHash() => r'1c89f244f732da2c2f880a2d8ba0c0daaa571255';

@ProviderFor(infraredControl)
final infraredControlProvider = InfraredControlProvider._();

final class InfraredControlProvider
    extends
        $FunctionalProvider<InfraredControl, InfraredControl, InfraredControl>
    with $Provider<InfraredControl> {
  InfraredControlProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'infraredControlProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$infraredControlHash();

  @$internal
  @override
  $ProviderElement<InfraredControl> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  InfraredControl create(Ref ref) {
    return infraredControl(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InfraredControl value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InfraredControl>(value),
    );
  }
}

String _$infraredControlHash() => r'737272b07dfef8bf34f24ff1030cf351236b0e5c';

@ProviderFor(codeFileSource)
final codeFileSourceProvider = CodeFileSourceProvider._();

final class CodeFileSourceProvider
    extends $FunctionalProvider<CodeFileSource, CodeFileSource, CodeFileSource>
    with $Provider<CodeFileSource> {
  CodeFileSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'codeFileSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$codeFileSourceHash();

  @$internal
  @override
  $ProviderElement<CodeFileSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CodeFileSource create(Ref ref) {
    return codeFileSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CodeFileSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CodeFileSource>(value),
    );
  }
}

String _$codeFileSourceHash() => r'ef36c1ea02d42da4cdabfedc48ffb48d5ffc52d2';

@ProviderFor(infraredRepository)
final infraredRepositoryProvider = InfraredRepositoryProvider._();

final class InfraredRepositoryProvider
    extends
        $FunctionalProvider<
          InfraredRepository,
          InfraredRepository,
          InfraredRepository
        >
    with $Provider<InfraredRepository> {
  InfraredRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'infraredRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$infraredRepositoryHash();

  @$internal
  @override
  $ProviderElement<InfraredRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  InfraredRepository create(Ref ref) {
    return infraredRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InfraredRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InfraredRepository>(value),
    );
  }
}

String _$infraredRepositoryHash() =>
    r'51b44928becde8f80b6ac25d81e1da9cd5aa9cdd';

@ProviderFor(hasInfraredEmitter)
final hasInfraredEmitterProvider = HasInfraredEmitterProvider._();

final class HasInfraredEmitterProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  HasInfraredEmitterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hasInfraredEmitterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hasInfraredEmitterHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return hasInfraredEmitter(ref);
  }
}

String _$hasInfraredEmitterHash() =>
    r'd941e5d37816df670cfc9d37c80f055b2a9df0bd';
