CREATE TABLE mobile_releases (
  platform text PRIMARY KEY CONSTRAINT mobile_release_platform CHECK (platform IN ('android', 'ios')),
  version text NOT NULL CONSTRAINT mobile_release_version CHECK (version ~ '^[0-9]{1,9}[.][0-9]{1,9}[.][0-9]{1,9}$'),
  app_store_url text CONSTRAINT mobile_release_store CHECK (platform = 'ios' OR app_store_url IS NULL),
  build_number integer NOT NULL CONSTRAINT mobile_release_build CHECK (build_number > 0)
);
