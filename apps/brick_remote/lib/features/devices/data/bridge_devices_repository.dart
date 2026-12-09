import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/devices_repository.dart';
import 'package:brick_remote/features/devices/domain/discovery.dart';
import 'package:brick_remote/features/devices/domain/listed_item.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/src/rust/api/engine.dart' as rust;

class BridgeDevicesRepository implements DevicesRepository {
  const new(this._engine);

  final Future<rust.RemoteEngine> Function() _engine;

  @override
  Future<Result<List<SavedDevice>, DeviceFailure>> list() => _run(
    (engine) async => [
      for (final device in await engine.listDevices()) ?_saved(device),
    ],
  );

  @override
  Future<Result<SavedDevice, DeviceFailure>> add({
    required String address,
    required String name,
    String? stableIdentity,
  }) => _run((engine) async {
    final found = await engine.identifyDevice(address: address);
    final trimmed = name.trim();
    final device = await engine.addNetworkDevice(
      name: trimmed.isNotEmpty ? trimmed : found.proposedName ?? found.address,
      family: found.family,
      address: found.address,
      stableIdentity: stableIdentity,
    );
    return _saved(device) ??
        SavedDevice(id: device.id, name: device.name, address: found.address);
  });

  @override
  Stream<DiscoveryEvent> discover() async* {
    try {
      final engine = await _engine();
      await for (final event in engine.discover()) {
        yield switch (event) {
          rust.RemoteDiscoveryEvent_Found(:final candidate) => CandidateFound(
            Candidate(
              identity: candidate.identity,
              address: candidate.address,
              name: candidate.name,
              saved: candidate.saved,
            ),
          ),
          rust.RemoteDiscoveryEvent_Finished(
            :final others,
            :final limitReached,
          ) =>
            DiscoveryFinished(others: others, limitReached: limitReached),
        };
      }
    } on rust.RemoteFailure catch (failure) {
      yield DiscoveryFailed(toDeviceFailure(failure.code));
    }
  }

  @override
  Future<void> stopDiscovery() async {
    try {
      await (await _engine()).stopDiscovery();
    } on rust.RemoteFailure {
      return;
    }
  }

  @override
  Future<Result<void, DeviceFailure>> remove(String id) =>
      _run((engine) => engine.removeDevice(id: id));

  @override
  Future<Result<DeviceConnection, DeviceFailure>> open(String id) => _run(
    (engine) async => switch (await engine.openConnection(deviceId: id)) {
      rust.RemoteConnection_Ready(
        :final keys,
        :final text,
        :final apps,
        :final inputs,
      ) =>
        ConnectionReady(
          {for (final id in keys) ?RemoteKey.fromId(id)},
          text: text,
          apps: apps,
          inputs: inputs,
        ),
      rust.RemoteConnection_NeedsPairing() => const ConnectionNeedsPairing(),
      rust.RemoteConnection_ControlDisabled() =>
        const ConnectionControlDisabled(),
      rust.RemoteConnection_Asleep(:final canWake) => ConnectionAsleep(
        canWake: canWake,
      ),
      rust.RemoteConnection_Unreachable(:final canWake) =>
        ConnectionUnreachable(canWake: canWake),
    },
  );

  @override
  Future<Result<void, DeviceFailure>> pair(String id, String secret) =>
      _run((engine) => engine.completePairing(deviceId: id, secret: secret));

  @override
  Future<Result<void, DeviceFailure>> forget(String id) =>
      _run((engine) => engine.forgetPairing(deviceId: id));

  @override
  Future<Result<void, DeviceFailure>> press(String id, RemoteKey key) =>
      _run((engine) => engine.pressKey(deviceId: id, key: key.id));

  @override
  Future<Result<void, DeviceFailure>> hold(String id, RemoteKey key) =>
      _run((engine) => engine.holdKey(deviceId: id, key: key.id));

  @override
  Future<Result<void, DeviceFailure>> release(String id, RemoteKey key) =>
      _run((engine) => engine.releaseKey(deviceId: id, key: key.id));

  @override
  Future<Result<void, DeviceFailure>> close(String id) =>
      _run((engine) => engine.closeConnection(deviceId: id));

