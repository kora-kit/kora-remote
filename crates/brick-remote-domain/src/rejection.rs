use brick_engine::{Command, CommandError};

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Rejection {
    InvalidName,
    InvalidAddress,
    NotLocalAddress,
    InvalidHardwareAddress,
    InvalidSecret,
    UnknownFamily,
    UnknownKey,
    Duplicate,
    NotFound,
    Unreachable,
    NotIdentified,
    WrongSecret,
    ControlDisabled,
    NotPaired,
    UnsupportedKey,
    Unsupported,
    Asleep,
    Rejected,
    Timeout,
    NoTextField,
    InvalidText,
    LaunchFailed,
    NotHeld,
    NotListed,
    NoHardwareAddress,
    NoLocalNetwork,
    LocalNetworkDenied,
    MulticastUnavailable,
    NoEmitter,
    NoSendableCodes,
    CarrierOutOfRange,
    PatternTooLong,
    UnsupportedProtocol,
    EmitterUnavailable,
    InvalidLayout,
    InvalidTime,
    NoTimer,
    NotApproved,
    ProtocolError,
    PairWithCode,
    UnsupportedCharacter,
    DebuggingOff,
    NoBundledSets,
}

const ALL: [Rejection; 43] = [
    Rejection::InvalidName,
    Rejection::InvalidAddress,
    Rejection::NotLocalAddress,
    Rejection::InvalidHardwareAddress,
    Rejection::InvalidSecret,
    Rejection::UnknownFamily,
    Rejection::UnknownKey,
    Rejection::Duplicate,
    Rejection::NotFound,
    Rejection::Unreachable,
    Rejection::NotIdentified,
    Rejection::WrongSecret,
    Rejection::ControlDisabled,
    Rejection::NotPaired,
    Rejection::UnsupportedKey,
    Rejection::Unsupported,
    Rejection::Asleep,
    Rejection::Rejected,
    Rejection::Timeout,
    Rejection::NoTextField,
    Rejection::InvalidText,
    Rejection::LaunchFailed,
    Rejection::NotHeld,
    Rejection::NotListed,
    Rejection::NoHardwareAddress,
    Rejection::NoLocalNetwork,
    Rejection::LocalNetworkDenied,
    Rejection::MulticastUnavailable,
    Rejection::NoEmitter,
    Rejection::NoSendableCodes,
    Rejection::CarrierOutOfRange,
    Rejection::PatternTooLong,
    Rejection::UnsupportedProtocol,
    Rejection::EmitterUnavailable,
    Rejection::InvalidLayout,
    Rejection::InvalidTime,
    Rejection::NoTimer,
    Rejection::NotApproved,
    Rejection::ProtocolError,
    Rejection::PairWithCode,
    Rejection::UnsupportedCharacter,
    Rejection::DebuggingOff,
    Rejection::NoBundledSets,
];

impl Rejection {
    pub fn code(self) -> &'static str {
        match self {
            Self::InvalidName => "remote.invalid_name",
            Self::InvalidAddress => "remote.invalid_address",
            Self::NotLocalAddress => "remote.not_local_address",
            Self::InvalidHardwareAddress => "remote.invalid_hardware_address",
            Self::InvalidSecret => "remote.invalid_secret",
            Self::UnknownFamily => "remote.unknown_family",
            Self::UnknownKey => "remote.unknown_key",
            Self::Duplicate => "remote.duplicate",
            Self::NotFound => "remote.not_found",
            Self::Unreachable => "remote.unreachable",
            Self::NotIdentified => "remote.not_identified",
            Self::WrongSecret => "remote.wrong_secret",
            Self::ControlDisabled => "remote.control_disabled",
            Self::NotPaired => "remote.not_paired",
            Self::UnsupportedKey => "remote.unsupported_key",
            Self::Unsupported => "remote.unsupported",
            Self::Asleep => "remote.asleep",
            Self::Rejected => "remote.rejected",
            Self::Timeout => "remote.timeout",
            Self::NoTextField => "remote.no_text_field",
            Self::InvalidText => "remote.invalid_text",
            Self::LaunchFailed => "remote.launch_failed",
            Self::NotHeld => "remote.not_held",
            Self::NotListed => "remote.not_listed",
            Self::NoHardwareAddress => "remote.no_hardware_address",
            Self::NoLocalNetwork => "remote.no_local_network",
            Self::LocalNetworkDenied => "remote.local_network_denied",
            Self::MulticastUnavailable => "remote.multicast_unavailable",
            Self::NoEmitter => "remote.no_emitter",
            Self::NoSendableCodes => "remote.no_sendable_codes",
            Self::CarrierOutOfRange => "remote.carrier_out_of_range",
            Self::PatternTooLong => "remote.pattern_too_long",
            Self::UnsupportedProtocol => "remote.unsupported_protocol",
            Self::EmitterUnavailable => "remote.emitter_unavailable",
            Self::InvalidLayout => "remote.invalid_layout",
            Self::InvalidTime => "remote.invalid_time",
            Self::NoTimer => "remote.no_timer",
            Self::NotApproved => "remote.not_approved",
            Self::ProtocolError => "remote.protocol_error",
            Self::PairWithCode => "remote.pair_with_code",
            Self::UnsupportedCharacter => "remote.unsupported_character",
            Self::DebuggingOff => "remote.debugging_off",
            Self::NoBundledSets => "remote.no_bundled_sets",
        }
    }

    pub fn from_code(code: &str) -> Option<Self> {
        ALL.into_iter().find(|rejection| rejection.code() == code)
    }

    fn is_input(self) -> bool {
        matches!(
            self,
            Self::InvalidName
                | Self::InvalidAddress
                | Self::NotLocalAddress
                | Self::InvalidHardwareAddress
                | Self::InvalidSecret
                | Self::UnknownFamily
                | Self::UnknownKey
                | Self::Duplicate
                | Self::NotFound
                | Self::InvalidText
                | Self::NotListed
                | Self::InvalidLayout
                | Self::InvalidTime
                | Self::NoTimer
                | Self::UnsupportedCharacter
        )
    }

    pub fn error<C: Command>(self) -> CommandError {
        if self.is_input() {
            CommandError::invalid::<C>(self.code())
        } else {
            CommandError::failed::<C>(self.code())
        }
    }
}
