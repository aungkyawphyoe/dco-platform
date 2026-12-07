BEGIN;

CREATE TABLE IF NOT EXISTS erp_connections (
  id uuid PRIMARY KEY,
  org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  name text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  revoked_at timestamptz
);
CREATE INDEX IF NOT EXISTS erp_connections_org ON erp_connections(org_id);
CREATE TABLE IF NOT EXISTS erp_keys (
  id uuid PRIMARY KEY,
  connection_id uuid NOT NULL REFERENCES erp_connections(id) ON DELETE CASCADE,
  verifier text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL,
  last_used_at timestamptz,
  revoked_at timestamptz
);
CREATE INDEX IF NOT EXISTS erp_keys_connection ON erp_keys(connection_id);

CREATE TABLE IF NOT EXISTS erp_expense_heads (
  org_id uuid PRIMARY KEY REFERENCES organizations(id) ON DELETE CASCADE,
  position bigint NOT NULL
);
CREATE TABLE IF NOT EXISTS erp_expense_versions (
  org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  expense_id uuid NOT NULL,
  position bigint NOT NULL,
  expense jsonb,
  PRIMARY KEY (org_id, expense_id, position)
);
CREATE UNIQUE INDEX IF NOT EXISTS erp_expense_change_position
  ON erp_expense_versions(org_id, position) WHERE position > 0;

CREATE OR REPLACE FUNCTION erp_expense_payload(e expenses, p vehicle_ownership_periods)
RETURNS jsonb LANGUAGE sql STABLE AS $$
  SELECT jsonb_build_object(
    'id', e.id, 'incurred_on', e.incurred_on, 'category', e.category,
    'amount', e.amount::text, 'currency', to_jsonb(e)->>'currency',
    'vehicle', jsonb_build_object('id', e.vehicle_id, 'label', COALESCE(
      CASE WHEN p.ended_at IS NULL THEN (SELECT v.name FROM vehicles v WHERE v.id = e.vehicle_id) END,
      (SELECT t.vehicle->>'name' FROM analytics_tenures t
        WHERE t.org_id = p.org_id AND t.vehicle_id = e.vehicle_id
          AND t.ended_at IS NOT NULL AND t.ended_at = p.ended_at
        ORDER BY t.started_at DESC LIMIT 1),
      e.vehicle_id::text)),
    'source', CASE WHEN e.source_id IS NOT NULL AND e.source_kind IS NOT NULL THEN
      jsonb_build_object('type', e.source_kind, 'id', e.source_id) END
  );
$$;

CREATE OR REPLACE FUNCTION erp_capture_expense() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE old_org uuid; new_period vehicle_ownership_periods; next_position bigint; target uuid;
BEGIN
  IF TG_OP <> 'INSERT' THEN
    SELECT org_id INTO old_org FROM vehicle_ownership_periods
      WHERE id = OLD.ownership_period_id AND vehicle_id = OLD.vehicle_id;
  END IF;
  IF TG_OP <> 'DELETE' THEN
    SELECT * INTO new_period FROM vehicle_ownership_periods
      WHERE id = NEW.ownership_period_id AND vehicle_id = NEW.vehicle_id;
  END IF;

  -- Hold the organization head lock through commit so cursor order follows visibility.
  FOR target IN SELECT DISTINCT candidate FROM unnest(ARRAY[old_org, new_period.org_id]) AS candidate
    WHERE candidate IS NOT NULL ORDER BY candidate LOOP
    IF NOT EXISTS (SELECT 1 FROM organizations WHERE id = target) THEN CONTINUE; END IF;
    INSERT INTO erp_expense_heads(org_id, position) VALUES (target, 1)
      ON CONFLICT (org_id) DO UPDATE SET position = erp_expense_heads.position + 1
      RETURNING position INTO next_position;
    IF new_period.org_id = target THEN
      INSERT INTO erp_expense_versions VALUES (target, NEW.id, next_position, erp_expense_payload(NEW, new_period));
    ELSE
      INSERT INTO erp_expense_versions VALUES (target, OLD.id, next_position, NULL);
    END IF;
  END LOOP;
  RETURN NULL;
END;
$$;

-- Install capture and seed from the same write barrier. Existing cursor history stays intact on reapply.
LOCK TABLE expenses IN SHARE ROW EXCLUSIVE MODE;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'erp_expense_change' AND tgrelid = 'expenses'::regclass) THEN
    CREATE TRIGGER erp_expense_change AFTER INSERT OR UPDATE OR DELETE ON expenses
      FOR EACH ROW EXECUTE FUNCTION erp_capture_expense();
    INSERT INTO erp_expense_versions(org_id, expense_id, position, expense)
      SELECT p.org_id, e.id, 0, erp_expense_payload(e, p)
      FROM expenses e JOIN vehicle_ownership_periods p
        ON p.id = e.ownership_period_id AND p.vehicle_id = e.vehicle_id
      WHERE p.org_id IS NOT NULL;
  END IF;
END $$;

COMMIT;
