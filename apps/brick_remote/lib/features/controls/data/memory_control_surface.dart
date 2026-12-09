import 'package:brick_remote/features/controls/domain/outside_control.dart';

class MemoryControlSurface implements ControlSurface {
  final List<ControlView> shown = [];

  @override
  Future<void> show(ControlView view) async => shown.add(view);

  @override
  Future<ControlView?> current() async => shown.isEmpty ? null : shown.last;
}
