import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/data/device_failure_codes.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/key_layout.dart';
import 'package:brick_remote/features/devices/domain/layout_repository.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/src/rust/api/engine.dart' as rust;

class BridgeLayoutRepository implements LayoutRepository {
  new(this._engine);

  final Future<rust.RemoteEngine> Function() _engine;

  @override
  Future<Result<KeyLayout, DeviceFailure>> show(String deviceId) =>
      _run((engine) => engine.showLayout(deviceId: deviceId));

  @override
  Future<Result<KeyLayout, DeviceFailure>> save(
    String deviceId,
    KeyLayout layout,
  ) => _run(
    (engine) => engine.saveLayout(
      deviceId: deviceId,
      layout: rust.RemoteLayout(
        base: layout.base.id,
        keys: [for (final key in layout.keys) key.id],
        hidden: [for (final key in layout.hidden) key.id],
      ),
    ),
  );

  @override
  Future<Result<KeyLayout, DeviceFailure>> reset(String deviceId) =>
      _run((engine) => engine.resetLayout(deviceId: deviceId));

  Future<Result<KeyLayout, DeviceFailure>> _run(
    Future<rust.RemoteLayout> Function(rust.RemoteEngine engine) work,
  ) async {
    try {
      final layout = await work(await _engine());
      return Ok(
        KeyLayout(
          base: LayoutBase.fromId(layout.base),
          keys: layout.keys.map(RemoteKey.fromId).nonNulls.toList(),
          hidden: layout.hidden.map(RemoteKey.fromId).nonNulls.toSet(),
        ),
      );
    } on rust.RemoteFailure catch (failure) {
      return Err(toDeviceFailure(failure.code));
    }
  }
}
