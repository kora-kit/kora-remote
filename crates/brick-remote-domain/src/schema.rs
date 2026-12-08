use brick_engine::{Migration, SchemaSet};

pub const REMOTE_SCHEMA: SchemaSet = SchemaSet {
    namespace: "remote",
    migrations: &[Migration {
        version: 1,
        name: "devices",
        sql: include_str!("../migrations/remote/0001_devices.sql"),
    }],
    lock: include_str!("../migrations/remote/schema.lock"),
};
