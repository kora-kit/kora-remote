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
        Migration {
            version: 4,
            name: "number_codes",
            sql: include_str!("../migrations/remote/0004_number_codes.sql"),
        },
        Migration {
            version: 5,
            name: "debugging_bridge",
            sql: include_str!("../migrations/remote/0005_debugging_bridge.sql"),
        },
    ],
    lock: include_str!("../migrations/remote/schema.lock"),
};
