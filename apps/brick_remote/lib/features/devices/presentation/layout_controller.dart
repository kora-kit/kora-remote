import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/devices/data/devices_providers.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/key_layout.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'layout_controller.g.dart';

@riverpod
class LayoutController extends _$LayoutController {
  @override
  Future<KeyLayout> build(String deviceId) async =>
      switch (await ref.watch(layoutRepositoryProvider).show(deviceId)) {
        Ok(:final value) => value,
        Err() => const KeyLayout(),
      };

  KeyLayout get _current => state.value ?? const KeyLayout();

  Future<DeviceFailure?> _store(
    Future<Result<KeyLayout, DeviceFailure>> Function() work,
  ) async {
    final result = await work();
    if (!ref.mounted) return null;
    switch (result) {
      case Ok(:final value):
        state = AsyncData(value);
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  Future<DeviceFailure?> _save(KeyLayout layout) =>
      _store(() => ref.read(layoutRepositoryProvider).save(deviceId, layout));

  Future<DeviceFailure?> chooseBase(LayoutBase base) =>
      _save(_current.copyWith(base: base, keys: const []));

  Future<DeviceFailure?> move(RemoteKey key, int by, Set<RemoteKey> supported) {
    final keys = _current.arrange(supported);
    final from = keys.indexOf(key);
    final to = from + by;
    if (from < 0 || to < 0 || to >= keys.length) return Future.value();
    keys
      ..removeAt(from)
      ..insert(to, key);
    return _save(_current.copyWith(keys: keys));
  }

  Future<DeviceFailure?> hide(RemoteKey key) => _save(
    _current.copyWith(
      keys: [..._current.keys]..remove(key),
      hidden: {..._current.hidden, key},
    ),
  );

  Future<DeviceFailure?> show(RemoteKey key, Set<RemoteKey> supported) {
    final layout = _current.copyWith(hidden: {..._current.hidden}..remove(key));
    final keys = layout.arrange(supported);
    return _save(
      layout.copyWith(keys: keys.contains(key) ? keys : [...keys, key]),
    );
  }

  Future<DeviceFailure?> reset() =>
      _store(() => ref.read(layoutRepositoryProvider).reset(deviceId));
}
