import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/bridge_family.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/devices_repository.dart';
import 'package:brick_remote/features/devices/domain/discovery.dart';
import 'package:brick_remote/features/devices/domain/listed_item.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';

class MemoryDevicesRepository implements DevicesRepository {
  new({
    this.secret = '4321',
    this.keys = const {RemoteKey.volumeUp, RemoteKey.select, RemoteKey.up},
  });

  final String secret;
  final Set<RemoteKey> keys;
  final List<SavedDevice> devices = [];
  final Set<String> paired = {};
  final Map<String, (BridgeFamily, int)> bridgePorts = {};
  DeviceFailure? approval;
  final List<(String, RemoteKey)> pressed = [];
  final List<String> events = [];
  final List<String> texts = [];
  List<ListedItem> apps = const [
    ListedItem(name: 'Video', reference: 'app:video'),
  ];
  List<ListedItem> inputs = const [
    ListedItem(name: 'Console', reference: 'input:1'),
  ];
  LaunchOutcome launchOutcome = LaunchOutcome.launched;
  WakeOutcome wakeOutcome = WakeOutcome.ready;
  List<DiscoveryEvent> discoveryEvents = const [
    DiscoveryFinished(others: 0, limitReached: false),
  ];
  DeviceFailure? failure;
  DeviceConnection? connection;
  String? lastOpened;
  final List<DeviceConnection> nextOpens = [];
  DeviceFailure? pressFailure;
  int opens = 0;
  int _next = 0;

  @override
  Future<Result<List<SavedDevice>, DeviceFailure>> list() async =>
      _or(() => [...devices]..sort((a, b) => a.name.compareTo(b.name)));

  @override
  Future<Result<SavedDevice, DeviceFailure>> add({
    required String address,
    required String name,
    String? stableIdentity,
  }) async {
    if (!address.startsWith('192.168.')) {
      return const Err(DeviceKnownFailure(DeviceFailureKind.notLocalAddress));
    }
    return _or(() {
      final device = SavedDevice(
        id: 'device-${_next++}',
        name: name.trim().isEmpty ? 'TV' : name.trim(),
        address: address,
      );
      devices.add(device);
      return device;
    });
  }

  @override
  Future<Result<SavedDevice, DeviceFailure>> addBridge({
    required BridgeFamily family,
    required String address,
    required int port,
    required String name,
  }) async {
    if (port < BridgeFamily.lowestPort || port > BridgeFamily.highestPort) {
      return const Err(DeviceKnownFailure(DeviceFailureKind.invalidAddress));
    }
    if (!address.startsWith('192.168.')) {
      return const Err(DeviceKnownFailure(DeviceFailureKind.notLocalAddress));
    }
    return _or(() {
      final device = SavedDevice(
        id: 'device-${_next++}',
        name: name.trim().isEmpty ? address : name.trim(),
        address: address,
        bridge: true,
      );
      devices.add(device);
      bridgePorts[device.id] = (family, port);
      return device;
    });
  }

  @override
  Stream<DiscoveryEvent> discover() => Stream.fromIterable(discoveryEvents);

  @override
  Future<void> stopDiscovery() async => events.add('stop discovery');

  @override
  Future<String?> lastUsed() async => lastOpened;

  @override
  Future<Result<void, DeviceFailure>> remove(String id) async => _or(() {
    devices.removeWhere((device) => device.id == id);
    if (lastOpened == id) lastOpened = null;
  });

  @override
  Future<Result<DeviceConnection, DeviceFailure>> open(String id) async => _or(
    () {
      opens++;
      lastOpened = id;
      if (nextOpens.isNotEmpty) return nextOpens.removeAt(0);
      return connection ??
          (paired.contains(id)
              ? ConnectionReady(keys, text: true, apps: true, inputs: true)
              : ConnectionNeedsPairing(onDevice: bridgePorts.containsKey(id)));
    },
  );

  @override
  Future<Result<void, DeviceFailure>> pair(String id, String secret) async {
    if (bridgePorts.containsKey(id)) {
      if (approval case final refused?) return Err(refused);
      return _or(() => paired.add(id));
    }
    if (secret != this.secret) {
      return const Err(DeviceKnownFailure(DeviceFailureKind.wrongSecret));
    }
    return _or(() => paired.add(id));
  }

  @override
  Future<Result<void, DeviceFailure>> forget(String id) async =>
      _or(() => paired.remove(id));

  @override
  Future<Result<void, DeviceFailure>> press(String id, RemoteKey key) async {
    if (pressFailure case final failure?) return Err(failure);
    return _or(() => pressed.add((id, key)));
  }

  @override
  Future<Result<void, DeviceFailure>> hold(String id, RemoteKey key) async =>
      _or(() => events.add('hold ${key.id}'));

  @override
  Future<Result<void, DeviceFailure>> release(String id, RemoteKey key) async =>
      _or(() => events.add('release ${key.id}'));

  @override
  Future<Result<void, DeviceFailure>> close(String id) async =>
      _or(() => events.add('close'));

  @override
  Future<Result<WakeOutcome, DeviceFailure>> wake(String id) async => _or(() {
    events.add('wake');
    if (wakeOutcome == WakeOutcome.ready) connection = null;
    return wakeOutcome;
  });

  @override
  Future<Result<void, DeviceFailure>> sendText(String id, String text) async =>
      _or(() => texts.add(text));

  @override
  Future<Result<List<ListedItem>, DeviceFailure>> listApps(String id) async =>
      _or(() => apps);

  @override
  Future<Result<LaunchOutcome, DeviceFailure>> launchApp(
    String id,
    String reference,
  ) async => _or(() {
    events.add('launch $reference');
    return launchOutcome;
  });

  @override
  Future<Result<List<ListedItem>, DeviceFailure>> listInputs(String id) async =>
      _or(() => inputs);

  @override
  Future<Result<void, DeviceFailure>> chooseInput(
    String id,
    String reference,
  ) async => _or(() => events.add('input $reference'));

  Result<T, DeviceFailure> _or<T>(T Function() work) {
    final failure = this.failure;
    return failure == null ? Ok(work()) : Err(failure);
  }
}
