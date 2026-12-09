import 'package:brick_remote/app/engine_providers.dart';
import 'package:brick_remote/features/sleep/data/bridge_sleep_timer_repository.dart';
import 'package:brick_remote/features/sleep/domain/sleep_timer.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sleep_providers.g.dart';

@Riverpod(keepAlive: true)
SleepTimerRepository sleepTimerRepository(Ref ref) =>
    BridgeSleepTimerRepository(() => ref.read(remoteEngineProvider.future));
