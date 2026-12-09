import 'dart:typed_data';

import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';

abstract interface class InfraredRepository {
  Future<bool> hasEmitter();

  Future<Result<CodeSetImport, DeviceFailure>> import(Uint8List bytes);

  Future<Result<void, DeviceFailure>> testPress(
    String codeSetId,
    RemoteKey key,
  );

  Future<Result<SavedDevice, DeviceFailure>> addDevice({
    required String name,
    required String codeSetId,
  });
}
