import 'dart:async';

import 'package:brick_remote/app/foreground.dart';
import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/controls/presentation/outside_controls.dart';
import 'package:brick_remote/features/devices/data/devices_providers.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/listed_item.dart';
import 'package:brick_remote/features/devices/domain/local_network.dart';
import 'package:brick_remote/features/devices/domain/reconnect.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'remote_controller.g.dart';

typedef _Opened = Result<DeviceConnection, DeviceFailure>;

bool _lost(_Opened result) => switch (result) {
  Ok(value: ConnectionUnreachable()) => true,
  Err(
    failure: DeviceKnownFailure(
      kind: DeviceFailureKind.unreachable || DeviceFailureKind.timeout,
    ),
  ) =>
    true,
  _ => false,
};

@riverpod
class RemoteController extends _$RemoteController {
  bool _retrying = false;
  bool _retryOnReturn = false;

  @override
  Future<Result<DeviceConnection, DeviceFailure>> build(String deviceId) async {
    final repository = ref.watch(devicesRepositoryProvider);
    ref
      ..onDispose(() => repository.close(deviceId))
      ..listen(appForegroundProvider, (before, now) {
        if (now && before == false) _returned();
      });
    final opened = await _explain(await repository.open(deviceId));
    if (opened case Ok(value: final ConnectionReady ready)) {
      unawaited(ref.read(outsideControlsProvider).showDevice(deviceId, ready));
    }
    return opened;
  }

  Future<_Opened> _explain(_Opened result) async {
    if (_lost(result) &&
        await ref.read(localNetworkProvider).access() == NetworkAccess.denied) {
      return const Err(
        DeviceKnownFailure(DeviceFailureKind.localNetworkDenied),
      );
    }
    return result;
  }

  void _returned() {
    final current = state.value;
    if (_retryOnReturn || (current != null && _lost(current))) {
      unawaited(_retry());
    }
  }

  DeviceFailure? _dropped(DeviceFailure? failure) {
    final ready = switch (state.value) {
      Ok(value: ConnectionReady(infrared: false)) => true,
      _ => false,
    };
    if (ready && failure != null && _lost(Err(failure))) unawaited(_retry());
    return failure;
  }

  Future<void> _retry() async {
    if (_retrying) return;
    _retrying = true;
    _retryOnReturn = false;
    _Opened last = const Ok(ConnectionUnreachable());
    try {
      for (final delay in reconnectDelays) {
        state = const AsyncLoading();
        await Future<void>.delayed(delay);
        if (!ref.mounted) return;
        if (!ref.read(appForegroundProvider)) {
          _retryOnReturn = true;
          break;
        }
        last = await _explain(
          await ref.read(devicesRepositoryProvider).open(deviceId),
        );
        if (!ref.mounted) return;
        if (!_lost(last)) break;
      }
      state = AsyncData(last);
    } finally {
      _retrying = false;
    }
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
    return _dropped(
      _failure(await ref.read(devicesRepositoryProvider).press(deviceId, key)),
    );
  }

  Future<DeviceFailure?> hold(RemoteKey key) async {
    return _dropped(
      _failure(await ref.read(devicesRepositoryProvider).hold(deviceId, key)),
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
