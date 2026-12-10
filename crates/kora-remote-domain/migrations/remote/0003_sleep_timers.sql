CREATE TABLE remote_sleep_timers (
    device_id TEXT PRIMARY KEY NOT NULL REFERENCES remote_devices (id) ON DELETE CASCADE,
    timer_id TEXT NOT NULL,
    ends_at_ms INTEGER NOT NULL CHECK (ends_at_ms >= 0),
    created_at INTEGER NOT NULL
) STRICT;
