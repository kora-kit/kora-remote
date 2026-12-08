CREATE TABLE remote_ir_code_sets (
    id TEXT PRIMARY KEY NOT NULL,
    name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 60),
    device_kind TEXT NOT NULL CHECK (length(device_kind) BETWEEN 1 AND 40),
    source TEXT NOT NULL CHECK (length(source) <= 2000),
    licence TEXT NOT NULL CHECK (length(licence) <= 2000),
    file_schema_version INTEGER NOT NULL CHECK (file_schema_version >= 1),
    imported_at INTEGER NOT NULL
) STRICT;

CREATE TABLE remote_ir_codes (
    id TEXT PRIMARY KEY NOT NULL,
    code_set_id TEXT NOT NULL REFERENCES remote_ir_code_sets (id) ON DELETE CASCADE,
    key TEXT NOT NULL CHECK (length(key) BETWEEN 1 AND 40),
    protocol TEXT NOT NULL CHECK (length(protocol) BETWEEN 1 AND 40),
    address INTEGER CHECK (address >= 0),
    command INTEGER CHECK (command >= 0),
    carrier_hz INTEGER NOT NULL CHECK (carrier_hz BETWEEN 1 AND 1000000),
    raw_pattern TEXT,
    CHECK ((protocol = 'raw') = (raw_pattern IS NOT NULL)),
    CHECK (protocol = 'raw' OR (address IS NOT NULL AND command IS NOT NULL))
) STRICT;

CREATE UNIQUE INDEX remote_ir_codes_key ON remote_ir_codes (code_set_id, key);

CREATE TABLE remote_devices (
    id TEXT PRIMARY KEY NOT NULL,
    name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 60),
    transport TEXT NOT NULL CHECK (transport IN ('network', 'infrared')),
    family TEXT NOT NULL CHECK (length(family) BETWEEN 1 AND 40),
    address TEXT CHECK (length(address) BETWEEN 1 AND 253),
    stable_identity TEXT CHECK (length(stable_identity) BETWEEN 1 AND 256),
    hardware_address TEXT CHECK (length(hardware_address) = 17),
    ir_code_set_id TEXT REFERENCES remote_ir_code_sets (id) ON DELETE RESTRICT,
    capabilities TEXT NOT NULL DEFAULT '[]',
    last_opened_at INTEGER,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    CHECK ((transport = 'network') = (address IS NOT NULL)),
    CHECK ((transport = 'infrared') = (ir_code_set_id IS NOT NULL)),
    CHECK (transport = 'network' OR (stable_identity IS NULL AND hardware_address IS NULL))
) STRICT;

CREATE UNIQUE INDEX remote_devices_identity ON remote_devices (family, stable_identity)
    WHERE stable_identity IS NOT NULL;

CREATE UNIQUE INDEX remote_devices_address ON remote_devices (family, address)
    WHERE stable_identity IS NULL AND address IS NOT NULL;

CREATE INDEX remote_devices_last_opened ON remote_devices (last_opened_at)
    WHERE last_opened_at IS NOT NULL;

CREATE INDEX remote_devices_code_set ON remote_devices (ir_code_set_id)
    WHERE ir_code_set_id IS NOT NULL;

CREATE TABLE remote_pairings (
    device_id TEXT PRIMARY KEY NOT NULL REFERENCES remote_devices (id) ON DELETE CASCADE,
    secret TEXT NOT NULL CHECK (length(secret) BETWEEN 1 AND 128),
    created_at INTEGER NOT NULL
) STRICT;

CREATE TABLE remote_layouts (
    device_id TEXT PRIMARY KEY NOT NULL REFERENCES remote_devices (id) ON DELETE CASCADE,
    keys TEXT NOT NULL,
    version INTEGER NOT NULL CHECK (version >= 1),
    updated_at INTEGER NOT NULL
) STRICT;
