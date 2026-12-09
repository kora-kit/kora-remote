import 'package:brick_remote/features/devices/presentation/devices_screen.dart';
import 'package:brick_remote/features/devices/presentation/remote_screen.dart';
import 'package:brick_remote/features/infrared/presentation/infrared_setup_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const _remote = '/remote/:id';
  static const infraredSetup = '/infrared';

  static String remote(String id) => '/remote/${Uri.encodeComponent(id)}';
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) => GoRouter(
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const DevicesScreen(),
    ),
    GoRoute(
      path: AppRoutes._remote,
      builder: (context, state) =>
          RemoteScreen(deviceId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: AppRoutes.infraredSetup,
      builder: (context, state) => const InfraredSetupScreen(),
    ),
  ],
);
