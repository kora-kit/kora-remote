ALTER TABLE remote_devices ADD COLUMN port INTEGER CHECK (port BETWEEN 1 AND 65535);

CREATE TABLE remote_bridge_keys (
    id INTEGER PRIMARY KEY NOT NULL CHECK (id = 1),
    private_key BLOB NOT NULL CHECK (length(private_key) BETWEEN 1 AND 4096),
    created_at INTEGER NOT NULL
) STRICT;
