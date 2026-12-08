import 'dart:io';

import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/home/data/bridge_home_repository.dart';
import 'package:brick_remote/features/home/domain/engine_status.dart';
import 'package:brick_remote/features/home/domain/home_failure.dart';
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

void main() {
  late Directory directory;

  setUpAll(() async {
    await RustLib.init(externalLibrary: ExternalLibrary.open(_libraryPath()));
  });

  setUp(() => directory = Directory.systemTemp.createTempSync('brick_remote'));

  tearDown(() => directory.deleteSync(recursive: true));

  BridgeHomeRepository repository(List<int> key) => BridgeHomeRepository(
    () => RemoteEngine.open(
      databasePath: '${directory.path}/remote.db',
      key: key,
    ),
  );

  test('the encrypted store opens through the bridge and reopens', () async {
    final first = await repository(List.filled(32, 1)).status();
    final again = await repository(List.filled(32, 1)).status();
    expect(first, isA<Ok<EngineStatus, HomeFailure>>());
    expect(
      (again as Ok<EngineStatus, HomeFailure>).value,
      (first as Ok<EngineStatus, HomeFailure>).value,
    );
  });

  test(
    'key failures arrive as a typed locked failure, never exceptions',
    () async {
      await repository(List.filled(32, 1)).status();
      final wrong = await repository(List.filled(32, 2)).status();
      final malformed = await repository(List.filled(5, 1)).status();
      for (final result in [wrong, malformed]) {
        expect(
          (result as Err<EngineStatus, HomeFailure>).failure,
          isA<HomeLocked>(),
        );
      }
    },
  );
}
