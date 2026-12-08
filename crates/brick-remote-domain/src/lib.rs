mod address;
pub mod api;
mod devices;
#[allow(
    unsafe_code,
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::panic,
    clippy::unreachable,
    clippy::wildcard_imports,
    clippy::cognitive_complexity
)]
#[rustfmt::skip]
mod frb_generated;
mod rejection;
mod schema;

pub use devices::{MAX_DEVICE_NAME_CHARS, NETWORK_FAMILIES};
pub use schema::REMOTE_SCHEMA;
