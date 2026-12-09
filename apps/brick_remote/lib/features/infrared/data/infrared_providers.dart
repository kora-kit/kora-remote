import 'package:brick_remote/app/engine_providers.dart';
import 'package:brick_remote/features/infrared/data/bridge_infrared_repository.dart';
import 'package:brick_remote/features/infrared/data/infrared_control.dart';
import 'package:brick_remote/features/infrared/data/picker_code_file_source.dart';
import 'package:brick_remote/features/infrared/data/platform_infrared_emitter.dart';
import 'package:brick_remote/features/infrared/domain/code_file_source.dart';
import 'package:brick_remote/features/infrared/domain/infrared_emitter.dart';
import 'package:brick_remote/features/infrared/domain/infrared_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'infrared_providers.g.dart';

@Riverpod(keepAlive: true)
InfraredEmitter infraredEmitter(Ref ref) => const PlatformInfraredEmitter();

@Riverpod(keepAlive: true)
InfraredControl infraredControl(Ref ref) =>
    InfraredControl(ref.watch(infraredEmitterProvider));

@Riverpod(keepAlive: true)
CodeFileSource codeFileSource(Ref ref) => const PickerCodeFileSource();

@Riverpod(keepAlive: true)
InfraredRepository infraredRepository(Ref ref) => BridgeInfraredRepository(
  () => ref.read(remoteEngineProvider.future),
  ref.watch(infraredEmitterProvider),
  ref.watch(infraredControlProvider),
);

@riverpod
Future<bool> hasInfraredEmitter(Ref ref) =>
    ref.watch(infraredRepositoryProvider).hasEmitter();
