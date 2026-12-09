import 'package:brick_remote/features/devices/domain/remote_key.dart';

const List<RemoteKey> controlKeys = [
  RemoteKey.powerToggle,
  RemoteKey.volumeDown,
  RemoteKey.volumeUp,
  RemoteKey.mute,
  RemoteKey.playPause,
];

const _scheme = 'brickremote';
const _press = 'press';

Uri controlPress(RemoteKey key) =>
    Uri(scheme: _scheme, host: _press, queryParameters: {'key': key.id});

RemoteKey? pressedKey(Uri? uri) {
  if (uri == null || uri.scheme != _scheme || uri.host != _press) return null;
  final key = RemoteKey.fromId(uri.queryParameters['key'] ?? '');
  return controlKeys.contains(key) ? key : null;
}

final class ControlView {
  const new({required this.title, required this.keys, this.status});

  final String title;
  final Set<RemoteKey> keys;
  final String? status;
}

abstract interface class ControlSurface {
  Future<void> show(ControlView view);

  Future<ControlView?> current();
}
