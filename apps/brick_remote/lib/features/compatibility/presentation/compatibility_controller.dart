import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/compatibility/data/compatibility_providers.dart';
import 'package:brick_remote/features/compatibility/domain/compatibility.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/infrared/data/infrared_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'compatibility_controller.g.dart';

@riverpod
Future<Result<List<DeviceFamily>, DeviceFailure>> compatFamilies(Ref ref) =>
    ref.watch(compatibilityRepositoryProvider).families();

@riverpod
Future<Result<Compatibility, DeviceFailure>> compatAnswer(
  Ref ref,
  String family,
) async {
  final hasEmitter = await ref.watch(hasInfraredEmitterProvider.future);
  return await ref
      .watch(compatibilityRepositoryProvider)
      .check(family, hasEmitter: hasEmitter);
}
