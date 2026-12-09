// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'devices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DevicesController)
final devicesControllerProvider = DevicesControllerProvider._();

final class DevicesControllerProvider
    extends
        $AsyncNotifierProvider<
          DevicesController,
          Result<List<SavedDevice>, DeviceFailure>
        > {
  DevicesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'devicesControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$devicesControllerHash();

  @$internal
  @override
  DevicesController create() => DevicesController();
}

String _$devicesControllerHash() => r'1bf5974d7e902ceac15fe626d767812e2eb40c31';

abstract class _$DevicesController
    extends $AsyncNotifier<Result<List<SavedDevice>, DeviceFailure>> {
  FutureOr<Result<List<SavedDevice>, DeviceFailure>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Result<List<SavedDevice>, DeviceFailure>>,
              Result<List<SavedDevice>, DeviceFailure>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Result<List<SavedDevice>, DeviceFailure>>,
                Result<List<SavedDevice>, DeviceFailure>
              >,
              AsyncValue<Result<List<SavedDevice>, DeviceFailure>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
