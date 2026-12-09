CREATE TABLE remote_ir_codes_next (
    id TEXT PRIMARY KEY NOT NULL,
    code_set_id TEXT NOT NULL REFERENCES remote_ir_code_sets (id) ON DELETE CASCADE,
    key TEXT NOT NULL CHECK (length(key) BETWEEN 1 AND 40),
    protocol TEXT NOT NULL CHECK (length(protocol) BETWEEN 1 AND 40),
    address INTEGER CHECK (address >= 0),
    command INTEGER CHECK (command >= 0),
    carrier_hz INTEGER NOT NULL CHECK (carrier_hz BETWEEN 1 AND 5000000),
    raw_pattern TEXT,
    pronto TEXT CHECK (length(pronto) BETWEEN 19 AND 2579),
    CHECK ((protocol = 'raw') = (raw_pattern IS NOT NULL)),
    CHECK ((protocol = 'pronto') = (pronto IS NOT NULL)),
    CHECK (protocol IN ('raw', 'pronto') OR (address IS NOT NULL AND command IS NOT NULL))
) STRICT;

INSERT INTO remote_ir_codes_next (id, code_set_id, key, protocol, address, command, carrier_hz, raw_pattern)
    SELECT id, code_set_id, key, protocol, address, command, carrier_hz, raw_pattern FROM remote_ir_codes;

DROP TABLE remote_ir_codes;

ALTER TABLE remote_ir_codes_next RENAME TO remote_ir_codes;

CREATE UNIQUE INDEX remote_ir_codes_key ON remote_ir_codes (code_set_id, key);
