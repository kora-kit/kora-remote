import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/bridge_family.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/discovery.dart';
import 'package:brick_remote/features/devices/domain/listed_item.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';

abstract interface class DevicesRepository {
  Future<Result<List<SavedDevice>, DeviceFailure>> list();

  Future<String?> lastUsed();

  Future<Result<SavedDevice, DeviceFailure>> add({
    required String address,
    required String name,
    String? stableIdentity,
  });

  Future<Result<SavedDevice, DeviceFailure>> addBridge({
    required BridgeFamily family,
    required String address,
    required int port,
    required String name,
  });

  Stream<DiscoveryEvent> discover();

  Future<void> stopDiscovery();

  Future<Result<void, DeviceFailure>> remove(String id);

  Future<Result<DeviceConnection, DeviceFailure>> open(String id);

  Future<Result<void, DeviceFailure>> pair(String id, String secret);

  Future<Result<void, DeviceFailure>> forget(String id);

  Future<Result<void, DeviceFailure>> press(String id, RemoteKey key);

  Future<Result<void, DeviceFailure>> hold(String id, RemoteKey key);

  Future<Result<void, DeviceFailure>> release(String id, RemoteKey key);

  Future<Result<void, DeviceFailure>> close(String id);

  Future<Result<WakeOutcome, DeviceFailure>> wake(String id);

  Future<Result<void, DeviceFailure>> sendText(String id, String text);

  Future<Result<List<ListedItem>, DeviceFailure>> listApps(String id);

  Future<Result<LaunchOutcome, DeviceFailure>> launchApp(
    String id,
    String reference,
  );

  Future<Result<List<ListedItem>, DeviceFailure>> listInputs(String id);

  Future<Result<void, DeviceFailure>> chooseInput(String id, String reference);
}
