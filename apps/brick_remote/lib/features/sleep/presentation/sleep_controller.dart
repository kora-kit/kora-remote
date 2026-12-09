import 'dart:async';

import 'package:brick_remote/app/clock_provider.dart';
import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/data/devices_providers.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/sleep/data/sleep_providers.dart';
import 'package:brick_remote/features/sleep/domain/sleep_timer.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sleep_controller.g.dart';

const Duration _afterEnd = Duration(seconds: 2);
const Duration _tooLate = Duration(seconds: 30);

@riverpod
class SleepController extends _$SleepController {
  Timer? _refresh;
  bool _running = false;

  @override
  Future<SleepState> build(String deviceId) async {
    final repository = ref.read(sleepTimerRepositoryProvider);
    final awake = ref.read(screenAwakeProvider);
    ref.onDispose(() {
      _refresh?.cancel();
      if (_running) {
        unawaited(repository.finish(deviceId, const SleepEndLeft()));
        unawaited(awake.keep(awake: false));
      }
    });
    final result = await repository.show(deviceId);
    final state = switch (result) {
      Ok(:final value) => value,
      Err() => const SleepIdle(),
    };
    _watch(state);
    return state;
  }

  void _watch(SleepState state) {
    _refresh?.cancel();
    final running = state is SleepRunning;
    if (running != _running) {
      unawaited(ref.read(screenAwakeProvider).keep(awake: running));
    }
    _running = running;
    if (state case SleepRunning(:final endsAt, :final byApp)) {
      final now = ref.read(clockProvider)().toUtc();
      final wait = endsAt.difference(now) + (byApp ? Duration.zero : _afterEnd);
      final onTime = byApp ? _end : ref.invalidateSelf;
      _refresh = Timer(wait.isNegative ? Duration.zero : wait, onTime);
    }
  }

  Future<void> _end() async {
    final running = state.value;
    if (running is! SleepRunning) return;
    final repository = ref.read(sleepTimerRepositoryProvider);
    final now = ref.read(clockProvider)().toUtc();
    final SleepEnd end;
    if (now.isAfter(running.endsAt.add(_tooLate))) {
      end = const SleepEndLeft();
    } else {
      final pressed = await ref
          .read(devicesRepositoryProvider)
          .press(deviceId, RemoteKey.powerOff);
      end = switch (pressed) {
        Ok() => const SleepEndSent(),
        Err(:final failure) => SleepEndFailed(failure),
      };
    }
    await repository.finish(deviceId, end);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<DeviceFailure?> start(int minutes) async {
    final repository = ref.read(sleepTimerRepositoryProvider);
    final result = await repository.set(deviceId, minutes);
    if (!ref.mounted) return null;
    switch (result) {
      case Ok():
        final shown = await repository.show(deviceId);
        if (!ref.mounted) return null;
        final running = switch (shown) {
          Ok(:final value) => value,
          Err() => const SleepIdle(),
        };
        state = AsyncData(running);
        _watch(running);
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  Future<void> leave() async {
    if (!_running) return;
    _refresh?.cancel();
    await ref
        .read(sleepTimerRepositoryProvider)
        .finish(deviceId, const SleepEndLeft());
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> cancel() async {
    _refresh?.cancel();
    await ref.read(sleepTimerRepositoryProvider).cancel(deviceId);
    if (!ref.mounted) return;
    state = const AsyncData(SleepIdle());
    _watch(const SleepIdle());
  }

  Future<void> dismiss() async {
    await ref.read(sleepTimerRepositoryProvider).dismiss(deviceId);
    if (ref.mounted) state = const AsyncData(SleepIdle());
  }
}
