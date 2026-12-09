import 'dart:async';

import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/infrared/data/infrared_codes.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:brick_remote/features/infrared/domain/infrared_emitter.dart';
import 'package:brick_remote/src/rust/api/engine.dart' as rust;

class InfraredControl {
  new(this._emitter);

  final InfraredEmitter _emitter;
  final Map<String, StreamSubscription<rust.RemoteIrFrame>> _holds = {};

  Future<List<rust.RemoteCarrierRange>> _ranges() async {
    final ranges = await _emitter.ranges();
    if (ranges == null) {
      throw const rust.RemoteFailure(code: 'remote.no_emitter', message: '');
    }
    return toRustRanges(ranges);
  }

  Future<CodeSet> show(rust.RemoteEngine engine, String codeSetId) async =>
      toCodeSet(
        await engine.showCodeSet(
          codeSetId: codeSetId,
          emitter: await _ranges(),
        ),
      );

  Future<void> press(
    rust.RemoteEngine engine,
    String codeSetId,
    RemoteKey key,
  ) async {
    final frame = await engine.encodeKey(
      codeSetId: codeSetId,
      key: key.id,
      emitter: await _ranges(),
    );
    if (!await _emitter.transmit(frame.carrierHz, frame.pattern)) {
      throw const rust.RemoteFailure(
        code: 'remote.transmit_failed',
        message: '',
      );
    }
  }

  Future<void> hold(
    rust.RemoteEngine engine,
    String codeSetId,
    RemoteKey key,
  ) async {
    final frames = engine.holdInfrared(
      codeSetId: codeSetId,
      key: key.id,
      emitter: await _ranges(),
    );
    await _holds.remove(codeSetId)?.cancel();
    _holds[codeSetId] = frames.listen(
      (frame) => unawaited(_emitter.transmit(frame.carrierHz, frame.pattern)),
    );
  }

  Future<void> release(rust.RemoteEngine engine, String codeSetId) async {
    await engine.releaseInfrared(codeSetId: codeSetId);
    await _holds.remove(codeSetId)?.cancel();
  }
}
