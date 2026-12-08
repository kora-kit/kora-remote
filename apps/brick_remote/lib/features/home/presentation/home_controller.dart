import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/home/data/home_providers.dart';
import 'package:brick_remote/features/home/domain/engine_status.dart';
import 'package:brick_remote/features/home/domain/home_failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_controller.g.dart';

@riverpod
class HomeController extends _$HomeController {
  @override
  Future<Result<EngineStatus, HomeFailure>> build() {
    return ref.watch(homeRepositoryProvider).status();
  }

  Future<void> reload() async {
    ref.invalidateSelf();
    await future;
  }
}
