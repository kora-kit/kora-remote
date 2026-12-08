import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/home/domain/engine_status.dart';
import 'package:brick_remote/features/home/domain/home_failure.dart';
import 'package:brick_remote/features/home/domain/home_repository.dart';
import 'package:brick_remote/src/rust/api/engine.dart' as rust;

class BridgeHomeRepository implements HomeRepository {
  const new(this._engine);

  final Future<rust.RemoteEngine> Function() _engine;

  @override
  Future<Result<EngineStatus, HomeFailure>> status() async {
    try {
      final info = await (await _engine()).engineInfo();
      return Ok(
        EngineStatus(version: info.version, schemaVersion: info.schemaVersion),
      );
    } on rust.RemoteFailure catch (failure) {
      return Err(_toFailure(failure.code));
    }
  }

  static HomeFailure _toFailure(String code) => switch (code) {
    'storage.wrong_key' || 'storage.invalid_key' => const HomeLocked(),
    'storage.database_newer' => const HomeNewerData(),
    _ => HomeUnexpected(code),
  };
}
