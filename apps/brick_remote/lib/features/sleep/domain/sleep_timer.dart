import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';

const int minSleepMinutes = 1;
const int maxSleepMinutes = 240;
const List<int> sleepPresets = [15, 30, 45, 60, 90];

sealed class SleepState {
  const new();
}

final class SleepIdle extends SleepState {
  const new();
}

final class SleepRunning extends SleepState {
  const new(this.endsAt, {this.byApp = false});

  final DateTime endsAt;
  final bool byApp;
}

final class SleepSent extends SleepState {
  const new();
}

final class SleepAlreadyOff extends SleepState {
  const new();
}

final class SleepAppClosed extends SleepState {
  const new();
}

final class SleepFailed extends SleepState {
  const new(this.failure);

  final DeviceFailure failure;
}

sealed class SleepEnd {
  const new();
}

final class SleepEndSent extends SleepEnd {
  const new();
}

final class SleepEndFailed extends SleepEnd {
  const new(this.failure);

  final DeviceFailure failure;
}

final class SleepEndLeft extends SleepEnd {
  const new();
}

abstract interface class SleepTimerRepository {
  Future<Result<SleepState, DeviceFailure>> show(String deviceId);

  Future<Result<DateTime, DeviceFailure>> set(String deviceId, int minutes);

  Future<Result<void, DeviceFailure>> cancel(String deviceId);

  Future<void> finish(String deviceId, SleepEnd end);

  Future<void> dismiss(String deviceId);
}
