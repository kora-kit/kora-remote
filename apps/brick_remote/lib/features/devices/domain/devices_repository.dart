import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';

abstract interface class DevicesRepository {
  Future<Result<List<SavedDevice>, DeviceFailure>> list();

  Future<Result<SavedDevice, DeviceFailure>> add({
    required String address,
    required String name,
  });

  Future<Result<void, DeviceFailure>> remove(String id);

  Future<Result<DeviceConnection, DeviceFailure>> open(String id);

  Future<Result<void, DeviceFailure>> pair(String id, String secret);

  Future<Result<void, DeviceFailure>> forget(String id);

  Future<Result<void, DeviceFailure>> press(String id, RemoteKey key);
}
