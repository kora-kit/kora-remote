import 'dart:async';

import 'package:brick_remote/features/devices/data/devices_providers.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/discovery.dart';
import 'package:brick_remote/features/devices/domain/local_network.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'discovery_controller.g.dart';

const _denied = DeviceKnownFailure(DeviceFailureKind.localNetworkDenied);

@riverpod
class DiscoveryController extends _$DiscoveryController {
  StreamSubscription<DiscoveryEvent>? _subscription;

  @override
  DiscoveryState build() {
    final repository = ref.watch(devicesRepositoryProvider);
    final network = ref.watch(localNetworkProvider);
    ref.onDispose(() {
      unawaited(_subscription?.cancel());
      unawaited(repository.stopDiscovery());
      unawaited(network.endSearch());
    });
    unawaited(_start());
    return const DiscoveryState();
  }

  LocalNetwork get _network => ref.read(localNetworkProvider);

  Future<void> _start() async {
    final access = await _network.access();
    if (!ref.mounted) return;
    switch (access) {
      case NetworkAccess.ask:
        state = const DiscoveryState(searching: false, askPermission: true);
      case NetworkAccess.denied:
        state = const DiscoveryState(searching: false, failure: _denied);
      case NetworkAccess.notRequired || NetworkAccess.granted:
        await _search();
    }
  }

  Future<void> _search() async {
    state = const DiscoveryState();
    await _network.beginSearch();
    if (!ref.mounted) return;
    unawaited(_subscription?.cancel());
    _subscription = ref
        .read(devicesRepositoryProvider)
        .discover()
        .listen(_apply, onDone: () => unawaited(_network.endSearch()));
  }

  void _apply(DiscoveryEvent event) {
    state = switch (event) {
      CandidateFound(:final candidate) => state.copyWith(
        candidates: [...state.candidates, candidate],
      ),
      DiscoveryFinished(:final others, :final limitReached) => state.copyWith(
        searching: false,
        others: others,
        limitReached: limitReached,
      ),
      DiscoveryFailed(:final failure) => state.copyWith(
        searching: false,
        failure: failure,
      ),
    };
  }

  Future<void> allow() async {
    final access = await _network.request();
    if (!ref.mounted) return;
    if (access.allowed) {
      await _search();
    } else {
      state = const DiscoveryState(searching: false, failure: _denied);
    }
  }

  Future<void> openSettings() => _network.openSettings();

  void restart() => unawaited(_start());

  Future<void> stop() => ref.read(devicesRepositoryProvider).stopDiscovery();
}
