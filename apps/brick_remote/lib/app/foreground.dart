import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'foreground.g.dart';

bool _visible(AppLifecycleState? state) =>
    state == null ||
    state == AppLifecycleState.resumed ||
    state == AppLifecycleState.inactive;

@Riverpod(keepAlive: true)
class AppForeground extends _$AppForeground {
  @override
  bool build() {
    final listener = AppLifecycleListener(
      onStateChange: (next) => state = _visible(next),
    );
    ref.onDispose(listener.dispose);
    return _visible(WidgetsBinding.instance.lifecycleState);
  }
}
