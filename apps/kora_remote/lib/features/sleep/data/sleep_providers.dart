import 'package:kora_remote/app/engine_providers.dart';
import 'package:kora_remote/features/sleep/data/bridge_sleep_timer_repository.dart';
import 'package:kora_remote/features/sleep/data/plugin_screen_awake.dart';
import 'package:kora_remote/features/sleep/domain/screen_awake.dart';
import 'package:kora_remote/features/sleep/domain/sleep_timer.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sleep_providers.g.dart';

@Riverpod(keepAlive: true)
SleepTimerRepository sleepTimerRepository(Ref ref) =>
    BridgeSleepTimerRepository(() => ref.read(remoteEngineProvider.future));

@Riverpod(keepAlive: true)
ScreenAwake screenAwake(Ref ref) => const PluginScreenAwake();
