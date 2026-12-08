import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/devices_repository.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';

class MemoryDevicesRepository implements DevicesRepository {
  new({
    this.secret = '4321',
    this.keys = const {RemoteKey.volumeUp, RemoteKey.select, RemoteKey.up},
  });

  final String secret;
  final Set<RemoteKey> keys;
  final List<SavedDevice> devices = [];
  final Set<String> paired = {};
  final List<(String, RemoteKey)> pressed = [];
  DeviceFailure? failure;
  DeviceConnection? connection;
  int _next = 0;

  @override
  Future<Result<List<SavedDevice>, DeviceFailure>> list() async =>
      _or(() => [...devices]..sort((a, b) => a.name.compareTo(b.name)));

  @override
  Future<Result<SavedDevice, DeviceFailure>> add({
    required String address,
    required String name,
  }) async {
    if (!address.startsWith('192.168.')) {
      return const Err(DeviceKnownFailure(DeviceFailureKind.notLocalAddress));
    }
    return _or(() {
      final device = SavedDevice(
        id: 'device-${_next++}',
        name: name.trim().isEmpty ? 'TV' : name.trim(),
        address: address,
      );
      devices.add(device);
      return device;
    });
  }

  @override
  Future<Result<void, DeviceFailure>> remove(String id) async =>
      _or(() => devices.removeWhere((device) => device.id == id));

  @override
  Future<Result<DeviceConnection, DeviceFailure>> open(String id) async => _or(
    () =>
        connection ??
        (paired.contains(id)
            ? ConnectionReady(keys)
            : const ConnectionNeedsPairing()),
  );

  @override
  Future<Result<void, DeviceFailure>> pair(String id, String secret) async {
    if (secret != this.secret) {
      return const Err(DeviceKnownFailure(DeviceFailureKind.wrongSecret));
    }
    return _or(() => paired.add(id));
  }

  @override
  Future<Result<void, DeviceFailure>> forget(String id) async =>
      _or(() => paired.remove(id));

  @override
  Future<Result<void, DeviceFailure>> press(String id, RemoteKey key) async =>
      _or(() => pressed.add((id, key)));

  Result<T, DeviceFailure> _or<T>(T Function() work) {
    final failure = this.failure;
    return failure == null ? Ok(work()) : Err(failure);
  }
}
