ALTER TABLE trips
  ADD COLUMN IF NOT EXISTS origin text,
  ADD COLUMN IF NOT EXISTS driver_label text,
  ADD COLUMN IF NOT EXISTS note text;