  @override
  Future<Result<WakeOutcome, DeviceFailure>> wake(String id) => _run(
    (engine) async => switch (await engine.wakeDevice(deviceId: id)) {
      rust.RemoteWake.ready => WakeOutcome.ready,
      rust.RemoteWake.gaveUp => WakeOutcome.gaveUp,
    },
  );

  @override
  Future<Result<void, DeviceFailure>> sendText(String id, String text) =>
      _run((engine) => engine.sendText(deviceId: id, text: text));

  @override
  Future<Result<List<ListedItem>, DeviceFailure>> listApps(String id) =>
      _run((engine) async => _items(await engine.listApps(deviceId: id)));

  @override
  Future<Result<LaunchOutcome, DeviceFailure>> launchApp(
    String id,
    String reference,
  ) => _run(
    (engine) async =>
        switch (await engine.launchApp(deviceId: id, reference: reference)) {
          rust.RemoteLaunch.launched => LaunchOutcome.launched,
          rust.RemoteLaunch.requested => LaunchOutcome.requested,
        },
  );

  @override
  Future<Result<List<ListedItem>, DeviceFailure>> listInputs(String id) =>
      _run((engine) async => _items(await engine.listInputs(deviceId: id)));

  @override
  Future<Result<void, DeviceFailure>> chooseInput(
    String id,
    String reference,
  ) => _run((engine) => engine.chooseInput(deviceId: id, reference: reference));

  static List<ListedItem> _items(List<rust.RemoteListed> listed) => [
    for (final entry in listed)
      ListedItem(name: entry.name, reference: entry.reference),
  ];

  Future<Result<T, DeviceFailure>> _run<T>(
    Future<T> Function(rust.RemoteEngine engine) work,
  ) async {
    try {
      return Ok(await work(await _engine()));
    } on rust.RemoteFailure catch (failure) {
      return Err(toDeviceFailure(failure.code));
    }
  }

  static SavedDevice? _saved(rust.RemoteDevice device) {
    final address = device.address;
    if (address == null) return null;
    return SavedDevice(id: device.id, name: device.name, address: address);
  }
}

DeviceFailure toDeviceFailure(String code) {
  final kind = switch (code) {
    'storage.wrong_key' || 'storage.invalid_key' => DeviceFailureKind.locked,
    'storage.database_newer' => DeviceFailureKind.newerData,
    'remote.invalid_name' => DeviceFailureKind.invalidName,
    'remote.invalid_address' => DeviceFailureKind.invalidAddress,
    'remote.not_local_address' => DeviceFailureKind.notLocalAddress,
    'remote.duplicate' => DeviceFailureKind.duplicate,
    'remote.not_found' => DeviceFailureKind.notFound,
    'remote.unreachable' => DeviceFailureKind.unreachable,
    'remote.not_identified' => DeviceFailureKind.notIdentified,
    'remote.invalid_secret' => DeviceFailureKind.invalidSecret,
    'remote.wrong_secret' => DeviceFailureKind.wrongSecret,
    'remote.control_disabled' => DeviceFailureKind.controlDisabled,
    'remote.not_paired' => DeviceFailureKind.notPaired,
    'remote.unsupported_key' ||
    'remote.unsupported' => DeviceFailureKind.unsupportedKey,
    'remote.asleep' => DeviceFailureKind.asleep,
    'remote.timeout' => DeviceFailureKind.timeout,
    'remote.rejected' => DeviceFailureKind.rejected,
    'remote.no_text_field' => DeviceFailureKind.noTextField,
    'remote.invalid_text' => DeviceFailureKind.invalidText,
    'remote.launch_failed' => DeviceFailureKind.launchFailed,
    'remote.not_listed' => DeviceFailureKind.notListed,
    'remote.not_held' => DeviceFailureKind.notHeld,
    'remote.no_hardware_address' => DeviceFailureKind.noHardwareAddress,
    'remote.no_local_network' => DeviceFailureKind.noLocalNetwork,
    'remote.local_network_denied' => DeviceFailureKind.localNetworkDenied,
    'remote.multicast_unavailable' => DeviceFailureKind.multicastUnavailable,
    _ => null,
  };
  return kind == null ? DeviceUnexpected(code) : DeviceKnownFailure(kind);
}
