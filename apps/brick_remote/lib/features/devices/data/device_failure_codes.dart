import 'package:brick_remote/features/devices/domain/device_failure.dart';

DeviceFailure toDeviceFailure(String code) {
  final kind = switch (code) {
    'storage.wrong_key' || 'storage.invalid_key' => DeviceFailureKind.locked,
    'storage.database_newer' => DeviceFailureKind.newerData,
    'remote.invalid_name' => DeviceFailureKind.invalidName,
    'remote.invalid_address' => DeviceFailureKind.invalidAddress,
    'remote.not_local_address' => DeviceFailureKind.notLocalAddress,
    'remote.duplicate' => DeviceFailureKind.duplicate,
    'remote.not_found' => DeviceFailureKind.notFound,
    'remote.unreachable' => DeviceFailureKind.unreachable,
    'remote.not_identified' => DeviceFailureKind.notIdentified,
    'remote.invalid_secret' => DeviceFailureKind.invalidSecret,
    'remote.wrong_secret' => DeviceFailureKind.wrongSecret,
    'remote.control_disabled' => DeviceFailureKind.controlDisabled,
    'remote.not_paired' => DeviceFailureKind.notPaired,
    'remote.unsupported_key' ||
    'remote.unsupported' => DeviceFailureKind.unsupportedKey,
    'remote.asleep' => DeviceFailureKind.asleep,
    'remote.timeout' => DeviceFailureKind.timeout,
    'remote.rejected' => DeviceFailureKind.rejected,
    'remote.no_text_field' => DeviceFailureKind.noTextField,
    'remote.invalid_text' => DeviceFailureKind.invalidText,
    'remote.launch_failed' => DeviceFailureKind.launchFailed,
    'remote.not_listed' => DeviceFailureKind.notListed,
    'remote.invalid_layout' => DeviceFailureKind.invalidLayout,
    'remote.not_held' => DeviceFailureKind.notHeld,
    'remote.no_hardware_address' => DeviceFailureKind.noHardwareAddress,
    'remote.no_local_network' => DeviceFailureKind.noLocalNetwork,
    'remote.local_network_denied' => DeviceFailureKind.localNetworkDenied,
    'remote.multicast_unavailable' => DeviceFailureKind.multicastUnavailable,
    'remote.no_emitter' => DeviceFailureKind.noEmitter,
    'remote.no_sendable_codes' => DeviceFailureKind.noSendableCodes,
    'remote.carrier_out_of_range' => DeviceFailureKind.carrierOutOfRange,
    'remote.pattern_too_long' => DeviceFailureKind.patternTooLong,
    'remote.unsupported_protocol' => DeviceFailureKind.unsupportedProtocol,
    'remote.emitter_unavailable' => DeviceFailureKind.emitterUnavailable,
    'remote.transmit_failed' => DeviceFailureKind.transmitFailed,
    _ => null,
  };
  return kind == null ? DeviceUnexpected(code) : DeviceKnownFailure(kind);
}
