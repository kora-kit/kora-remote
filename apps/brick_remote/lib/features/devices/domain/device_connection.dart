import 'package:brick_remote/features/devices/domain/remote_key.dart';

sealed class DeviceConnection {
  const new();
}

final class ConnectionReady extends DeviceConnection {
  const new(this.keys);

  final Set<RemoteKey> keys;
}

final class ConnectionNeedsPairing extends DeviceConnection {
  const new();
}

final class ConnectionControlDisabled extends DeviceConnection {
  const new();
}

final class ConnectionAsleep extends DeviceConnection {
  const new();
}

final class ConnectionUnreachable extends DeviceConnection {
  const new();
}
