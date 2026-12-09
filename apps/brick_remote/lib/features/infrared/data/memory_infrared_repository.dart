import 'dart:typed_data';

import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:brick_remote/features/infrared/domain/infrared_repository.dart';
import 'package:brick_remote/features/infrared/domain/number_code.dart';

class MemoryInfraredRepository implements InfraredRepository {
  new(this.devices);

  final MemoryDevicesRepository devices;
  bool emitter = true;
  CodeSetImport outcome = const CodeSetNotReadable();
  final List<Uint8List> imported = [];
  final List<RemoteKey> tested = [];
  final Map<String, NumberCodeCheck> checks = {};
  final List<List<EnteredCode>> created = [];
  Map<DeviceKind, List<CodeCandidate>> bundled = const {};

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
  Future<Result<NumberCodeCheck, DeviceFailure>> checkNumberCode(
    String text,
  ) async {
    if (!emitter) {
      return const Err(DeviceKnownFailure(DeviceFailureKind.noEmitter));
    }
    return Ok(checks[text.trim()] ?? const NumberCodeReady(carrierHz: 38000));
  }

  @override
  Future<Result<CodeSetImport, DeviceFailure>> createCodeSet({
    required String name,
    required String source,
    required String licence,
    required List<EnteredCode> codes,
  }) async {
    created.add(codes);
    return Ok(
      CodeSetImported(
        CodeSet(
          id: 'entered-${created.length}',
          name: name.trim(),
          source: source.trim().isEmpty ? 'entered by the user' : source,
          licence: licence,
          codes: [
            for (final code in codes)
              IrCode(key: code.key, unsendable: code.unsendable),
          ],
        ),
      ),
    );
  }

  @override
  Future<Result<List<CodeCandidate>, DeviceFailure>> candidates(
    DeviceKind kind,
  ) async {
    if (!emitter) {
      return const Err(DeviceKnownFailure(DeviceFailureKind.noEmitter));
    }
    final found = bundled[kind] ?? const [];
    if (found.isEmpty) {
      return const Err(DeviceKnownFailure(DeviceFailureKind.noBundledSets));
    }
    return Ok(found);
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
