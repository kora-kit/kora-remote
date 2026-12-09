enum CompatRoute { network, infrared, none }

enum CompatFeature {
  keys('keys'),
  text('text'),
  apps('apps'),
  inputs('inputs'),
  wake('wake');

  new(this.id);

  final String id;
}

enum CompatStep {
  sameNetwork('same_network'),
  turnOnRemoteControl('turn_on_remote_control'),
  usePreSharedKey('use_pre_shared_key'),
  turnOnRemoteStart('turn_on_remote_start'),
  turnOnWakeFromNetwork('turn_on_wake_from_network'),
  importCodeFile('import_code_file'),
  turnOnDebugging('turn_on_debugging'),
  acceptOnDevice('accept_on_device');

  new(this.id);

  final String id;
}

enum CompatGap {
  keys('keys'),
  text('text'),
  apps('apps'),
  inputs('inputs'),
  wake('wake'),
  httpsOnlyModels('https_only_models'),
  notYetSupported('not_yet_supported'),
  noEmitter('no_emitter'),
  olderAndroidNeedsComputer('older_android_needs_computer');

  new(this.id);

  final String id;
}

final class DeviceFamily {
  const new({required this.id, required this.supported});

  static const other = 'other';

  final String id;
  final bool supported;
}

final class Compatibility {
  const new({
    required this.family,
    required this.route,
    required this.features,
    required this.steps,
    required this.gaps,
  });

  final String family;
  final CompatRoute route;
  final List<CompatFeature> features;
  final List<CompatStep> steps;
  final List<CompatGap> gaps;
}
