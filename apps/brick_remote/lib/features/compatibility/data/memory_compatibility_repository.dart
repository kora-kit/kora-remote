import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/compatibility/domain/compatibility.dart';
import 'package:brick_remote/features/compatibility/domain/compatibility_repository.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';

class MemoryCompatibilityRepository implements CompatibilityRepository {
  List<DeviceFamily> known = const [
    DeviceFamily(id: 'sony-bravia', supported: true),
    DeviceFamily(id: 'roku', supported: false),
  ];
  final List<(String, bool)> checked = [];

  @override
  Future<Result<List<DeviceFamily>, DeviceFailure>> families() async =>
      Ok(known);

  @override
  Future<Result<Compatibility, DeviceFailure>> check(
    String family, {
    required bool hasEmitter,
  }) async {
    checked.add((family, hasEmitter));
    if (family == 'sony-bravia') {
      return Ok(
        Compatibility(
          family: family,
          route: CompatRoute.network,
          features: const [CompatFeature.keys, CompatFeature.text],
          steps: const [CompatStep.turnOnRemoteControl],
          gaps: const [CompatGap.apps],
        ),
      );
    }
    return Ok(
      Compatibility(
        family: family,
        route: hasEmitter ? CompatRoute.infrared : CompatRoute.none,
        features: hasEmitter ? const [CompatFeature.keys] : const [],
        steps: hasEmitter ? const [CompatStep.importCodeFile] : const [],
        gaps: [
          if (family != DeviceFamily.other) CompatGap.notYetSupported,
          if (!hasEmitter) CompatGap.noEmitter,
        ],
      ),
    );
  }
}
