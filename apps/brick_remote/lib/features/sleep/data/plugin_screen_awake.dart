import 'package:brick_remote/features/sleep/domain/screen_awake.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class PluginScreenAwake implements ScreenAwake {
  const new();

  @override
  Future<void> keep({required bool awake}) =>
      WakelockPlus.toggle(enable: awake);
}
