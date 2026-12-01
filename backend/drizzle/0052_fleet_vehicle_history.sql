ALTER TABLE work_orders
  ADD COLUMN IF NOT EXISTS completed_service_record_id uuid REFERENCES service_records(id) ON DELETE SET NULL;

CREATE UNIQUE INDEX IF NOT EXISTS work_orders_completed_service_unique
  ON work_orders(completed_service_record_id);

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_attribute WHERE attrelid = 'fleet_incidents'::regclass
      AND attname = 'ownership_period_id' AND NOT attisdropped
  ) THEN
    ALTER TABLE fleet_incidents ADD COLUMN ownership_period_id uuid REFERENCES vehicle_ownership_periods(id);
    -- Use the submission time rather than the reported event time for attribution.
    UPDATE fleet_incidents incident
    SET ownership_period_id = period.id
    FROM vehicle_ownership_periods period
    WHERE period.org_id = incident.org_id
      AND period.vehicle_id = incident.vehicle_id
      AND incident.created_at >= period.started_at
      AND (period.ended_at IS NULL OR incident.created_at < period.ended_at)
      AND NOT EXISTS (
        SELECT 1 FROM vehicle_ownership_periods alternative
        WHERE alternative.org_id = incident.org_id
          AND alternative.vehicle_id = incident.vehicle_id
          AND alternative.id <> period.id
          AND incident.created_at >= alternative.started_at
          AND (alternative.ended_at IS NULL OR incident.created_at < alternative.ended_at)
      );
  END IF;
END $$;

CREATE INDEX IF NOT EXISTS fleet_incidents_ownership_period_idx
  ON fleet_incidents(ownership_period_id, vehicle_id);

DROP TRIGGER IF EXISTS attribute_ownership ON fleet_incidents;
CREATE TRIGGER attribute_ownership BEFORE INSERT OR UPDATE ON fleet_incidents
  FOR EACH ROW EXECUTE FUNCTION attribute_vehicle_record();
