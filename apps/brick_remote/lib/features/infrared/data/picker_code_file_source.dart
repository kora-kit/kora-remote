import 'package:brick_remote/features/infrared/domain/code_file_source.dart';
import 'package:file_picker/file_picker.dart';

class PickerCodeFileSource implements CodeFileSource {
  const new();

  @override
  Future<PickedCodeFile> pick() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty) return const PickCancelled();
    final file = files.first.xFile;
    if (await file.length() > maxCodeFileBytes) return const PickTooLarge();
    return PickedBytes(await file.readAsBytes());
  }
}
