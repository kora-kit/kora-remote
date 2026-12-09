import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'key_layout.freezed.dart';

enum LayoutBase {
  full('full'),
  compact('compact'),
  media('media');

  new(this.id);

  final String id;

  static LayoutBase fromId(String id) {
    for (final base in values) {
      if (base.id == id) return base;
    }
    return full;
  }
}

const List<RemoteKey> _direction = [
  RemoteKey.up,
  RemoteKey.down,
  RemoteKey.left,
  RemoteKey.right,
  RemoteKey.select,
];

const List<RemoteKey> _volume = [
  RemoteKey.volumeDown,
  RemoteKey.mute,
  RemoteKey.volumeUp,
];

const List<RemoteKey> _media = [
  RemoteKey.previous,
  RemoteKey.rewind,
  RemoteKey.play,
  RemoteKey.pause,
  RemoteKey.playPause,
  RemoteKey.stop,
  RemoteKey.fastForward,
  RemoteKey.next,
];

const List<RemoteKey> _numbers = [
  RemoteKey.digit1,
  RemoteKey.digit2,
  RemoteKey.digit3,
  RemoteKey.digit4,
  RemoteKey.digit5,
  RemoteKey.digit6,
  RemoteKey.digit7,
  RemoteKey.digit8,
  RemoteKey.digit9,
  RemoteKey.digit0,
  RemoteKey.channelDown,
  RemoteKey.channelUp,
];

const Map<LayoutBase, List<RemoteKey>> baseKeys = {
  LayoutBase.full: [
    ..._direction,
    RemoteKey.powerToggle,
    RemoteKey.powerOn,
    RemoteKey.powerOff,
    RemoteKey.back,
    RemoteKey.home,
    RemoteKey.menu,
    RemoteKey.info,
    RemoteKey.input,
    RemoteKey.captions,
    ..._volume,
    ..._media,
    ..._numbers,
    RemoteKey.red,
    RemoteKey.green,
    RemoteKey.yellow,
    RemoteKey.blue,
  ],
  LayoutBase.compact: [
    ..._direction,
    RemoteKey.powerToggle,
    RemoteKey.powerOn,
    RemoteKey.powerOff,
    RemoteKey.back,
    RemoteKey.home,
    ..._volume,
    RemoteKey.playPause,
    RemoteKey.channelDown,
    RemoteKey.channelUp,
  ],
  LayoutBase.media: [
    ..._direction,
    RemoteKey.powerToggle,
    RemoteKey.back,
    RemoteKey.home,
    ..._media,
    ..._volume,
  ],
};

@freezed
abstract class KeyLayout with _$KeyLayout {
  const factory({
    @Default(LayoutBase.full) LayoutBase base,
    @Default(<RemoteKey>[]) List<RemoteKey> keys,
    @Default(<RemoteKey>{}) Set<RemoteKey> hidden,
  }) = _KeyLayout;
}

extension KeyArrangement on KeyLayout {
  List<RemoteKey> arrange(Set<RemoteKey> supported) {
    final shown = <RemoteKey>[];
    for (final key in [...keys, ...?baseKeys[base]]) {
      if (supported.contains(key) &&
          !hidden.contains(key) &&
          !shown.contains(key)) {
        shown.add(key);
      }
    }
    return shown;
  }
}
