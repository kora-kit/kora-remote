import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'discovery.freezed.dart';

@freezed
abstract class Candidate with _$Candidate {
  const factory({
    required String identity,
    required String address,
    required String name,
    required bool saved,
    @Default('sony-bravia') String family,
  }) = _Candidate;
}

sealed class DiscoveryEvent {
  const new();
}

final class CandidateFound extends DiscoveryEvent {
  const new(this.candidate);

  final Candidate candidate;
}

final class DiscoveryFinished extends DiscoveryEvent {
  const new({required this.others, required this.limitReached});

  final int others;
  final bool limitReached;
}

final class DiscoveryFailed extends DiscoveryEvent {
  const new(this.failure);

  final DeviceFailure failure;
}

@freezed
abstract class DiscoveryState with _$DiscoveryState {
  const factory({
    @Default(<Candidate>[]) List<Candidate> candidates,
    @Default(true) bool searching,
    @Default(false) bool askPermission,
    @Default(0) int others,
    @Default(false) bool limitReached,
    DeviceFailure? failure,
  }) = _DiscoveryState;
}
