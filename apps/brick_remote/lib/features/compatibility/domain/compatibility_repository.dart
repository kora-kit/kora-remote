import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/compatibility/domain/compatibility.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';

abstract interface class CompatibilityRepository {
  Future<Result<List<DeviceFamily>, DeviceFailure>> families();

  Future<Result<Compatibility, DeviceFailure>> check(
    String family, {
    required bool hasEmitter,
  });
}
