use brick_engine::{Migration, SchemaSet};

pub const REMOTE_SCHEMA: SchemaSet = SchemaSet {
    namespace: "remote",
    migrations: &[
        Migration {
            version: 1,
            name: "devices",
            sql: include_str!("../migrations/remote/0001_devices.sql"),
        },
        Migration {
            version: 2,
            name: "layout_choice",
            sql: include_str!("../migrations/remote/0002_layout_choice.sql"),
        },
        Migration {
            version: 3,
            name: "sleep_timers",
            sql: include_str!("../migrations/remote/0003_sleep_timers.sql"),
        },
    ],
    lock: include_str!("../migrations/remote/schema.lock"),
};
