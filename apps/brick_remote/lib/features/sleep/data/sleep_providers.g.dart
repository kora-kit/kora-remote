// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sleep_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sleepTimerRepository)
final sleepTimerRepositoryProvider = SleepTimerRepositoryProvider._();

final class SleepTimerRepositoryProvider
    extends
        $FunctionalProvider<
          SleepTimerRepository,
          SleepTimerRepository,
          SleepTimerRepository
        >
    with $Provider<SleepTimerRepository> {
  SleepTimerRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sleepTimerRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sleepTimerRepositoryHash();

  @$internal
  @override
  $ProviderElement<SleepTimerRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SleepTimerRepository create(Ref ref) {
    return sleepTimerRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SleepTimerRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SleepTimerRepository>(value),
    );
  }
}

String _$sleepTimerRepositoryHash() =>
    r'a0441830c31989daa59005d21609694ede97873b';

@ProviderFor(screenAwake)
final screenAwakeProvider = ScreenAwakeProvider._();

final class ScreenAwakeProvider
    extends $FunctionalProvider<ScreenAwake, ScreenAwake, ScreenAwake>
    with $Provider<ScreenAwake> {
  ScreenAwakeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'screenAwakeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$screenAwakeHash();

  @$internal
  @override
  $ProviderElement<ScreenAwake> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ScreenAwake create(Ref ref) {
    return screenAwake(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScreenAwake value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScreenAwake>(value),
    );
  }
}

String _$screenAwakeHash() => r'e976a11f427954091cb147d514d588bb0928c413';
