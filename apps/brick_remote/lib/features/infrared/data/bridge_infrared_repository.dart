import 'dart:typed_data';

import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/data/device_failure_codes.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/features/infrared/data/infrared_codes.dart';
import 'package:brick_remote/features/infrared/data/infrared_control.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:brick_remote/features/infrared/domain/infrared_emitter.dart';
import 'package:brick_remote/features/infrared/domain/infrared_repository.dart';
import 'package:brick_remote/features/infrared/domain/number_code.dart';
import 'package:brick_remote/src/rust/api/engine.dart' as rust;

class BridgeInfraredRepository implements InfraredRepository {
  const new(this._engine, this._emitter, this._control);

  final Future<rust.RemoteEngine> Function() _engine;
  final InfraredEmitter _emitter;
  final InfraredControl _control;

  @override
  Future<bool> hasEmitter() async => await _emitter.ranges() != null;

  @override
  Future<Result<CodeSetImport, DeviceFailure>> import(Uint8List bytes) =>
      _run((engine) async {
        final ranges = await _emitter.ranges();
        return toImport(
          await engine.importCodeSet(
            bytes: bytes,
            emitter: ranges == null ? null : toRustRanges(ranges),
          ),
        );
      });

  @override
  Future<Result<NumberCodeCheck, DeviceFailure>> checkNumberCode(String text) =>
      _run((engine) async {
        final ranges = await _emitter.ranges();
        return toNumberCodeCheck(
          await engine.parseNumberCode(
            text: text,
            emitter: ranges == null ? null : toRustRanges(ranges),
          ),
        );
      });

  @override
  Future<Result<CodeSetImport, DeviceFailure>> createCodeSet({
    required String name,
    required String source,
    required String licence,
    required List<EnteredCode> codes,
  }) => _run((engine) async {
    final ranges = await _emitter.ranges();
    return toImport(
      await engine.createCodeSet(
        name: name.trim(),
        deviceKind: 'other',
        source: source.trim(),
        licence: licence.trim(),
        codes: [
          for (final code in codes)
            rust.RemoteEnteredCode(key: code.key.id, text: code.text),
        ],
        emitter: ranges == null ? null : toRustRanges(ranges),
      ),
    );
  });

  @override
  Future<Result<List<CodeCandidate>, DeviceFailure>> candidates(
    DeviceKind kind,
  ) => _run((engine) async {
    final ranges = await _emitter.ranges();
    final found = await engine.listCodeCandidates(
      deviceKind: kind.id,
      emitter: ranges == null ? null : toRustRanges(ranges),
    );
    return [
      for (final candidate in found)
        if (RemoteKey.fromId(candidate.testKey) case final key?)
          CodeCandidate(
            codeSet: toCodeSet(candidate.codeSet),
            testKey: key,
            verified: candidate.verified,
          ),
    ];
  });

  @override
  Future<Result<void, DeviceFailure>> testPress(
    String codeSetId,
    RemoteKey key,
  ) => _run((engine) => _control.press(engine, codeSetId, key));

  @override
  Future<Result<SavedDevice, DeviceFailure>> addDevice({
    required String name,
    required String codeSetId,
  }) => _run((engine) async {
    final device = await engine.addInfraredDevice(
      name: name.trim(),
      codeSetId: codeSetId,
    );
    return SavedDevice(id: device.id, name: device.name, infrared: true);
  });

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
