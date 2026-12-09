import 'package:brick_remote/app/engine_providers.dart';
import 'package:brick_remote/features/compatibility/data/bridge_compatibility_repository.dart';
import 'package:brick_remote/features/compatibility/domain/compatibility_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'compatibility_providers.g.dart';

@Riverpod(keepAlive: true)
CompatibilityRepository compatibilityRepository(Ref ref) =>
    BridgeCompatibilityRepository(() => ref.read(remoteEngineProvider.future));
