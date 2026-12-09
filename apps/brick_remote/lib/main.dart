import 'package:brick_remote/app/app.dart';
import 'package:brick_remote/app/control_entry.dart';
import 'package:brick_remote/features/controls/data/home_widget_surface.dart';
import 'package:brick_remote/src/rust/frb_generated.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  await HomeWidgetSurface.listen(pressFromControl);
  runApp(const ProviderScope(child: BrickRemoteApp()));
}
