import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/data/devices_providers.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'remote_controller.g.dart';

@riverpod
class RemoteController extends _$RemoteController {
  @override
  Future<Result<DeviceConnection, DeviceFailure>> build(String deviceId) {
    return ref.watch(devicesRepositoryProvider).open(deviceId);
  }

  Future<DeviceFailure?> pair(String secret) async {
    final failure = _failure(
      await ref.read(devicesRepositoryProvider).pair(deviceId, secret),
    );
    if (failure == null) await reconnect();
    return failure;
  }

  Future<void> forget() async {
    await ref.read(devicesRepositoryProvider).forget(deviceId);
    await reconnect();
  }

  Future<DeviceFailure?> press(RemoteKey key) async {
    return _failure(
      await ref.read(devicesRepositoryProvider).press(deviceId, key),
    );
  }

  Future<void> reconnect() async {
    ref.invalidateSelf();
    await future;
  }

  static DeviceFailure? _failure<T>(Result<T, DeviceFailure> result) =>
      switch (result) {
        Ok() => null,
        Err(:final failure) => failure,
      };
}
