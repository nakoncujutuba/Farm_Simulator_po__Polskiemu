ALTER TABLE installations
  ADD COLUMN country_code TEXT NOT NULL DEFAULT 'XX';

ALTER TABLE events
  ADD COLUMN country_code TEXT NOT NULL DEFAULT 'XX';

CREATE INDEX IF NOT EXISTS events_country_code_idx ON events(country_code);
