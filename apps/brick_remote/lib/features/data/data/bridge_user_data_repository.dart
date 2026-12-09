import 'dart:typed_data';

import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/data/domain/user_data.dart';
import 'package:brick_remote/features/devices/data/device_failure_codes.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/src/rust/api/engine.dart' as rust;

class BridgeUserDataRepository implements UserDataRepository {
  new(this._engine);

  final Future<rust.RemoteEngine> Function() _engine;

  @override
  Future<Result<Uint8List, DeviceFailure>> export() =>
      _run((engine) => engine.exportData());

  @override
  Future<Result<DataImportOutcome, DeviceFailure>> import(Uint8List bytes) =>
      _run(
        (engine) async => switch (await engine.importData(bytes: bytes)) {
          rust.RemoteDataImport_Imported(
            :final devicesAdded,
            :final devicesSkipped,
            :final codeSetsAdded,
          ) =>
            DataImported(
              devicesAdded: devicesAdded,
              devicesSkipped: devicesSkipped,
              codeSetsAdded: codeSetsAdded,
            ),
          rust.RemoteDataImport_TooLarge() => const DataFileTooLarge(),
          rust.RemoteDataImport_NotReadable() => const DataFileNotReadable(),
          rust.RemoteDataImport_NewerVersion(:final version, :final writer) =>
            DataFileNewer(version: version.toInt(), writer: writer),
          rust.RemoteDataImport_Invalid(:final field) => DataFileInvalid(field),
        },
      );

  Future<Result<T, DeviceFailure>> _run<T>(
    Future<T> Function(rust.RemoteEngine engine) work,
  ) async {
    try {
      return Ok(await work(await _engine()));
    } on rust.RemoteFailure catch (failure) {
      return Err(toDeviceFailure(failure.code));
    }
  }
}
