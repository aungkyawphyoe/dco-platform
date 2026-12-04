CREATE TABLE IF NOT EXISTS route_templates (
  id uuid PRIMARY KEY,
  org_id uuid NOT NULL REFERENCES organizations(id),
  plan jsonb NOT NULL,
  revision integer NOT NULL DEFAULT 1,
  archived boolean NOT NULL DEFAULT false
);
CREATE INDEX IF NOT EXISTS route_templates_org ON route_templates (org_id);
CREATE TABLE IF NOT EXISTS route_runs (
  id uuid PRIMARY KEY,
  org_id uuid NOT NULL REFERENCES organizations(id),
  vehicle_id uuid NOT NULL REFERENCES vehicles(id),
  ownership_period_id uuid NOT NULL REFERENCES vehicle_ownership_periods(id),
  template_id uuid NOT NULL REFERENCES route_templates(id),
  template_revision integer NOT NULL,
  plan jsonb NOT NULL,
  scheduled_at timestamptz NOT NULL,
  revision integer NOT NULL DEFAULT 1,
  driver_id uuid NOT NULL REFERENCES users(id),
  assignment_id uuid NOT NULL REFERENCES driver_assignments(id),
  state text NOT NULL DEFAULT 'published' CHECK (state IN ('published', 'started', 'completed', 'cancelled'))
);
CREATE INDEX IF NOT EXISTS route_runs_org_time ON route_runs(org_id, scheduled_at DESC);
CREATE INDEX IF NOT EXISTS route_runs_driver ON route_runs(org_id, driver_id, state);
CREATE TABLE IF NOT EXISTS route_events (
  id uuid PRIMARY KEY,
  run_id uuid NOT NULL REFERENCES route_runs(id),
  actor_id uuid NOT NULL REFERENCES users(id),
  run_revision integer NOT NULL,
  payload jsonb NOT NULL,
  event_at timestamptz NOT NULL,
  received_at timestamptz NOT NULL DEFAULT now(),
  status text NOT NULL DEFAULT 'accepted' CHECK (status IN ('accepted', 'review', 'rejected')),
  decision_by uuid REFERENCES users(id)
);
CREATE INDEX IF NOT EXISTS route_events_run ON route_events(run_id, received_at, id);
ALTER TABLE trips ADD COLUMN IF NOT EXISTS route_run_id uuid REFERENCES route_runs(id);
ALTER TABLE trips ADD COLUMN IF NOT EXISTS route_run_revision integer;
ALTER TABLE trips ADD COLUMN IF NOT EXISTS voided_at timestamptz;
ALTER TABLE trips ADD COLUMN IF NOT EXISTS admin_corrected_by uuid REFERENCES users(id);
CREATE INDEX IF NOT EXISTS trips_route ON trips(route_run_id) WHERE route_run_id IS NOT NULL;
CREATE TABLE IF NOT EXISTS trip_amendments (
  id uuid PRIMARY KEY,
  trip_id uuid NOT NULL REFERENCES trips(id),
  actor_id uuid NOT NULL REFERENCES users(id),
  request jsonb NOT NULL,
  prior jsonb NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS trip_expense_links (
  trip_id uuid NOT NULL REFERENCES trips(id),
  kind text NOT NULL CHECK (kind IN ('fuel_log', 'expense')),
  source_id uuid NOT NULL,
  PRIMARY KEY (kind, source_id)
);
CREATE INDEX IF NOT EXISTS trip_expense_links_trip ON trip_expense_links(trip_id);
CREATE TABLE IF NOT EXISTS trip_track_batches (
  trip_id uuid NOT NULL REFERENCES trips(id),
  batch_id uuid NOT NULL,
  points jsonb NOT NULL,
  received_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (trip_id, batch_id)
);
CREATE TABLE IF NOT EXISTS trip_track_summaries (
  trip_id uuid PRIMARY KEY REFERENCES trips(id),
  distance_km double precision,
  complete boolean NOT NULL,
  point_count integer NOT NULL,
  batch_ids uuid[] NOT NULL,
  removed boolean NOT NULL DEFAULT false,
  expires_at timestamptz NOT NULL DEFAULT now() + interval '30 days'
);
