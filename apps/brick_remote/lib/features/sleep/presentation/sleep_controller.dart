import 'dart:async';

import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/sleep/data/sleep_providers.dart';
import 'package:brick_remote/features/sleep/domain/sleep_timer.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sleep_controller.g.dart';

const Duration _afterEnd = Duration(seconds: 2);

@riverpod
class SleepController extends _$SleepController {
  Timer? _refresh;

  @override
  Future<SleepState> build(String deviceId) async {
    ref.onDispose(() => _refresh?.cancel());
    final result = await ref.read(sleepTimerRepositoryProvider).show(deviceId);
    final state = switch (result) {
      Ok(:final value) => value,
      Err() => const SleepIdle(),
    };
    _watch(state);
    return state;
  }

  void _watch(SleepState state) {
    _refresh?.cancel();
    if (state case SleepRunning(:final endsAt)) {
      final wait = endsAt.difference(DateTime.now().toUtc()) + _afterEnd;
      _refresh = Timer(wait.isNegative ? _afterEnd : wait, ref.invalidateSelf);
    }
  }

  Future<DeviceFailure?> start(int minutes) async {
    final result = await ref
        .read(sleepTimerRepositoryProvider)
        .set(deviceId, minutes);
    if (!ref.mounted) return null;
    switch (result) {
      case Ok(:final value):
        final running = SleepRunning(value);
        state = AsyncData(running);
        _watch(running);
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  Future<void> cancel() async {
    _refresh?.cancel();
    await ref.read(sleepTimerRepositoryProvider).cancel(deviceId);
    if (ref.mounted) state = const AsyncData(SleepIdle());
  }

  Future<void> dismiss() async {
    await ref.read(sleepTimerRepositoryProvider).dismiss(deviceId);
    if (ref.mounted) state = const AsyncData(SleepIdle());
  }
}
