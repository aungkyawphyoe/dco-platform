BEGIN;

ALTER TABLE service_records ADD COLUMN IF NOT EXISTS is_reading boolean NOT NULL DEFAULT false;

DROP TRIGGER IF EXISTS organization_service_expense ON service_records;
DROP TRIGGER IF EXISTS organization_service_expense_delete ON service_records;
CREATE TRIGGER organization_service_expense AFTER INSERT OR UPDATE ON service_records
  FOR EACH ROW WHEN (NOT NEW.is_reading) EXECUTE FUNCTION maintain_organization_expense();
CREATE TRIGGER organization_service_expense_delete AFTER DELETE ON service_records
  FOR EACH ROW WHEN (NOT OLD.is_reading) EXECUTE FUNCTION maintain_organization_expense();

DROP TRIGGER IF EXISTS zz_currency_write ON service_records;
CREATE TRIGGER zz_currency_write BEFORE INSERT OR UPDATE ON service_records
  FOR EACH ROW WHEN (NOT NEW.is_reading) EXECUTE FUNCTION enforce_operational_currency();

DELETE FROM maintenance_catalog WHERE catalog_key = 'mileage_update' AND org_id IS NULL;
WITH retired AS (
  UPDATE plan_items SET enabled = false, baseline_enabled = false
  WHERE catalog_key = 'mileage_update' AND (enabled OR baseline_enabled)
  RETURNING *
)
INSERT INTO change_log (user_id, entity_type, entity_id, op, payload)
SELECT audience.user_id, 'plan_item', retired.id, 'upsert', to_jsonb(retired) - 'ownership_period_id'
FROM retired
JOIN vehicles v ON v.id = retired.vehicle_id
JOIN vehicle_ownership_periods p ON p.vehicle_id = v.id AND p.user_id = v.user_id AND p.ended_at IS NULL
  AND (p.id = retired.ownership_period_id OR (
    retired.ownership_period_id IS NULL AND p.origin = 'legacy_baseline'
    AND NOT EXISTS (SELECT 1 FROM transferred_vehicles t WHERE t.vehicle_id = v.id)
  ))
CROSS JOIN LATERAL (
  SELECT v.user_id
  UNION
  SELECT s.user_id FROM vehicle_shares s
  WHERE s.vehicle_id = v.id AND s.status = 'active' AND s.granted_by = v.user_id
) audience;

COMMIT;
