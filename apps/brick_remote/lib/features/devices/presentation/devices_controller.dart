import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/controls/presentation/outside_controls.dart';
import 'package:brick_remote/features/devices/data/devices_providers.dart';
import 'package:brick_remote/features/devices/domain/bridge_family.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'devices_controller.g.dart';

@riverpod
class DevicesController extends _$DevicesController {
  @override
  Future<Result<List<SavedDevice>, DeviceFailure>> build() {
    return ref.watch(devicesRepositoryProvider).list();
  }

  Future<Result<SavedDevice, DeviceFailure>> add({
    required String address,
    required String name,
    String? stableIdentity,
  }) async {
    final result = await ref
        .read(devicesRepositoryProvider)
        .add(address: address, name: name, stableIdentity: stableIdentity);
    if (result is Ok) await reload();
    return result;
  }

  Future<Result<SavedDevice, DeviceFailure>> addBridge({
    required BridgeFamily family,
    required String address,
    required int port,
    required String name,
  }) async {
    final result = await ref
        .read(devicesRepositoryProvider)
        .addBridge(family: family, address: address, port: port, name: name);
    if (result is Ok) await reload();
    return result;
  }

  Future<DeviceFailure?> remove(String id) async {
    final result = await ref.read(devicesRepositoryProvider).remove(id);
    await reload();
    await ref.read(outsideControlsProvider).refresh();
    return switch (result) {
      Ok() => null,
      Err(:final failure) => failure,
    };
  }

  Future<void> reload() async {
    ref.invalidateSelf();
    await future;
  }
}
