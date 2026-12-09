mod address;
pub mod api;
mod bridge;
mod bridge_key;
mod bundled;
mod compat;
mod content;
mod control;
mod data;
mod devices;
mod discovery;
mod hold;
mod infrared;
mod layouts;
#[allow(
    unsafe_code,
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::panic,
    clippy::unreachable,
    clippy::unimplemented,
    clippy::wildcard_imports,
    clippy::cognitive_complexity
)]
#[rustfmt::skip]
mod frb_generated;
mod rejection;
mod schema;
mod sleep;
mod sony;
mod wake;

pub use devices::{MAX_DEVICE_NAME_CHARS, NETWORK_FAMILIES};
pub use layouts::LAYOUT_BASES;
pub use schema::REMOTE_SCHEMA;
