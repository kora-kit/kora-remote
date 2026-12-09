import 'dart:io';

import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/data/data/bridge_user_data_repository.dart';
import 'package:brick_remote/features/data/domain/user_data.dart';
import 'package:brick_remote/features/devices/data/bridge_devices_repository.dart';
import 'package:brick_remote/features/devices/data/bridge_layout_repository.dart';
import 'package:brick_remote/features/devices/domain/bridge_family.dart';
import 'package:brick_remote/features/devices/domain/device_connection.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/key_layout.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:brick_remote/features/devices/domain/saved_device.dart';
import 'package:brick_remote/features/infrared/data/bridge_infrared_repository.dart';
import 'package:brick_remote/features/infrared/data/infrared_control.dart';
import 'package:brick_remote/features/infrared/domain/code_set.dart';
import 'package:brick_remote/features/infrared/domain/infrared_emitter.dart';
import 'package:brick_remote/features/infrared/domain/number_code.dart';
import 'package:brick_remote/src/rust/api/engine.dart' show RemoteEngine;
import 'package:brick_remote/src/rust/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

String _libraryPath() {
  final name = Platform.isMacOS
      ? 'libbrick_remote_domain.dylib'
      : Platform.isWindows
      ? 'brick_remote_domain.dll'
      : 'libbrick_remote_domain.so';
  return '../../target/debug/$name';
}

DeviceFailureKind? _kindOf<T>(Result<T, DeviceFailure> result) =>
    switch (result) {
      Err(failure: DeviceKnownFailure(:final kind)) => kind,
      _ => null,
    };

class _RecordingEmitter implements InfraredEmitter {
  final List<(int, List<int>)> sent = [];

  @override
  Future<List<CarrierRange>?> ranges() async => const [
    CarrierRange(minHz: 30000, maxHz: 40000),
  ];

  @override
  Future<bool> transmit(int carrierHz, List<int> pattern) async {
    sent.add((carrierHz, pattern));
    return true;
  }
}

const _codeFile = '''
{"format": "brick-remote-ircodes", "schema_version": 1, "name": "Fan",
 "device_kind": "other", "source": "My own remote", "licence": "CC0-1.0",
 "codes": [{"key": "power_toggle", "protocol": "nec", "address": 1, "command": 2},
           {"key": "select", "protocol": "raw", "carrier_hz": 56000, "pattern": [500]}]}
''';

