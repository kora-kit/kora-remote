import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/l10n/app_localizations.dart';

extension DeviceFailureText on AppLocalizations {
  String deviceFailure(Object failure) => switch (failure) {
    DeviceKnownFailure(:final kind) => deviceFailureKind(kind),
    DeviceUnexpected(:final code) => failureUnexpected(code),
    _ => failureUnexpected('app'),
  };

  String deviceFailureKind(DeviceFailureKind kind) => switch (kind) {
    DeviceFailureKind.locked => failureLocked,
    DeviceFailureKind.newerData => failureNewerData,
    DeviceFailureKind.invalidName => failureInvalidName,
    DeviceFailureKind.invalidAddress => failureInvalidAddress,
    DeviceFailureKind.notLocalAddress => failureNotLocalAddress,
    DeviceFailureKind.duplicate => failureDuplicate,
    DeviceFailureKind.notFound => failureNotFound,
    DeviceFailureKind.unreachable => failureUnreachable,
    DeviceFailureKind.notIdentified => failureNotIdentified,
    DeviceFailureKind.invalidSecret => failureInvalidSecret,
    DeviceFailureKind.wrongSecret => failureWrongSecret,
    DeviceFailureKind.controlDisabled => failureControlDisabled,
    DeviceFailureKind.notPaired => failureNotPaired,
    DeviceFailureKind.unsupportedKey => failureUnsupportedKey,
    DeviceFailureKind.asleep => failureAsleep,
    DeviceFailureKind.timeout => failureTimeout,
    DeviceFailureKind.rejected => failureRejected,
    DeviceFailureKind.noTextField => failureNoTextField,
    DeviceFailureKind.invalidText => failureInvalidText,
    DeviceFailureKind.launchFailed => failureLaunchFailed,
    DeviceFailureKind.notListed => failureNotListed,
    DeviceFailureKind.notHeld => failureNotHeld,
    DeviceFailureKind.noHardwareAddress => failureNoHardwareAddress,
    DeviceFailureKind.noLocalNetwork => failureNoLocalNetwork,
    DeviceFailureKind.localNetworkDenied => failureLocalNetworkDenied,
    DeviceFailureKind.multicastUnavailable => failureMulticastUnavailable,
    DeviceFailureKind.noEmitter => failureNoEmitter,
    DeviceFailureKind.noSendableCodes => failureNoSendableCodes,
    DeviceFailureKind.carrierOutOfRange => failureCarrierOutOfRange,
    DeviceFailureKind.patternTooLong => failurePatternTooLong,
    DeviceFailureKind.unsupportedProtocol => failureUnsupportedProtocol,
    DeviceFailureKind.emitterUnavailable => failureEmitterUnavailable,
    DeviceFailureKind.transmitFailed => failureTransmitFailed,
    DeviceFailureKind.invalidLayout => failureInvalidLayout,
    DeviceFailureKind.notApproved => failureNotApproved,
    DeviceFailureKind.protocolError => failureProtocolError,
    DeviceFailureKind.pairWithCode => failurePairWithCode,
    DeviceFailureKind.unsupportedCharacter => failureUnsupportedCharacter,
    DeviceFailureKind.debuggingOff => failureDebuggingOff,
    DeviceFailureKind.noBundledSets => failureNoBundledSets,
  };
}
