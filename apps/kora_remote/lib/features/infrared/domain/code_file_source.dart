import 'dart:typed_data';

const int maxCodeFileBytes = 1024 * 1024;

sealed class PickedCodeFile {
  const new();
}

final class PickCancelled extends PickedCodeFile {
  const new();
}

final class PickTooLarge extends PickedCodeFile {
  const new();
}

final class PickedBytes extends PickedCodeFile {
  const new(this.bytes);

  final Uint8List bytes;
}

abstract interface class CodeFileSource {
  Future<PickedCodeFile> pick();
}
