import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';

final class IrCode {
  const new({required this.key, this.unsendable});

  final RemoteKey key;
  final DeviceFailureKind? unsendable;

  bool get sendable => unsendable == null;
}

final class CodeSet {
  const new({
    required this.id,
    required this.name,
    required this.source,
    required this.licence,
    required this.codes,
  });

  final String id;
  final String name;
  final String source;
  final String licence;
  final List<IrCode> codes;

  List<IrCode> get sendable => [
    for (final code in codes)
      if (code.sendable) code,
  ];
}

enum DeviceKind {
  tv('tv'),
  projector('projector'),
  sound('sound'),
  setTop('set-top'),
  mediaPlayer('media-player');

  new(this.id);

  final String id;
}

final class CodeCandidate {
  const new({
    required this.codeSet,
    required this.testKey,
    required this.verified,
  });

  final CodeSet codeSet;
  final RemoteKey testKey;
  final bool verified;
}

sealed class CodeSetImport {
  const new();
}

final class CodeSetImported extends CodeSetImport {
  const new(this.codeSet, {this.alreadyPresent = false});

  final CodeSet codeSet;
  final bool alreadyPresent;
}

final class CodeSetTooLarge extends CodeSetImport {
  const new();
}

final class CodeSetNotReadable extends CodeSetImport {
  const new();
}

final class CodeSetNewer extends CodeSetImport {
  const new(this.version);

  final int version;
}

final class CodeSetInvalid extends CodeSetImport {
  const new({required this.field, this.code});

  final int? code;
  final String field;
}
