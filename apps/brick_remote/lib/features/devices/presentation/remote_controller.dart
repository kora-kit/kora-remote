import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/data/devices_providers.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/listed_item.dart';
import 'package:brick_remote/features/devices/domain/local_network.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'remote_controller.g.dart';

@riverpod
class RemoteController extends _$RemoteController {
  @override
  Future<Result<DeviceConnection, DeviceFailure>> build(String deviceId) async {
    final repository = ref.watch(devicesRepositoryProvider);
    ref.onDispose(() => repository.close(deviceId));
    final result = await repository.open(deviceId);
    final unreachable = switch (result) {
      Ok(value: ConnectionUnreachable()) => true,
      Err(failure: DeviceKnownFailure(kind: DeviceFailureKind.unreachable)) =>
        true,
      _ => false,
    };
    if (unreachable &&
        await ref.read(localNetworkProvider).access() == NetworkAccess.denied) {
      return const Err(
        DeviceKnownFailure(DeviceFailureKind.localNetworkDenied),
      );
    }
    return result;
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

  Future<DeviceFailure?> hold(RemoteKey key) async {
    return _failure(
      await ref.read(devicesRepositoryProvider).hold(deviceId, key),
    );
  }

  Future<void> release(RemoteKey key) async {
    await ref.read(devicesRepositoryProvider).release(deviceId, key);
  }

  Future<DeviceFailure?> sendText(String text) async {
    return _failure(
      await ref.read(devicesRepositoryProvider).sendText(deviceId, text),
    );
  }

  Future<Result<WakeOutcome, DeviceFailure>> wake() async {
    final result = await ref.read(devicesRepositoryProvider).wake(deviceId);
    if (result case Ok(value: WakeOutcome.ready)) await reconnect();
    return result;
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
