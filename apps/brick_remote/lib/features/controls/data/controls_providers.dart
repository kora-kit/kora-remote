import 'package:brick_remote/features/controls/data/home_widget_surface.dart';
import 'package:brick_remote/features/controls/domain/outside_control.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'controls_providers.g.dart';

@Riverpod(keepAlive: true)
ControlSurface controlSurface(Ref ref) => const HomeWidgetSurface();
