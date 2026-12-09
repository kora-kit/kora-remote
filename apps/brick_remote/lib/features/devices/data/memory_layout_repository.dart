import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/key_layout.dart';
import 'package:brick_remote/features/devices/domain/layout_repository.dart';

class MemoryLayoutRepository implements LayoutRepository {
  final Map<String, KeyLayout> layouts = {};

  @override
  Future<Result<KeyLayout, DeviceFailure>> show(String deviceId) async =>
      Ok(layouts[deviceId] ?? const KeyLayout());

  @override
  Future<Result<KeyLayout, DeviceFailure>> save(
    String deviceId,
    KeyLayout layout,
  ) async => Ok(layouts[deviceId] = layout);

  @override
  Future<Result<KeyLayout, DeviceFailure>> reset(String deviceId) async {
    layouts.remove(deviceId);
    return const Ok(KeyLayout());
  }
}
