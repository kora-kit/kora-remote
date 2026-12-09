import 'package:brick_remote/app/engine_providers.dart';
import 'package:brick_remote/features/devices/data/bridge_devices_repository.dart';
import 'package:brick_remote/features/devices/data/bridge_layout_repository.dart';
import 'package:brick_remote/features/devices/data/platform_local_network.dart';
import 'package:brick_remote/features/devices/domain/devices_repository.dart';
import 'package:brick_remote/features/devices/domain/layout_repository.dart';
import 'package:brick_remote/features/devices/domain/local_network.dart';
import 'package:brick_remote/features/infrared/data/infrared_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'devices_providers.g.dart';

@Riverpod(keepAlive: true)
DevicesRepository devicesRepository(Ref ref) => BridgeDevicesRepository(
  () => ref.read(remoteEngineProvider.future),
  ref.watch(infraredControlProvider),
);

@Riverpod(keepAlive: true)
LocalNetwork localNetwork(Ref ref) => const PlatformLocalNetwork();

@Riverpod(keepAlive: true)
LayoutRepository layoutRepository(Ref ref) =>
    BridgeLayoutRepository(() => ref.read(remoteEngineProvider.future));
