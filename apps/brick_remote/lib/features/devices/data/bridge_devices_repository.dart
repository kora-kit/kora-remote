import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/data/device_failure_codes.dart';
import 'package:brick_remote/features/devices/domain/bridge_family.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/devices_repository.dart';
import 'package:brick_remote/features/devices/domain/discovery.dart';
import 'package:brick_remote/features/devices/domain/listed_item.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/features/infrared/data/infrared_control.dart';
import 'package:brick_remote/src/rust/api/engine.dart' as rust;

class BridgeDevicesRepository implements DevicesRepository {
  new(this._engine, this._infrared);

  final Future<rust.RemoteEngine> Function() _engine;
  final InfraredControl _infrared;
  final Map<String, String> _codeSets = {};

  Future<String?> _codeSet(rust.RemoteEngine engine, String id) async {
    if (_codeSets[id] case final known?) return known;
    for (final device in await engine.listDevices()) {
      if (device.irCodeSetId case final codeSet?) {
        _codeSets[device.id] = codeSet;
      }
    }
    return _codeSets[id];
  }

  @override
  Future<Result<List<SavedDevice>, DeviceFailure>> list() => _run(
    (engine) async => [
      for (final device in await engine.listDevices()) _saved(device),
    ],
  );

  @override
  Future<String?> lastUsed() async {
    try {
      return await (await _engine()).lastUsedDevice();
    } on rust.RemoteFailure {
      return null;
    }
  }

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
    return _saved(device);
  });

  @override
  Future<Result<SavedDevice, DeviceFailure>> addBridge({
    required BridgeFamily family,
    required String address,
    required int port,
    required String name,
  }) => _run((engine) async {
    final trimmed = name.trim();
    final device = await engine.addBridgeDevice(
      name: trimmed.isNotEmpty ? trimmed : address.trim(),
      family: family.id,
      address: address,
      port: port,
    );
    return _saved(device);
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
              family: candidate.family,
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
    (engine) async => switch (await _codeSet(engine, id)) {
      final codeSet? => ConnectionReady({
        for (final code in (await _infrared.show(engine, codeSet)).sendable)
          code.key,
      }, infrared: true),
      null => await _network(engine, id),
    },
  );

  static Future<DeviceConnection> _network(
    rust.RemoteEngine engine,
    String id,
  ) async => switch (await engine.openConnection(deviceId: id)) {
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
    rust.RemoteConnection_NeedsPairing() => ConnectionNeedsPairing(
      onDevice:
          await engine.beginPairing(deviceId: id) ==
          rust.RemoteChallenge.acceptOnDevice,
    ),
    rust.RemoteConnection_ControlDisabled() =>
      const ConnectionControlDisabled(),
    rust.RemoteConnection_DebuggingOff() => const ConnectionDebuggingOff(),
    rust.RemoteConnection_Asleep(:final canWake) => ConnectionAsleep(
      canWake: canWake,
    ),
    rust.RemoteConnection_Unreachable(:final canWake) => ConnectionUnreachable(
      canWake: canWake,
    ),
  };

  @override
  Future<Result<void, DeviceFailure>> pair(String id, String secret) =>
      _run((engine) => engine.completePairing(deviceId: id, secret: secret));

  @override
  Future<Result<void, DeviceFailure>> forget(String id) =>
      _run((engine) => engine.forgetPairing(deviceId: id));

  @override
  Future<Result<void, DeviceFailure>> press(String id, RemoteKey key) => _run(
    (engine) async => switch (await _codeSet(engine, id)) {
      final codeSet? => await _infrared.press(engine, codeSet, key),
      null => await engine.pressKey(deviceId: id, key: key.id),
    },
  );

  @override
  Future<Result<void, DeviceFailure>> hold(String id, RemoteKey key) => _run(
    (engine) async => switch (await _codeSet(engine, id)) {
      final codeSet? => await _infrared.hold(engine, codeSet, key),
      null => await engine.holdKey(deviceId: id, key: key.id),
    },
  );

  @override
  Future<Result<void, DeviceFailure>> release(String id, RemoteKey key) => _run(
    (engine) async => switch (await _codeSet(engine, id)) {
      final codeSet? => await _infrared.release(engine, codeSet),
      null => await engine.releaseKey(deviceId: id, key: key.id),
    },
  );

  @override
  Future<Result<void, DeviceFailure>> close(String id) => _run(
    (engine) async => switch (await _codeSet(engine, id)) {
      final codeSet? => await _infrared.release(engine, codeSet),
      null => await engine.closeConnection(deviceId: id),
    },
  );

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

  static SavedDevice _saved(rust.RemoteDevice device) => SavedDevice(
    id: device.id,
    name: device.name,
    address: device.address,
    infrared: device.irCodeSetId != null,
    bridge: BridgeFamily.includes(device.family),
  );
}
