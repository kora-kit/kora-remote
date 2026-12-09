import 'dart:typed_data';

import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:brick_remote/features/infrared/domain/number_code.dart';

abstract interface class InfraredRepository {
  Future<bool> hasEmitter();

  Future<Result<CodeSetImport, DeviceFailure>> import(Uint8List bytes);

  Future<Result<NumberCodeCheck, DeviceFailure>> checkNumberCode(String text);

  Future<Result<CodeSetImport, DeviceFailure>> createCodeSet({
    required String name,
    required String source,
    required String licence,
    required List<EnteredCode> codes,
  });

  Future<Result<List<CodeCandidate>, DeviceFailure>> candidates(
    DeviceKind kind,
  );

  Future<Result<void, DeviceFailure>> testPress(
    String codeSetId,
    RemoteKey key,
  );

  Future<Result<SavedDevice, DeviceFailure>> addDevice({
    required String name,
    required String codeSetId,
  });
}
