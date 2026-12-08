use brick_engine::{Command, CommandError};

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Rejection {
    InvalidName,
    InvalidAddress,
    NotLocalAddress,
    InvalidHardwareAddress,
    UnknownFamily,
    Duplicate,
    NotFound,
}

const ALL: [Rejection; 7] = [
    Rejection::InvalidName,
    Rejection::InvalidAddress,
    Rejection::NotLocalAddress,
    Rejection::InvalidHardwareAddress,
    Rejection::UnknownFamily,
    Rejection::Duplicate,
    Rejection::NotFound,
];

impl Rejection {
    pub fn code(self) -> &'static str {
        match self {
            Self::InvalidName => "remote.invalid_name",
            Self::InvalidAddress => "remote.invalid_address",
            Self::NotLocalAddress => "remote.not_local_address",
            Self::InvalidHardwareAddress => "remote.invalid_hardware_address",
            Self::UnknownFamily => "remote.unknown_family",
            Self::Duplicate => "remote.duplicate",
            Self::NotFound => "remote.not_found",
        }
    }

    pub fn from_code(code: &str) -> Option<Self> {
        ALL.into_iter().find(|rejection| rejection.code() == code)
    }

    pub fn error<C: Command>(self) -> CommandError {
        CommandError::invalid::<C>(self.code())
    }
}
