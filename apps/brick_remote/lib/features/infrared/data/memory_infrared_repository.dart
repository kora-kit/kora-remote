import 'dart:typed_data';

import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:brick_remote/features/infrared/domain/infrared_repository.dart';

class MemoryInfraredRepository implements InfraredRepository {
  new(this.devices);

  final MemoryDevicesRepository devices;
  bool emitter = true;
  CodeSetImport outcome = const CodeSetNotReadable();
  final List<Uint8List> imported = [];
  final List<RemoteKey> tested = [];

  @override
  Future<bool> hasEmitter() async => emitter;

  @override
  Future<Result<CodeSetImport, DeviceFailure>> import(Uint8List bytes) async {
    if (!emitter) {
      return const Err(DeviceKnownFailure(DeviceFailureKind.noEmitter));
    }
    imported.add(bytes);
    return Ok(outcome);
  }

  @override
  Future<Result<void, DeviceFailure>> testPress(
    String codeSetId,
    RemoteKey key,
  ) async {
    tested.add(key);
    return const Ok(null);
  }

  @override
  Future<Result<SavedDevice, DeviceFailure>> addDevice({
    required String name,
    required String codeSetId,
  }) async {
    final device = SavedDevice(
      id: 'ir-${devices.devices.length}',
      name: name.trim(),
      infrared: true,
    );
    devices.devices.add(device);
    return Ok(device);
  }
}
