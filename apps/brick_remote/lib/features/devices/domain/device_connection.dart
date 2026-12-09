import 'package:brick_remote/features/devices/domain/remote_key.dart';

sealed class DeviceConnection {
  const new();
}

final class ConnectionReady extends DeviceConnection {
  const new(
    this.keys, {
    this.text = false,
    this.apps = false,
    this.inputs = false,
    this.infrared = false,
  });

  final Set<RemoteKey> keys;
  final bool text;
  final bool apps;
  final bool inputs;
  final bool infrared;
}

final class ConnectionNeedsPairing extends DeviceConnection {
  const new({this.onDevice = false});

  final bool onDevice;
}

final class ConnectionDebuggingOff extends DeviceConnection {
  const new();
}

final class ConnectionControlDisabled extends DeviceConnection {
  const new();
}

final class ConnectionAsleep extends DeviceConnection {
  const new({this.canWake = false});

  final bool canWake;
}

final class ConnectionUnreachable extends DeviceConnection {
  const new({this.canWake = false});

  final bool canWake;
}
