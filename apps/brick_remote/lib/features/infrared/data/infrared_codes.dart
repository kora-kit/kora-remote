import 'package:brick_remote/features/devices/data/device_failure_codes.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:brick_remote/features/infrared/domain/infrared_emitter.dart';
import 'package:brick_remote/features/infrared/domain/number_code.dart';
import 'package:brick_remote/src/rust/api/engine.dart' as rust;

List<rust.RemoteCarrierRange> toRustRanges(List<CarrierRange> ranges) => [
  for (final range in ranges)
    rust.RemoteCarrierRange(minHz: range.minHz, maxHz: range.maxHz),
];

CodeSet toCodeSet(rust.RemoteCodeSet set) => CodeSet(
  id: set.id,
  name: set.name,
  source: set.source,
  licence: set.licence,
  codes: [
    for (final code in set.codes)
      if (RemoteKey.fromId(code.key) case final key?)
        IrCode(key: key, unsendable: _kind(code.unsendable)),
  ],
);

DeviceFailureKind? _kind(String? code) {
  if (code == null) return null;
  return switch (toDeviceFailure(code)) {
    DeviceKnownFailure(:final kind) => kind,
    DeviceUnexpected() => DeviceFailureKind.unsupportedProtocol,
  };
}

CodeSetImport toImport(rust.RemoteImport outcome) => switch (outcome) {
  rust.RemoteImport_Imported(:final codeSet) => CodeSetImported(
    toCodeSet(codeSet),
  ),
  rust.RemoteImport_AlreadyPresent(:final codeSet) => CodeSetImported(
    toCodeSet(codeSet),
    alreadyPresent: true,
  ),
  rust.RemoteImport_TooLarge() => const CodeSetTooLarge(),
  rust.RemoteImport_NotReadable() => const CodeSetNotReadable(),
  rust.RemoteImport_NewerVersion(:final version) => CodeSetNewer(
    version.toInt(),
  ),
  rust.RemoteImport_Invalid(:final code, :final field) => CodeSetInvalid(
    code: code,
    field: field,
  ),
};

NumberCodeCheck toNumberCodeCheck(rust.RemoteNumberCode code) => switch (code) {
  rust.RemoteNumberCode_Parsed(:final carrierHz, :final unsendable) =>
    NumberCodeReady(carrierHz: carrierHz, unsendable: _kind(unsendable)),
  rust.RemoteNumberCode_Invalid(:final word) => NumberCodeInvalid(word),
  rust.RemoteNumberCode_Unsupported() => const NumberCodeUnsupported(),
};
