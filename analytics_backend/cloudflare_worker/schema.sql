CREATE TABLE IF NOT EXISTS installations (
  install_hash TEXT PRIMARY KEY,
  platform TEXT NOT NULL,
  first_build TEXT NOT NULL,
  country_code TEXT NOT NULL DEFAULT 'XX',
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS events (
  event_id TEXT PRIMARY KEY,
  kind TEXT NOT NULL CHECK (kind IN ('install', 'session', 'play')),
  install_hash TEXT NOT NULL,
  platform TEXT NOT NULL,
  build TEXT NOT NULL,
  country_code TEXT NOT NULL DEFAULT 'XX',
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS events_created_at_idx ON events(created_at);
CREATE INDEX IF NOT EXISTS events_kind_idx ON events(kind);
CREATE INDEX IF NOT EXISTS events_country_code_idx ON events(country_code);
