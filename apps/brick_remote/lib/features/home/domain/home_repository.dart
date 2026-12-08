import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/home/domain/engine_status.dart';
import 'package:brick_remote/features/home/domain/home_failure.dart';

abstract interface class HomeRepository {
  Future<Result<EngineStatus, HomeFailure>> status();
}
