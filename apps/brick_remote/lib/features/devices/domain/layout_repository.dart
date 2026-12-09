import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/key_layout.dart';

abstract interface class LayoutRepository {
  Future<Result<KeyLayout, DeviceFailure>> show(String deviceId);

  Future<Result<KeyLayout, DeviceFailure>> save(
    String deviceId,
    KeyLayout layout,
  );

  Future<Result<KeyLayout, DeviceFailure>> reset(String deviceId);
}