void main() {
  late Directory directory;

  setUpAll(() async {
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() => directory = Directory.systemTemp.createTempSync('brick_remote'));

  tearDown(() => directory.deleteSync(recursive: true));

  Future<RemoteEngine> engine(int keyByte) => RemoteEngine.open(
    databasePath: '${directory.path}/remote.db',
    key: List.filled(32, keyByte),
  );

  BridgeDevicesRepository repository(int keyByte) => BridgeDevicesRepository(
    () => engine(keyByte),
    InfraredControl(_RecordingEmitter()),
  );

  test('the encrypted store opens through the bridge and reopens', () async {
    expect(await repository(1).list(), isA<Ok<Object?, DeviceFailure>>());
    expect(await repository(1).list(), isA<Ok<Object?, DeviceFailure>>());
  });

  test('another key cannot unlock the store', () async {
    await repository(1).list();
    expect(_kindOf(await repository(2).list()), DeviceFailureKind.locked);
  });

  test('an address off the home network is refused by its code', () async {
    final result = await repository(1).add(address: '8.8.8.8', name: 'Far');
    expect(_kindOf(result), DeviceFailureKind.notLocalAddress);
  });

  test('a streaming device is saved as a bridge device and a port outside '
      'the debugging range is refused', () async {
    final refused = await repository(1).addBridge(
      family: BridgeFamily.fireTv,
      address: '192.168.1.40',
      port: 80,
      name: 'Den',
    );
    expect(_kindOf(refused), DeviceFailureKind.invalidAddress);
    final added = await repository(1).addBridge(
      family: BridgeFamily.googleTv,
      address: '192.168.1.40',
      port: 5585,
      name: 'Den',
    );
    expect(added, isA<Ok<Object?, DeviceFailure>>());
    final listed = switch (await repository(1).list()) {
      Ok(:final value) => value,
      Err() => const <SavedDevice>[],
    };
    expect(listed.single.bridge, isTrue);
  });

  test('the bundled projector set is proposed and its test key is sent '
      'without saving anything', () async {
    final emitter = _RecordingEmitter();
    final shared = engine(1);
    final infrared = BridgeInfraredRepository(
      () => shared,
      emitter,
      InfraredControl(emitter),
    );
    final found = switch (await infrared.candidates(DeviceKind.projector)) {
      Ok(:final value) => value,
      Err() => const <CodeCandidate>[],
    };
    expect(found.first.verified, isFalse);
    await infrared.testPress(found.first.codeSet.id, found.first.testKey);
    expect(emitter.sent, hasLength(1));
    expect(
      _kindOf(await infrared.candidates(DeviceKind.tv)),
      DeviceFailureKind.noBundledSets,
    );
  });

  test('an unknown device is reported as not found', () async {
    final result = await repository(1).open('missing');
    expect(_kindOf(result), DeviceFailureKind.notFound);
  });

  test('an imported infrared device opens with its sendable keys and sends '
      'a frame per press', () async {
    final emitter = _RecordingEmitter();
    final control = InfraredControl(emitter);
    final shared = engine(1);
    final infrared = BridgeInfraredRepository(() => shared, emitter, control);
    final imported = await infrared.import(
      Uint8List.fromList(_codeFile.codeUnits),
    );
    final codeSet = switch (imported) {
      Ok(value: CodeSetImported(:final codeSet)) => codeSet,
      _ => fail('import failed: $imported'),
    };
    final saved = await infrared.addDevice(name: 'Fan', codeSetId: codeSet.id);
    final id = switch (saved) {
      Ok(:final value) => value.id,
      Err() => fail('save failed'),
    };
    final devices = BridgeDevicesRepository(() => shared, control);
    final opened = await devices.open(id);
    expect(
      switch (opened) {
        Ok(value: ConnectionReady(:final keys, infrared: true)) => keys,
        _ => null,
      },
      {RemoteKey.powerToggle},
    );
    expect(
      await devices.press(id, RemoteKey.powerToggle),
      isA<Ok<void, DeviceFailure>>(),
    );
    expect(emitter.sent.single.$1, 38000);
    expect(
      _kindOf(await devices.press(id, RemoteKey.select)),
      DeviceFailureKind.carrierOutOfRange,
    );
    expect(emitter.sent, hasLength(1));
  });

  test('a layout saved through the bridge reads back with its key order '
      'and hidden keys', () async {
    final emitter = _RecordingEmitter();
    final control = InfraredControl(emitter);
    final shared = engine(1);
    final infrared = BridgeInfraredRepository(() => shared, emitter, control);
    final imported = await infrared.import(
      Uint8List.fromList(_codeFile.codeUnits),
    );
    final codeSet = switch (imported) {
      Ok(value: CodeSetImported(:final codeSet)) => codeSet,
      _ => fail('import failed: $imported'),
    };
    final id = switch (await infrared.addDevice(
      name: 'Fan',
      codeSetId: codeSet.id,
    )) {
      Ok(:final value) => value.id,
      Err() => fail('save failed'),
    };
    final layouts = BridgeLayoutRepository(() => shared);
    const layout = KeyLayout(
      base: LayoutBase.media,
      keys: [RemoteKey.mute, RemoteKey.select],
      hidden: {RemoteKey.powerToggle},
    );
    await layouts.save(id, layout);
    expect(switch (await layouts.show(id)) {
      Ok(:final value) => value,
      Err() => null,
    }, layout);
    expect(_kindOf(await layouts.show('missing')), DeviceFailureKind.notFound);
  });

  test('an export read back through the bridge finds every device already '
      'saved', () async {
    final shared = engine(1);
    final emitter = _RecordingEmitter();
    final infrared = BridgeInfraredRepository(
      () => shared,
      emitter,
      InfraredControl(emitter),
    );
    final codeSet = switch (await infrared.import(
      Uint8List.fromList(_codeFile.codeUnits),
    )) {
      Ok(value: CodeSetImported(:final codeSet)) => codeSet,
      final other => fail('import failed: $other'),
    };
    await infrared.addDevice(name: 'Fan', codeSetId: codeSet.id);
    final data = BridgeUserDataRepository(() => shared);
    final exported = switch (await data.export()) {
      Ok(:final value) => value,
      Err() => fail('export failed'),
    };
    final again = await data.import(exported);
    expect(
      switch (again) {
        Ok(value: DataImported(:final devicesAdded, :final devicesSkipped)) => (
          devicesAdded,
          devicesSkipped,
        ),
        _ => null,
      },
      (0, 1),
    );
    final newer = await data.import(
      Uint8List.fromList(
        '{"format":"brick-remote-export","schema_version":5}'.codeUnits,
      ),
    );
    expect(switch (newer) {
      Ok(value: DataFileNewer(:final version)) => version,
      _ => null,
    }, 5);
  });

  test('an entered number code is checked, saved as a code set and sends '
      'its once part', () async {
    final emitter = _RecordingEmitter();
    final control = InfraredControl(emitter);
    final shared = engine(1);
    final infrared = BridgeInfraredRepository(() => shared, emitter, control);
    const code = '0000 006D 0002 0001 0156 00AB 0015 0040 0156 0055';
    final checked = await infrared.checkNumberCode(code);
    expect(switch (checked) {
      Ok(value: NumberCodeReady(:final carrierHz, unsendable: null)) =>
        carrierHz,
      _ => null,
    }, 38029);
    final broken = await infrared.checkNumberCode('0000 006D 00G1');
    expect(switch (broken) {
      Ok(value: NumberCodeInvalid(:final word)) => word,
      _ => null,
    }, 2);
    final created = await infrared.createCodeSet(
      name: 'Fan',
      source: '',
      licence: '',
      codes: const [EnteredCode(key: RemoteKey.powerToggle, text: code)],
    );
    final codeSet = switch (created) {
      Ok(value: CodeSetImported(:final codeSet)) => codeSet,
      final other => fail('create failed: $other'),
    };
    expect(codeSet.source, 'entered by the user');
    await infrared.testPress(codeSet.id, RemoteKey.powerToggle);
    expect(emitter.sent.single.$2, hasLength(4));
  });
}
