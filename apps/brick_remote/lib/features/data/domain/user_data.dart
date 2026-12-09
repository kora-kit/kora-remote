import 'dart:typed_data';

import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';

const int maxExportFileBytes = 8 * 1024 * 1024;
const String exportFileName = 'brick-remote-export.json';

sealed class DataImportOutcome {
  const new();
}

final class DataImported extends DataImportOutcome {
  const new({
    required this.devicesAdded,
    required this.devicesSkipped,
    required this.codeSetsAdded,
  });

  final int devicesAdded;
  final int devicesSkipped;
  final int codeSetsAdded;
}

final class DataFileTooLarge extends DataImportOutcome {
  const new();
}

final class DataFileNotReadable extends DataImportOutcome {
  const new();
}

final class DataFileNewer extends DataImportOutcome {
  const new({required this.version, required this.writer});

  final int version;
  final String writer;
}

final class DataFileInvalid extends DataImportOutcome {
  const new(this.field);

  final String field;
}

abstract interface class UserDataRepository {
  Future<Result<Uint8List, DeviceFailure>> export();

  Future<Result<DataImportOutcome, DeviceFailure>> import(Uint8List bytes);
}

sealed class PickedDataFile {
  const new();
}

final class DataPickCancelled extends PickedDataFile {
  const new();
}

final class DataPickTooLarge extends PickedDataFile {
  const new();
}

final class DataPicked extends PickedDataFile {
  const new(this.bytes);

  final Uint8List bytes;
}

abstract interface class DataFileStore {
  Future<bool> save(String fileName, Uint8List bytes);

  Future<PickedDataFile> pick();
}
