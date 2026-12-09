import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/compatibility/domain/compatibility.dart';
import 'package:brick_remote/features/compatibility/domain/compatibility_repository.dart';
import 'package:brick_remote/features/devices/data/device_failure_codes.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/src/rust/api/engine.dart' as rust;

List<T> _known<T extends Enum>(
  List<String> ids,
  List<T> values,
  String Function(T) id,
) => [
  for (final raw in ids)
    for (final value in values)
      if (id(value) == raw) value,
];

class BridgeCompatibilityRepository implements CompatibilityRepository {
  new(this._engine);

  final Future<rust.RemoteEngine> Function() _engine;

  @override
  Future<Result<List<DeviceFamily>, DeviceFailure>> families() => _run(
    (engine) async => [
      for (final family in await engine.listFamilies())
        DeviceFamily(id: family.id, supported: family.support == 'supported'),
    ],
  );

  @override
  Future<Result<Compatibility, DeviceFailure>> check(
    String family, {
    required bool hasEmitter,
  }) => _run((engine) async {
    final answer = await engine.checkCompatibility(
      family: family,
      hasEmitter: hasEmitter,
    );
    return Compatibility(
      family: answer.family,
      route: switch (answer.route) {
        'network' => CompatRoute.network,
        'infrared' => CompatRoute.infrared,
        _ => CompatRoute.none,
      },
      features: _known(answer.features, CompatFeature.values, (f) => f.id),
      steps: _known(answer.steps, CompatStep.values, (s) => s.id),
      gaps: _known(answer.gaps, CompatGap.values, (g) => g.id),
    );
  });

  Future<Result<T, DeviceFailure>> _run<T>(
    Future<T> Function(rust.RemoteEngine engine) work,
  ) async {
    try {
      return Ok(await work(await _engine()));
    } on rust.RemoteFailure catch (failure) {
      return Err(toDeviceFailure(failure.code));
    }
  }
}
