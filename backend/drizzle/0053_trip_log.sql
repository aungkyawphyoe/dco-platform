CREATE TABLE IF NOT EXISTS trips (
  id uuid PRIMARY KEY,
  vehicle_id uuid NOT NULL REFERENCES vehicles(id),
  ownership_period_id uuid NOT NULL REFERENCES vehicle_ownership_periods(id),
  org_id uuid REFERENCES organizations(id),
  created_by uuid NOT NULL REFERENCES users(id),
  destination text NOT NULL,
  purpose text NOT NULL CHECK (purpose IN ('personal', 'business', 'delivery', 'client_visit', 'inter_branch', 'other')),
  billable boolean,
  started_at timestamptz NOT NULL,
  ended_at timestamptz NOT NULL,
  start_odometer numeric(12, 1) NOT NULL CHECK (start_odometer >= 0),
  end_odometer numeric(12, 1) NOT NULL CHECK (end_odometer >= start_odometer),
  odometer_unit mileage_unit NOT NULL,
  revision integer NOT NULL DEFAULT 1,
  CHECK (ended_at > started_at)
);
CREATE INDEX IF NOT EXISTS trips_vehicle_time ON trips (vehicle_id, ended_at);
CREATE INDEX IF NOT EXISTS trips_org_time ON trips (org_id, started_at DESC, id);
CREATE INDEX IF NOT EXISTS trips_author_time ON trips (created_by, ended_at);
DROP TRIGGER IF EXISTS organization_change ON trips;
CREATE TRIGGER organization_change AFTER INSERT OR UPDATE OR DELETE ON trips
FOR EACH ROW EXECUTE FUNCTION track_organization_record('trip');
