import 'package:brick_remote/features/controls/data/home_widget_surface.dart';
import 'package:brick_remote/features/controls/presentation/outside_controls.dart';
import 'package:brick_remote/src/rust/frb_generated.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@pragma('vm:entry-point')
Future<void> pressFromControl(Uri? uri) async {
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  await HomeWidgetSurface.prepare();
  final container = ProviderContainer();
  try {
    await container.read(outsideControlsProvider).press(uri);
  } finally {
    container.dispose();
  }
}
