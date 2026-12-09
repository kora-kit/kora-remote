import 'dart:async';

import 'package:brick_remote/features/devices/data/devices_providers.dart';
import 'package:brick_remote/features/devices/domain/discovery.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'discovery_controller.g.dart';

@riverpod
class DiscoveryController extends _$DiscoveryController {
  StreamSubscription<DiscoveryEvent>? _subscription;

  @override
  DiscoveryState build() {
    final repository = ref.watch(devicesRepositoryProvider);
    ref.onDispose(() {
      unawaited(_subscription?.cancel());
      unawaited(repository.stopDiscovery());
    });
    _listen();
    return const DiscoveryState();
  }

  void _listen() {
    unawaited(_subscription?.cancel());
    _subscription = ref
        .read(devicesRepositoryProvider)
        .discover()
        .listen(_apply);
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

  void restart() {
    state = const DiscoveryState();
    _listen();
  }

  Future<void> stop() => ref.read(devicesRepositoryProvider).stopDiscovery();
}
