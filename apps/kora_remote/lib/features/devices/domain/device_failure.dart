enum DeviceFailureKind {
  locked,
  newerData,
  invalidName,
  invalidAddress,
  notLocalAddress,
  duplicate,
  notFound,
  unreachable,
  notIdentified,
  invalidSecret,
  wrongSecret,
  controlDisabled,
  notPaired,
  unsupportedKey,
  asleep,
  timeout,
  rejected,
  noTextField,
  invalidText,
  launchFailed,
  notListed,
  notHeld,
  noHardwareAddress,
  noLocalNetwork,
  localNetworkDenied,
  multicastUnavailable,
  noEmitter,
  noSendableCodes,
  carrierOutOfRange,
  patternTooLong,
  unsupportedProtocol,
  emitterUnavailable,
  transmitFailed,
  invalidLayout,
  notApproved,
  protocolError,
  pairWithCode,
  unsupportedCharacter,
  debuggingOff,
  noBundledSets,
}

sealed class DeviceFailure {
  const new();
}

final class DeviceKnownFailure extends DeviceFailure {
  const new(this.kind);

  final DeviceFailureKind kind;
}

final class DeviceUnexpected extends DeviceFailure {
  const new(this.code);

  final String code;
}
