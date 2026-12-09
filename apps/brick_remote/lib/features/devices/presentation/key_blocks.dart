import 'package:brick_remote/features/devices/domain/remote_key.dart';

sealed class KeyBlock {
  const new();
}

final class DirectionBlock extends KeyBlock {
  const new(this.keys);

  final Set<RemoteKey> keys;
}

final class NumberBlock extends KeyBlock {
  const new(this.keys);

  final Set<RemoteKey> keys;
}

final class RowBlock extends KeyBlock {
  const new(this.keys);

  final List<RemoteKey> keys;
}

const List<List<RemoteKey?>> directionGrid = [
  [null, RemoteKey.up, null],
  [RemoteKey.left, RemoteKey.select, RemoteKey.right],
  [null, RemoteKey.down, null],
];

const List<List<RemoteKey?>> numberGrid = [
  [RemoteKey.digit1, RemoteKey.digit2, RemoteKey.digit3],
  [RemoteKey.digit4, RemoteKey.digit5, RemoteKey.digit6],
  [RemoteKey.digit7, RemoteKey.digit8, RemoteKey.digit9],
  [RemoteKey.channelDown, RemoteKey.digit0, RemoteKey.channelUp],
];

final Set<RemoteKey> _directionKeys = directionGrid
    .expand((row) => row)
    .nonNulls
    .toSet();
final Set<RemoteKey> _numberKeys = numberGrid
    .expand((row) => row)
    .nonNulls
    .toSet();

enum _Row { power, navigation, source, volume, media, colour }

_Row _row(RemoteKey key) => switch (key) {
  RemoteKey.powerToggle ||
  RemoteKey.powerOn ||
  RemoteKey.powerOff => _Row.power,
  RemoteKey.back ||
  RemoteKey.home ||
  RemoteKey.menu ||
  RemoteKey.info => _Row.navigation,
  RemoteKey.input || RemoteKey.captions => _Row.source,
  RemoteKey.volumeDown || RemoteKey.mute || RemoteKey.volumeUp => _Row.volume,
  RemoteKey.red ||
  RemoteKey.green ||
  RemoteKey.yellow ||
  RemoteKey.blue => _Row.colour,
  _ => _Row.media,
};

List<KeyBlock> keyBlocks(List<RemoteKey> shown) {
  final blocks = <KeyBlock>[];
  final directions = shown.where(_directionKeys.contains).toSet();
  final numbers = shown.where(_numberKeys.contains).toSet();
  List<RemoteKey>? row;
  for (final key in shown) {
    if (_directionKeys.contains(key)) {
      row = null;
      if (!blocks.any((block) => block is DirectionBlock)) {
        blocks.add(DirectionBlock(directions));
      }
    } else if (_numberKeys.contains(key)) {
      row = null;
      if (!blocks.any((block) => block is NumberBlock)) {
        blocks.add(NumberBlock(numbers));
      }
    } else if (row != null && _row(row.last) == _row(key)) {
      row.add(key);
    } else {
      row = [key];
      blocks.add(RowBlock(row));
    }
  }
  return blocks;
}
