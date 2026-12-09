// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'remote_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RemoteController)
final remoteControllerProvider = RemoteControllerFamily._();

final class RemoteControllerProvider
    extends
        $AsyncNotifierProvider<
          RemoteController,
          Result<DeviceConnection, DeviceFailure>
        > {
  RemoteControllerProvider._({
    required RemoteControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'remoteControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$remoteControllerHash();

  @override
  String toString() {
    return r'remoteControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RemoteController create() => RemoteController();

  @override
  bool operator ==(Object other) {
    return other is RemoteControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$remoteControllerHash() => r'165ab2a24d0207ce5daf81ac2759dbc778fbc5e1';

final class RemoteControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          RemoteController,
          AsyncValue<Result<DeviceConnection, DeviceFailure>>,
          Result<DeviceConnection, DeviceFailure>,
          FutureOr<Result<DeviceConnection, DeviceFailure>>,
          String
        > {
  RemoteControllerFamily._()
    : super(
        retry: null,
        name: r'remoteControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  RemoteControllerProvider call(String deviceId) =>
      RemoteControllerProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'remoteControllerProvider';
}

abstract class _$RemoteController
    extends $AsyncNotifier<Result<DeviceConnection, DeviceFailure>> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  FutureOr<Result<DeviceConnection, DeviceFailure>> build(String deviceId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<Result<DeviceConnection, DeviceFailure>>,
              Result<DeviceConnection, DeviceFailure>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Result<DeviceConnection, DeviceFailure>>,
                Result<DeviceConnection, DeviceFailure>
              >,
              AsyncValue<Result<DeviceConnection, DeviceFailure>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
