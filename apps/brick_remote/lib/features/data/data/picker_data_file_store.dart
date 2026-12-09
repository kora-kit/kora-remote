import 'dart:typed_data';

import 'package:brick_remote/features/data/domain/user_data.dart';
import 'package:file_picker/file_picker.dart';

class PickerDataFileStore implements DataFileStore {
  const new();

  @override
  Future<bool> save(String fileName, Uint8List bytes) async =>
      await FilePicker.saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/json',
      ) !=
      null;

  @override
  Future<PickedDataFile> pick() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty) return const DataPickCancelled();
    final file = files.first.xFile;
    if (await file.length() > maxExportFileBytes) {
      return const DataPickTooLarge();
    }
    return DataPicked(await file.readAsBytes());
  }
}
