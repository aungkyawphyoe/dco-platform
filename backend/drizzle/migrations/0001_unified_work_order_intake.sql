-- Legacy cases retain their existing review state. A snapshot is only available
-- for reports submitted after cutover, never reconstructed from edited text.
ALTER TABLE fleet_incidents
  ADD COLUMN severity work_order_urgency NOT NULL DEFAULT 'medium',
  ADD COLUMN original_report jsonb;

ALTER TABLE work_orders
  ADD COLUMN event_at timestamptz,
  ADD COLUMN severity work_order_urgency;

-- One submission key spans both destinations. A breakdown has both references.
CREATE TABLE fleet_issue_submissions (
  id uuid PRIMARY KEY,
  fingerprint text NOT NULL,
  incident_id uuid UNIQUE REFERENCES fleet_incidents(id) ON DELETE CASCADE,
  work_order_id uuid UNIQUE REFERENCES work_orders(id) ON DELETE CASCADE,
  CONSTRAINT fleet_issue_destination CHECK (
    (incident_id IS NOT NULL AND incident_id = id)
    OR (incident_id IS NULL AND work_order_id IS NOT NULL AND work_order_id = id)
  )
);

CREATE INDEX fleet_incident_history_idx ON audit_events
  ((detail->>'orgId'), (detail->>'incidentId'), at, id)
  WHERE detail ? 'incidentId';

CREATE INDEX fleet_repair_history_idx ON audit_events
  ((detail->>'orgId'), (detail->>'workOrderId'), at, id)
  WHERE action = 'fleet_work_order_changed';
