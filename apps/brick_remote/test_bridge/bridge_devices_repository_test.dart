import 'dart:io';

import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/data/bridge_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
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

void main() {
  late Directory directory;

  setUpAll(() async {
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() => directory = Directory.systemTemp.createTempSync('brick_remote'));

  tearDown(() => directory.deleteSync(recursive: true));

  BridgeDevicesRepository repository(int keyByte) => BridgeDevicesRepository(
    () => RemoteEngine.open(
      databasePath: '${directory.path}/remote.db',
      key: List.filled(32, keyByte),
    ),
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

  test('an unknown device is reported as not found', () async {
    final result = await repository(1).open('missing');
    expect(_kindOf(result), DeviceFailureKind.notFound);
  });
}
