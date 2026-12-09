import 'dart:async';

import 'package:brick_remote/features/data/presentation/data_screen.dart';
import 'package:brick_remote/features/data/presentation/privacy_screen.dart';
import 'package:brick_remote/features/devices/data/devices_providers.dart';
import 'package:brick_remote/features/devices/presentation/bridge_setup_screen.dart';
import 'package:brick_remote/features/devices/presentation/devices_screen.dart';
import 'package:brick_remote/features/devices/presentation/layout_screen.dart';
import 'package:brick_remote/features/devices/presentation/remote_screen.dart';
import 'package:brick_remote/features/infrared/presentation/infrared_setup_screen.dart';
import 'package:brick_remote/features/infrared/presentation/number_codes_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const _remote = '/remote/:id';
  static const _layout = 'layout';
  static const infraredSetup = '/infrared';
  static const numberCodes = '/infrared/codes';
  static const bridgeSetup = '/bridge';
  static const settings = '/settings';
  static const privacy = '/settings/privacy';

  static String remote(String id) => '/remote/${Uri.encodeComponent(id)}';

  static String layout(String id) => '${remote(id)}/$_layout';
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(routes: _routes);
  ref.onDispose(router.dispose);
  unawaited(_openLastUsed(ref, router));
  return router;
}

Future<void> _openLastUsed(Ref ref, GoRouter router) async {
  final id = await ref.read(devicesRepositoryProvider).lastUsed();
  final atHome =
      router.routerDelegate.currentConfiguration.uri.path == AppRoutes.home;
  if (id != null && ref.mounted && atHome) {
    unawaited(router.push<void>(AppRoutes.remote(id)));
  }
}

final List<RouteBase> _routes = [
  GoRoute(
    path: AppRoutes.home,
    builder: (context, state) => const DevicesScreen(),
  ),
  GoRoute(
    path: AppRoutes._remote,
    builder: (context, state) =>
        RemoteScreen(deviceId: state.pathParameters['id'] ?? ''),
    routes: [
      GoRoute(
        path: AppRoutes._layout,
        builder: (context, state) =>
            LayoutScreen(deviceId: state.pathParameters['id'] ?? ''),
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.settings,
    builder: (context, state) => const DataScreen(),
  ),
  GoRoute(
    path: AppRoutes.privacy,
    builder: (context, state) => const PrivacyScreen(),
  ),
  GoRoute(
    path: AppRoutes.infraredSetup,
    builder: (context, state) => const InfraredSetupScreen(),
  ),
  GoRoute(
    path: AppRoutes.numberCodes,
    builder: (context, state) => const NumberCodesScreen(),
  ),
  GoRoute(
    path: AppRoutes.bridgeSetup,
    builder: (context, state) => const BridgeSetupScreen(),
  ),
];
