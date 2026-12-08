import 'package:brick_remote/app/engine_providers.dart';
import 'package:brick_remote/features/home/data/bridge_home_repository.dart';
import 'package:brick_remote/features/home/domain/home_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_providers.g.dart';

@Riverpod(keepAlive: true)
HomeRepository homeRepository(Ref ref) =>
    BridgeHomeRepository(() => ref.read(remoteEngineProvider.future));
