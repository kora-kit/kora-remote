import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/sleep/domain/sleep_timer.dart';

class MemorySleepTimerRepository implements SleepTimerRepository {
  new({DateTime? now}) : now = now ?? DateTime.utc(2026, 12, 9, 21);

  DateTime now;
  final Map<String, SleepState> states = {};
  final List<(String, int)> sets = [];
  final List<(String, SleepEnd)> finished = [];
  bool byApp = false;
  DeviceFailure? setFailure;

  @override
  Future<Result<SleepState, DeviceFailure>> show(String deviceId) async =>
      Ok(states[deviceId] ?? const SleepIdle());

  @override
  Future<Result<DateTime, DeviceFailure>> set(
    String deviceId,
    int minutes,
  ) async {
    final failure = setFailure;
    if (failure != null) return Err(failure);
    sets.add((deviceId, minutes));
    final endsAt = now.add(Duration(minutes: minutes));
    states[deviceId] = SleepRunning(endsAt, byApp: byApp);
    return Ok(endsAt);
  }

  @override
  Future<Result<void, DeviceFailure>> cancel(String deviceId) async {
    states.remove(deviceId);
    return const Ok(null);
  }

  @override
  Future<void> finish(String deviceId, SleepEnd end) async {
    if (states[deviceId] is! SleepRunning) return;
    finished.add((deviceId, end));
    states[deviceId] = switch (end) {
      SleepEndSent() => const SleepSent(),
      SleepEndFailed(:final failure) => SleepFailed(failure),
      SleepEndLeft() => const SleepAppClosed(),
    };
  }

  @override
  Future<void> dismiss(String deviceId) async => states.remove(deviceId);
}
