import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/data/device_failure_codes.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/sleep/domain/sleep_timer.dart';
import 'package:brick_remote/src/rust/api/engine.dart' as rust;

DateTime _at(int ms) => DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

class BridgeSleepTimerRepository implements SleepTimerRepository {
  new(this._engine);

  final Future<rust.RemoteEngine> Function() _engine;

  @override
  Future<Result<SleepState, DeviceFailure>> show(String deviceId) => _run(
    (engine) async => switch (await engine.showSleepTimer(deviceId: deviceId)) {
      rust.RemoteSleep_None() => const SleepIdle(),
      rust.RemoteSleep_Running(:final endsAtMs, :final byApp) => SleepRunning(
        _at(endsAtMs),
        byApp: byApp,
      ),
      rust.RemoteSleep_Sent() => const SleepSent(),
      rust.RemoteSleep_AlreadyOff() => const SleepAlreadyOff(),
      rust.RemoteSleep_AppClosed() => const SleepAppClosed(),
      rust.RemoteSleep_Failed(:final code) => SleepFailed(
        toDeviceFailure(code),
      ),
    },
  );

  @override
  Future<Result<DateTime, DeviceFailure>> set(String deviceId, int minutes) =>
      _run(
        (engine) async => _at(
          await engine.setSleepTimer(deviceId: deviceId, minutes: minutes),
        ),
      );

  @override
  Future<Result<void, DeviceFailure>> cancel(String deviceId) =>
      _run((engine) => engine.cancelSleepTimer(deviceId: deviceId));

  @override
  Future<void> finish(String deviceId, SleepEnd end) async {
    await _run(
      (engine) => engine.finishSleepTimer(
        deviceId: deviceId,
        end: switch (end) {
          SleepEndSent() => const rust.RemoteSleepEnd.sent(),
          SleepEndFailed(:final failure) => rust.RemoteSleepEnd.failed(
            code: failureCode(failure),
          ),
          SleepEndLeft() => const rust.RemoteSleepEnd.left(),
        },
      ),
    );
  }

  @override
  Future<void> dismiss(String deviceId) async {
    await _run((engine) => engine.dismissSleepOutcome(deviceId: deviceId));
  }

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
