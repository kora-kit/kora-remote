import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';

sealed class NumberCodeCheck {
  const new();
}

final class NumberCodeReady extends NumberCodeCheck {
  const new({required this.carrierHz, this.unsendable});

  final int carrierHz;
  final DeviceFailureKind? unsendable;
}

final class NumberCodeInvalid extends NumberCodeCheck {
  const new(this.word);

  final int word;
}

final class NumberCodeUnsupported extends NumberCodeCheck {
  const new();
}

final class EnteredCode {
  const new({required this.key, required this.text, this.unsendable});

  final RemoteKey key;
  final String text;
  final DeviceFailureKind? unsendable;
}
