import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/home/domain/engine_status.dart';
import 'package:brick_remote/features/home/domain/home_failure.dart';
import 'package:brick_remote/features/home/domain/home_repository.dart';

class MemoryHomeRepository implements HomeRepository {
  new({this.failure});

  HomeFailure? failure;

  @override
  Future<Result<EngineStatus, HomeFailure>> status() async {
    final failure = this.failure;
    if (failure != null) return Err(failure);
    return const Ok(EngineStatus(version: 'memory', schemaVersion: 1));
  }
}
