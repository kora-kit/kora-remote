ALTER TABLE remote_layouts ADD COLUMN base TEXT NOT NULL DEFAULT 'full'
    CHECK (base IN ('full', 'compact', 'media'));

ALTER TABLE remote_layouts ADD COLUMN hidden TEXT NOT NULL DEFAULT '[]';
