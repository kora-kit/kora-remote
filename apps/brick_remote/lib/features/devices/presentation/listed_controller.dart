import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/data/devices_providers.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/listed_item.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'listed_controller.g.dart';

enum ListedKind { apps, inputs }

@riverpod
class ListedController extends _$ListedController {
  @override
  Future<Result<List<ListedItem>, DeviceFailure>> build(
    String deviceId,
    ListedKind kind,
  ) {
    final repository = ref.watch(devicesRepositoryProvider);
    return switch (kind) {
      ListedKind.apps => repository.listApps(deviceId),
      ListedKind.inputs => repository.listInputs(deviceId),
    };
  }

  Future<Result<LaunchOutcome, DeviceFailure>> choose(ListedItem item) async {
    final repository = ref.read(devicesRepositoryProvider);
    return switch (kind) {
      ListedKind.apps => await repository.launchApp(deviceId, item.reference),
      ListedKind.inputs => switch (await repository.chooseInput(
        deviceId,
        item.reference,
      )) {
        Ok() => const Ok(LaunchOutcome.launched),
        Err(:final failure) => Err(failure),
      },
    };
  }

  Future<void> reload() async {
    ref.invalidateSelf();
    await future;
  }
}
