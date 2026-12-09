import 'dart:convert';
import 'dart:typed_data';

import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/data/domain/user_data.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';

class MemoryUserDataRepository implements UserDataRepository {
  Uint8List exported = Uint8List.fromList(utf8.encode('{}'));
  DataImportOutcome outcome = const DataImported(
    devicesAdded: 1,
    devicesSkipped: 0,
    codeSetsAdded: 0,
  );
  final List<Uint8List> imported = [];

  @override
  Future<Result<Uint8List, DeviceFailure>> export() async => Ok(exported);

  @override
  Future<Result<DataImportOutcome, DeviceFailure>> import(
    Uint8List bytes,
  ) async {
    imported.add(bytes);
    return Ok(outcome);
  }
}

class MemoryDataFileStore implements DataFileStore {
  bool saves = true;
  PickedDataFile next = const DataPickCancelled();
  final List<(String, Uint8List)> saved = [];

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    if (saves) saved.add((fileName, bytes));
    return saves;
  }

  @override
  Future<PickedDataFile> pick() async => next;
}
