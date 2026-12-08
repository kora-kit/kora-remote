// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(HomeController)
final homeControllerProvider = HomeControllerProvider._();

final class HomeControllerProvider
    extends
        $AsyncNotifierProvider<
          HomeController,
          Result<EngineStatus, HomeFailure>
        > {
  HomeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeControllerHash();

  @$internal
  @override
  HomeController create() => HomeController();
}

String _$homeControllerHash() => r'da8f01672d587546ee2d6deaad1e70cfe236d394';

abstract class _$HomeController
    extends $AsyncNotifier<Result<EngineStatus, HomeFailure>> {
  FutureOr<Result<EngineStatus, HomeFailure>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Result<EngineStatus, HomeFailure>>,
              Result<EngineStatus, HomeFailure>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Result<EngineStatus, HomeFailure>>,
                Result<EngineStatus, HomeFailure>
              >,
              AsyncValue<Result<EngineStatus, HomeFailure>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
