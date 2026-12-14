-- Clean PostgreSQL baseline through Stage 1. Apply only to an empty schema.
-- Functions precede some of their dependencies, as in a schema-only restore.
SET LOCAL check_function_bodies = false;

CREATE TYPE account_status AS ENUM (
    'active',
    'deactivated'
);

CREATE TYPE assignment_status AS ENUM (
    'active',
    'completed'
);

CREATE TYPE change_op AS ENUM (
    'upsert',
    'archive',
    'delete'
);

CREATE TYPE document_category AS ENUM (
    'insurance',
    'registration',
    'invoice',
    'warranty',
    'receipt',
    'other'
);

CREATE TYPE due_reason AS ENUM (
    'date',
    'mileage',
    'both'
);

CREATE TYPE expense_category AS ENUM (
    'fuel',
    'maintenance',
    'insurance',
    'parking',
    'tolls',
    'parts',
    'other'
);

CREATE TYPE fleet_agreement_kind AS ENUM (
    'insurance_policy',
    'maintenance_agreement'
);

CREATE TYPE fleet_incident_category AS ENUM (
    'accident',
    'breakdown',
    'damage',
    'other'
);

CREATE TYPE fuel_kind AS ENUM (
    'liquid',
    'electric'
);

CREATE TYPE fuel_log_kind AS ENUM (
    'refuel',
    'charge'
);

CREATE TYPE inspection_status AS ENUM (
    'in_progress',
    'completed',
    'failed'
);

CREATE TYPE inspection_type AS ENUM (
    'pre_trip',
    'post_trip',
    'random'
);

CREATE TYPE lifecycle_template AS ENUM (
    'showroom',
    'taxi_fleet',
    'rental',
    'commercial'
);

CREATE TYPE mileage_unit AS ENUM (
    'mi',
    'km'
);

CREATE TYPE notification_status AS ENUM (
    'unread',
    'read',
    'done',
    'dismissed'
);

CREATE TYPE organization_plan AS ENUM (
    'enterprise'
);

CREATE TYPE organization_role AS ENUM (
    'org_admin',
    'org_manager',
    'org_mechanic',
    'org_driver'
);

CREATE TYPE organization_status AS ENUM (
    'pending',
    'active',
    'suspended',
    'archived'
);

CREATE TYPE organization_type AS ENUM (
    'showroom',
    'dealership',
    'taxi_fleet',
    'rental',
    'commercial',
    'logistics'
);

CREATE TYPE partner_status AS ENUM (
    'draft',
    'pending_verification',
    'verified',
    'rejected'
);

CREATE TYPE partner_type AS ENUM (
    'workshop',
    'insurer'
);

CREATE TYPE share_access AS ENUM (
    'view',
    'add_edit_own'
);

CREATE TYPE share_status AS ENUM (
    'pending',
    'active',
    'revoked'
);

CREATE TYPE user_plan AS ENUM (
    'free',
    'lite',
    'standard',
    'fleet'
);

CREATE TYPE user_role AS ENUM (
    'owner',
    'admin'
);

CREATE TYPE vehicle_fuel_type AS ENUM (
    'petrol',
    'electric',
    'hybrid_plugin'
);

CREATE TYPE vehicle_import_status AS ENUM (
    'processing',
    'completed',
    'failed'
);

CREATE TYPE warranty_status AS ENUM (
    'active',
    'expired',
    'voided'
);

CREATE TYPE work_order_issue_type AS ENUM (
    'breakdown',
    'accident',
    'wear_tear',
    'scheduled_service',
    'other'
);

CREATE TYPE work_order_status AS ENUM (
    'reported',
    'in_progress',
    'completed',
    'cancelled'
);

CREATE TYPE work_order_urgency AS ENUM (
    'low',
    'medium',
    'high',
    'critical'
);

CREATE FUNCTION advance_vehicle_record_revision() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.revision := OLD.revision + 1;
  IF current_setting('autox.record_admin', true) <> '' THEN
    NEW.admin_corrected_by := current_setting('autox.record_admin', true)::uuid;
  ELSE
    NEW.admin_corrected_by := OLD.admin_corrected_by;
  END IF;
  RETURN NEW;
END;
$$;

CREATE FUNCTION analytics_capture_expense_deletion() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  INSERT INTO analytics_records (org_id, vehicle_id, kind, id, payload)
  SELECT p.org_id, OLD.vehicle_id, 'expense_deleted', OLD.id,
    jsonb_build_object(
      'incurred_on', OLD.incurred_on,
      'category', OLD.category,
      'currency', OLD.currency,
      'source_kind', OLD.source_kind,
      'source_id', OLD.source_id,
      'ownership_period_id', OLD.ownership_period_id,
      'revision', OLD.revision::bigint + 1,
      'deleted_at', transaction_timestamp()
    )
  FROM vehicle_ownership_periods p
  WHERE p.id = OLD.ownership_period_id AND p.vehicle_id = OLD.vehicle_id AND p.org_id IS NOT NULL
  ON CONFLICT (org_id, kind, id) DO UPDATE SET payload = EXCLUDED.payload;
  RETURN OLD;
END;
$$;

CREATE FUNCTION analytics_capture_record() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE r record; organization uuid; k text;
BEGIN
  IF TG_OP = 'DELETE' THEN r := OLD; ELSE r := NEW; END IF;
  k := CASE TG_TABLE_NAME WHEN 'expenses' THEN 'expense' WHEN 'fuel_logs' THEN 'fuel_log' ELSE 'service_record' END;
  IF TG_OP = 'DELETE' AND r.ownership_period_id IS NOT NULL THEN
    -- Retain the proof used to filter mismatched legacy copies after the source disappears.
    UPDATE analytics_records SET payload = payload || jsonb_build_object('ownership_period_id', r.ownership_period_id)
    WHERE kind = k AND id = r.id AND vehicle_id = r.vehicle_id AND payload->>'ownership_period_id' IS NULL;
  END IF;
  SELECT org_id INTO organization FROM vehicle_ownership_periods WHERE id = r.ownership_period_id AND vehicle_id = r.vehicle_id;
  IF organization IS NULL THEN RETURN NULL; END IF;
  IF TG_OP = 'DELETE' THEN
    DELETE FROM analytics_records WHERE org_id = organization AND kind = k AND id = r.id;
  ELSE
    INSERT INTO analytics_records(org_id,vehicle_id,kind,id,payload)
      VALUES(organization,r.vehicle_id,k,r.id,
        to_jsonb(r) || jsonb_build_object('odometer_unit',(SELECT mileage_unit FROM vehicles WHERE id=r.vehicle_id))
        || CASE WHEN k = 'service_record' THEN jsonb_build_object('items', COALESCE(
             (SELECT jsonb_agg(jsonb_build_object('name', i.name, 'line_cost', i.line_cost) ORDER BY i.id)
              FROM service_record_items i WHERE i.service_record_id = r.id), '[]'::jsonb))
           ELSE '{}'::jsonb END)
      ON CONFLICT(org_id,kind,id) DO UPDATE SET payload = EXCLUDED.payload || jsonb_build_object(
        'odometer_unit', COALESCE(analytics_records.payload->>'odometer_unit', EXCLUDED.payload->>'odometer_unit'));
  END IF;
  RETURN NULL;
END; $$;

CREATE FUNCTION analytics_capture_service_items() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE r record; organization uuid;
BEGIN
  IF TG_OP = 'DELETE' THEN r := OLD; ELSE r := NEW; END IF;
  SELECT p.org_id INTO organization
    FROM service_records s JOIN vehicle_ownership_periods p
      ON p.id = s.ownership_period_id AND p.vehicle_id = s.vehicle_id
    WHERE s.id = r.service_record_id;
  IF organization IS NULL THEN RETURN NULL; END IF;
  UPDATE analytics_records a
    SET payload = a.payload || jsonb_build_object('items', COALESCE(
      (SELECT jsonb_agg(jsonb_build_object('name', i.name, 'line_cost', i.line_cost) ORDER BY i.id)
       FROM service_record_items i WHERE i.service_record_id = r.service_record_id), '[]'::jsonb))
    WHERE a.org_id = organization AND a.kind = 'service_record' AND a.id = r.service_record_id;
  RETURN NULL;
END; $$;

CREATE FUNCTION analytics_capture_tenure() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    UPDATE analytics_tenures SET ended_at=now(), vehicle=(SELECT to_jsonb(v) FROM vehicles v WHERE v.id=OLD.vehicle_id)
      WHERE id=OLD.id;
  ELSE
    INSERT INTO analytics_tenures(id,org_id,vehicle_id,started_at,vehicle)
      SELECT NEW.id,NEW.org_id,NEW.vehicle_id,NEW.added_at,to_jsonb(v) FROM vehicles v WHERE v.id=NEW.vehicle_id
      ON CONFLICT DO NOTHING;
  END IF;
  RETURN NULL;
END; $$;

CREATE FUNCTION attribute_vehicle_record() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE period_id uuid; parent_period uuid;
BEGIN
  IF TG_OP='UPDATE' THEN
    IF NEW.vehicle_id IS DISTINCT FROM OLD.vehicle_id THEN
      RAISE EXCEPTION 'ownership_attribution_immutable';
    END IF;
    IF NEW.ownership_period_id IS DISTINCT FROM OLD.ownership_period_id THEN
      IF current_setting('app.allow_ownership_reconciliation', true) IS DISTINCT FROM 'on'
        OR OLD.ownership_period_id IS NOT NULL OR NEW.ownership_period_id IS NULL THEN
        RAISE EXCEPTION 'ownership_attribution_immutable';
      END IF;
      RETURN NEW;
    END IF;
    RETURN NEW;
  END IF;
  IF NEW.vehicle_id IS NULL THEN RETURN NEW; END IF;
  PERFORM id FROM vehicles WHERE id=NEW.vehicle_id FOR UPDATE;
  SELECT id INTO period_id FROM vehicle_ownership_periods WHERE vehicle_id=NEW.vehicle_id AND ended_at IS NULL;
  IF period_id IS NULL THEN RAISE EXCEPTION 'ownership_period_missing'; END IF;
  IF TG_TABLE_NAME='expenses' THEN
    IF NEW.source_kind='service_record' THEN
      SELECT ownership_period_id INTO parent_period FROM service_records WHERE id=NEW.source_id AND vehicle_id=NEW.vehicle_id;
      IF NOT FOUND THEN RAISE EXCEPTION 'ownership_source_missing'; END IF;
      period_id := parent_period;
    ELSIF NEW.source_kind='fuel_log' THEN
      SELECT ownership_period_id INTO parent_period FROM fuel_logs WHERE id=NEW.source_id AND vehicle_id=NEW.vehicle_id;
      IF NOT FOUND THEN RAISE EXCEPTION 'ownership_source_missing'; END IF;
      period_id := parent_period;
    END IF;
  END IF;
  IF NEW.ownership_period_id IS NOT NULL AND NEW.ownership_period_id IS DISTINCT FROM period_id THEN
    RAISE EXCEPTION 'ownership_period_mismatch';
  END IF;
  NEW.ownership_period_id := period_id;
  IF period_id IS NULL THEN
    INSERT INTO ownership_migration_reviews(entity_type,entity_id,vehicle_id,reason)
      VALUES(TG_TABLE_NAME,NEW.id,NEW.vehicle_id,'Derived record inherits unresolved source attribution') ON CONFLICT DO NOTHING;
  END IF;
  RETURN NEW;
END; $$;

CREATE FUNCTION enforce_operational_currency() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
  event jsonb := to_jsonb(NEW); previous jsonb;
  amount_key text; code text; old_amount numeric; amount numeric;
  vehicle uuid; owner_id uuid; organization_id uuid; expected text; active boolean;
BEGIN
  SELECT enabled INTO active FROM operational_currency_control WHERE singleton FOR SHARE;
  amount_key := CASE TG_TABLE_NAME WHEN 'vehicles' THEN 'purchase_price' WHEN 'service_records' THEN 'total_cost'
    WHEN 'fuel_logs' THEN 'cost' WHEN 'work_orders' THEN 'completion_cost' ELSE 'amount' END;
  amount := (event->>amount_key)::numeric;
  IF amount IS NULL THEN RETURN NEW; END IF;
  code := event->>CASE WHEN TG_TABLE_NAME='vehicles' THEN 'purchase_currency' ELSE 'currency' END;
  IF TG_OP='UPDATE' THEN previous := to_jsonb(OLD); old_amount := (previous->>amount_key)::numeric; END IF;
  -- Accounting mirrors an already validated event; it is not a new payment.
  IF TG_TABLE_NAME='expenses' AND event->>'source_id' IS NOT NULL THEN RETURN NEW; END IF;
  -- Unchanged legacy fractions remain valid, including metadata-only edits.
  IF active AND (TG_OP='INSERT' OR old_amount IS DISTINCT FROM amount) AND
    (amount < 0 OR (code='MMK' AND amount<>trunc(amount))) THEN
    RAISE EXCEPTION 'invalid_money_precision: use whole MMK amounts and nonnegative costs';
  END IF;
  -- Existing events never lock a recipient after transfer.
  IF TG_OP='UPDATE' AND old_amount IS NOT NULL THEN RETURN NEW; END IF;
  IF TG_TABLE_NAME='vehicles' THEN
    vehicle := NEW.id; owner_id := NEW.user_id;
  ELSE
    vehicle := (event->>'vehicle_id')::uuid;
    SELECT user_id INTO owner_id FROM vehicles WHERE id=vehicle FOR UPDATE;
  END IF;
  IF TG_TABLE_NAME='work_orders' THEN organization_id := (event->>'org_id')::uuid;
  ELSE SELECT org_id INTO organization_id FROM organization_vehicles WHERE vehicle_id=vehicle; END IF;
  IF organization_id IS NOT NULL THEN
    SELECT currency INTO expected FROM organizations WHERE id=organization_id FOR UPDATE;
    IF NOT active AND expected IS NULL THEN
      UPDATE organizations SET currency=code WHERE id=organization_id;
    END IF;
    IF active AND expected IS NULL THEN RAISE EXCEPTION 'currency_required: Fleet Admin must confirm a currency first'; END IF;
    IF active AND NOT EXISTS (SELECT 1 FROM vehicles v WHERE v.id=vehicle AND v.allow_member_currency) AND code IS DISTINCT FROM COALESCE((SELECT v.base_currency FROM vehicles v WHERE v.id=vehicle), expected) THEN RAISE EXCEPTION 'currency_mismatch: review the amount in the current currency' USING DETAIL=json_build_object('current_currency',expected)::text; END IF;
  ELSE
    SELECT currency INTO expected FROM users WHERE id=owner_id FOR UPDATE;
    IF active AND NOT EXISTS (SELECT 1 FROM vehicles v WHERE v.id=vehicle AND v.allow_member_currency) AND code IS DISTINCT FROM COALESCE((SELECT v.base_currency FROM vehicles v WHERE v.id=vehicle), expected) THEN RAISE EXCEPTION 'currency_mismatch: review the amount in the current currency' USING DETAIL=json_build_object('current_currency',expected)::text; END IF;
  END IF;
  RETURN NEW;
END; $$;

CREATE FUNCTION erase_personal_account(target uuid) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
  personal_periods uuid[];
  private_vehicles uuid[];
  personal_trips uuid[];
BEGIN
  SELECT ARRAY(SELECT id FROM vehicle_ownership_periods WHERE user_id = target)
    INTO personal_periods;
  SELECT ARRAY(
    SELECT v.id FROM vehicles v
    WHERE v.user_id = target
      AND NOT EXISTS (SELECT 1 FROM vehicle_ownership_periods p WHERE p.vehicle_id = v.id AND p.user_id IS DISTINCT FROM target)
      AND NOT EXISTS (SELECT 1 FROM organization_vehicles ov WHERE ov.vehicle_id = v.id)
      AND NOT EXISTS (SELECT 1 FROM transferred_vehicles t WHERE t.vehicle_id = v.id)
      AND NOT EXISTS (SELECT 1 FROM vehicle_handovers h WHERE h.vehicle_id = v.id)
    FOR UPDATE OF v
  ) INTO private_vehicles;
  SELECT ARRAY(SELECT id FROM trips WHERE org_id IS NULL AND (ownership_period_id = ANY(personal_periods) OR vehicle_id = ANY(private_vehicles)))
    INTO personal_trips;

  INSERT INTO change_log(user_id, entity_type, entity_id, op, payload)
    SELECT s.user_id, 'vehicle', s.vehicle_id, 'archive', jsonb_build_object('id', s.vehicle_id)
    FROM vehicle_shares s WHERE s.granted_by = target AND s.user_id <> target AND s.status = 'active';
  DELETE FROM vehicle_shares WHERE user_id = target OR granted_by = target OR vehicle_id = ANY(private_vehicles);
  DELETE FROM vehicle_share_invitations WHERE invited_by = target OR accepted_by = target OR vehicle_id = ANY(private_vehicles)
    OR invited_email = (SELECT email FROM users WHERE id = target);
  DELETE FROM notification_feed WHERE user_id = target OR vehicle_id = ANY(private_vehicles);
  DELETE FROM reminder_email_deliveries WHERE user_id = target;

  DELETE FROM trip_expense_links WHERE trip_id = ANY(personal_trips);
  DELETE FROM trip_track_batches WHERE trip_id = ANY(personal_trips);
  DELETE FROM trip_track_summaries WHERE trip_id = ANY(personal_trips);
  DELETE FROM trip_amendments WHERE trip_id = ANY(personal_trips);
  DELETE FROM trips WHERE id = ANY(personal_trips);
  DELETE FROM expenses WHERE ownership_period_id = ANY(personal_periods) OR vehicle_id = ANY(private_vehicles);
  DELETE FROM documents WHERE ownership_period_id = ANY(personal_periods) OR vehicle_id = ANY(private_vehicles);
  DELETE FROM fuel_logs WHERE ownership_period_id = ANY(personal_periods) OR vehicle_id = ANY(private_vehicles);
  DELETE FROM service_records WHERE ownership_period_id = ANY(personal_periods) OR vehicle_id = ANY(private_vehicles);
  DELETE FROM parts p WHERE (p.ownership_period_id = ANY(personal_periods) OR p.vehicle_id = ANY(private_vehicles))
    AND NOT EXISTS (SELECT 1 FROM service_record_parts WHERE part_id = p.id)
    AND NOT EXISTS (SELECT 1 FROM expense_parts WHERE part_id = p.id);
  DELETE FROM plan_items WHERE ownership_period_id = ANY(personal_periods) OR vehicle_id = ANY(private_vehicles);
  DELETE FROM fuel_types WHERE user_id = target;
  DELETE FROM driving_licenses WHERE user_id = target;

  WITH removed AS (
    DELETE FROM media_objects m
    WHERE m.owner_org_id IS NULL
      AND (m.vehicle_id = ANY(private_vehicles) OR m.ownership_period_id = ANY(personal_periods)
        OR (m.user_id = target AND m.vehicle_id IS NULL))
      AND NOT EXISTS (SELECT 1 FROM fleet_incident_photos f WHERE f.media_id = m.id)
      AND NOT EXISTS (SELECT 1 FROM documents WHERE media_id = m.id)
      AND NOT EXISTS (SELECT 1 FROM expenses WHERE receipt_media_id = m.id)
      AND NOT EXISTS (SELECT 1 FROM service_records WHERE receipt_media_id = m.id)
      AND NOT EXISTS (SELECT 1 FROM vehicles v WHERE v.photo_media_id = m.id AND v.user_id <> target)
      AND NOT EXISTS (SELECT 1 FROM users u WHERE u.profile_photo_media_id = m.id AND u.id <> target)
    RETURNING blob_key
  )
  INSERT INTO account_deletion_cleanup(kind, payload) SELECT 'media', blob_key FROM removed;

  DELETE FROM vehicles v WHERE v.id = ANY(private_vehicles)
    AND NOT EXISTS (SELECT 1 FROM media_objects m WHERE m.vehicle_id = v.id)
    AND NOT EXISTS (SELECT 1 FROM parts p WHERE p.vehicle_id = v.id);
  UPDATE vehicles v SET archived = true, archived_at = now(), nickname = NULL, photo_media_id = NULL,
    license_plate = '', vin = NULL, purchase_date = NULL, purchase_price = NULL
    WHERE v.user_id = target AND EXISTS (
      SELECT 1 FROM vehicle_ownership_periods p WHERE p.vehicle_id = v.id AND p.user_id = target AND p.ended_at IS NULL
    );

  DELETE FROM change_log WHERE user_id = target
    OR (entity_id = ANY(private_vehicles) AND op <> 'archive')
    OR (payload->>'vehicle_id' IN (SELECT id::text FROM unnest(private_vehicles) id) AND op <> 'archive');
  DELETE FROM auth_flows f WHERE EXISTS (
    SELECT 1 FROM auth_identities i WHERE i.user_id = target
      AND i.provider = f.provider AND i.subject = f.claims->>'subject'
  );
  DELETE FROM auth_identities WHERE user_id = target;
  DELETE FROM auth_challenges WHERE user_id = target OR email = (SELECT email FROM users WHERE id = target);
  DELETE FROM refresh_tokens WHERE user_id = target;
  DELETE FROM email_tokens WHERE user_id = target;
  DELETE FROM device_tokens WHERE user_id = target;

  -- Store payment and organization history keep their references to a non-login tombstone.
  UPDATE users SET status = 'deactivated', auth_version = auth_version + 1, email = NULL,
    username = 'deleted-' || id::text, password_hash = NULL, display_name = NULL,
    profile_photo_media_id = NULL, contact_phone = NULL, address = NULL, plan = 'free',
    email_verified = false, email_reminders_enabled = false, active_vehicle_id = NULL,
    free_vehicle_id = NULL, currency_locked_at = NULL, apple_checkout_pending_until = NULL
  WHERE id = target;
END;
$$;

CREATE FUNCTION erp_capture_expense() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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

CREATE TABLE expenses (
    id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    category expense_category NOT NULL,
    amount numeric(12,2) NOT NULL,
    incurred_on date NOT NULL,
    notes text,
    receipt_media_id uuid,
    created_by uuid,
    revision integer DEFAULT 1 NOT NULL,
    admin_corrected_by uuid,
    source_kind text,
    source_id uuid,
    currency text DEFAULT 'MMK'::text NOT NULL,
    ownership_period_id uuid,
    CONSTRAINT expenses_currency_check CHECK ((currency ~ '^[A-Z]{3}$'::text))
);

CREATE TABLE vehicle_ownership_periods (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    vehicle_id uuid NOT NULL,
    user_id uuid,
    org_id uuid,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    ended_at timestamp with time zone,
    origin text NOT NULL,
    CONSTRAINT vehicle_ownership_periods_check CHECK (((user_id IS NULL) <> (org_id IS NULL))),
    CONSTRAINT vehicle_ownership_periods_check1 CHECK (((ended_at IS NULL) OR (ended_at >= started_at))),
    CONSTRAINT vehicle_ownership_periods_origin_check CHECK ((origin = ANY (ARRAY['observed'::text, 'legacy_baseline'::text])))
);

CREATE FUNCTION erp_expense_payload(e expenses, p vehicle_ownership_periods) RETURNS jsonb
    LANGUAGE sql STABLE
    AS $$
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

CREATE FUNCTION inherit_expense_currency() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE source_currency text;
BEGIN
  IF NEW.source_kind = 'service_record' THEN
    SELECT currency INTO source_currency FROM service_records WHERE id = NEW.source_id;
  ELSIF NEW.source_kind = 'fuel_log' THEN
    SELECT currency INTO source_currency FROM fuel_logs WHERE id = NEW.source_id;
  END IF;
  IF source_currency IS NOT NULL THEN
    NEW.currency := source_currency;
  END IF;
  RETURN NEW;
END; $$;

CREATE FUNCTION maintain_organization_expense() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
  source_row record;
  source_type text;
  cost numeric;
  cost_date date;
  author uuid;
  category_name expense_category;
BEGIN
  IF TG_OP = 'DELETE' THEN source_row := OLD; ELSE source_row := NEW; END IF;
  IF NOT EXISTS (SELECT 1 FROM vehicle_ownership_periods
    WHERE id = source_row.ownership_period_id AND vehicle_id = source_row.vehicle_id AND org_id IS NOT NULL) THEN
    RETURN NULL;
  END IF;
  IF TG_TABLE_NAME = 'service_records' THEN
    source_type := 'service_record'; cost := source_row.total_cost;
    cost_date := source_row.serviced_on; author := source_row.created_by;
    category_name := 'maintenance';
  ELSE
    source_type := 'fuel_log'; cost := source_row.cost;
    cost_date := source_row.logged_on; author := source_row.user_id;
    category_name := 'fuel';
  END IF;
  IF TG_OP <> 'INSERT' AND NOT EXISTS
      (SELECT 1 FROM expenses WHERE source_kind = source_type AND source_id = source_row.id)
      AND EXISTS (SELECT 1 FROM expenses e WHERE e.vehicle_id = source_row.vehicle_id
        AND e.category = category_name AND e.source_id IS NULL
        AND e.incurred_on = CASE WHEN TG_TABLE_NAME = 'service_records' THEN (to_jsonb(OLD)->>'serviced_on')::date ELSE (to_jsonb(OLD)->>'logged_on')::date END
        AND e.amount = CASE WHEN TG_TABLE_NAME = 'service_records' THEN (to_jsonb(OLD)->>'total_cost')::numeric ELSE (to_jsonb(OLD)->>'cost')::numeric END) THEN
    RAISE EXCEPTION 'legacy_cost_review_required: reconcile the existing expense before correcting this log';
  END IF;
  IF TG_OP = 'DELETE' THEN
    DELETE FROM expense_parts WHERE expense_id IN
      (SELECT id FROM expenses WHERE source_kind = source_type AND source_id = source_row.id);
    DELETE FROM expenses WHERE source_kind = source_type AND source_id = source_row.id;
  ELSE
    UPDATE expenses SET amount = cost, incurred_on = cost_date
      WHERE source_kind = source_type AND source_id = source_row.id;
    IF FOUND THEN RETURN NULL; END IF;
    INSERT INTO expenses(id, vehicle_id, category, amount, incurred_on, created_by, source_kind, source_id)
      VALUES(source_row.id, source_row.vehicle_id, category_name, cost, cost_date, author, source_type, source_row.id)
      ON CONFLICT(id) DO UPDATE SET amount = EXCLUDED.amount, incurred_on = EXCLUDED.incurred_on
      WHERE expenses.source_kind = source_type AND expenses.source_id = source_row.id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Organization accounting ID conflict'; END IF;
  END IF;
  RETURN NULL;
END;
$$;

CREATE FUNCTION observe_vehicle_ownership() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF TG_TABLE_NAME='vehicles' THEN
    PERFORM reconcile_vehicle_ownership(NEW.id);
  ELSIF TG_OP='DELETE' THEN
    PERFORM reconcile_vehicle_ownership(OLD.vehicle_id);
  ELSE
    IF TG_OP='UPDATE' AND OLD.vehicle_id IS DISTINCT FROM NEW.vehicle_id THEN
      PERFORM reconcile_vehicle_ownership(OLD.vehicle_id);
    END IF;
    PERFORM reconcile_vehicle_ownership(NEW.vehicle_id);
  END IF;
  RETURN NULL;
END; $$;

CREATE FUNCTION preserve_record_currency() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF TG_TABLE_NAME = 'vehicles' THEN
    IF OLD.purchase_price IS NOT NULL AND NEW.purchase_currency IS DISTINCT FROM OLD.purchase_currency THEN
      RAISE EXCEPTION 'currency_immutable: historical purchase currency cannot change';
    END IF;
  ELSIF TG_TABLE_NAME = 'work_orders' THEN
    IF OLD.completion_cost IS NOT NULL AND NEW.currency IS DISTINCT FROM OLD.currency THEN
      RAISE EXCEPTION 'currency_immutable: historical cost currency cannot change';
    END IF;
  ELSIF NEW.currency IS DISTINCT FROM OLD.currency THEN
    RAISE EXCEPTION 'currency_immutable: historical cost currency cannot change';
  END IF;
  RETURN NEW;
END; $$;

CREATE FUNCTION preserve_scope_currency_lock() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF OLD.currency_locked_at IS NOT NULL AND
    (NEW.currency IS DISTINCT FROM OLD.currency OR NEW.currency_locked_at IS DISTINCT FROM OLD.currency_locked_at) THEN
    RAISE EXCEPTION 'currency_locked: currency cannot change after the first monetary record';
  END IF;
  RETURN NEW;
END; $$;

CREATE FUNCTION protect_currency_activation() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF NEW.enabled AND EXISTS(SELECT 1 FROM currency_migration_reviews WHERE resolved_at IS NULL) THEN
    RAISE EXCEPTION 'currency_migration_review_required: resolve legacy attribution before activation';
  END IF;
  IF OLD.enabled AND NOT NEW.enabled THEN
    RAISE EXCEPTION 'currency_activation_locked: disabling enforcement would permit unsafe legacy writes';
  END IF;
  RETURN NEW;
END; $$;

CREATE FUNCTION reconcile_vehicle_ownership(target uuid) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE owner_id uuid; organization_id uuid; current_period vehicle_ownership_periods%ROWTYPE;
BEGIN
  -- Same vehicle-first serialization order as fleet writes and handover.
  SELECT user_id INTO owner_id FROM vehicles WHERE id=target FOR UPDATE;
  IF NOT FOUND THEN RETURN; END IF;
  SELECT org_id INTO organization_id FROM organization_vehicles WHERE vehicle_id=target;
  IF organization_id IS NOT NULL THEN owner_id := NULL; END IF;
  SELECT * INTO current_period FROM vehicle_ownership_periods WHERE vehicle_id=target AND ended_at IS NULL;
  IF FOUND AND current_period.user_id IS NOT DISTINCT FROM owner_id
    AND current_period.org_id IS NOT DISTINCT FROM organization_id THEN RETURN; END IF;
  UPDATE vehicle_ownership_periods SET ended_at=now() WHERE vehicle_id=target AND ended_at IS NULL;
  INSERT INTO vehicle_ownership_periods(vehicle_id,user_id,org_id,origin)
    VALUES(target,owner_id,organization_id,'observed');
END; $$;

CREATE FUNCTION track_document_link() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE doc uuid; vehicle uuid; organization uuid;
BEGIN
 doc := CASE WHEN TG_OP = 'DELETE' THEN OLD.document_id ELSE NEW.document_id END;
 SELECT vehicle_id INTO vehicle FROM documents WHERE id = doc;
 SELECT org_id INTO organization FROM organization_vehicles WHERE vehicle_id = vehicle;
 IF organization IS NOT NULL THEN
  INSERT INTO organization_changes(org_id, vehicle_id, entity_type, entity_id, op)
  VALUES(organization, vehicle, 'document', doc, 'upsert');
 END IF;
 RETURN NULL;
END; $$;

CREATE FUNCTION track_organization_record() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE item jsonb; vehicle uuid; record_id uuid; organization uuid; kind text;
BEGIN
 item := CASE WHEN TG_OP = 'DELETE' THEN to_jsonb(OLD) ELSE to_jsonb(NEW) END;
 kind := TG_ARGV[0];
 record_id := (item->>'id')::uuid;
 IF TG_TABLE_NAME = 'vehicles' THEN vehicle := record_id;
 ELSIF TG_TABLE_NAME IN ('service_record_items', 'service_record_parts') THEN
   record_id := (item->>'service_record_id')::uuid;
   SELECT vehicle_id INTO vehicle FROM service_records WHERE id = record_id;
 ELSIF TG_TABLE_NAME = 'expense_parts' THEN
   record_id := (item->>'expense_id')::uuid;
   SELECT vehicle_id INTO vehicle FROM expenses WHERE id = record_id;
 ELSE vehicle := (item->>'vehicle_id')::uuid;
 END IF;
 SELECT org_id INTO organization FROM organization_vehicles WHERE vehicle_id = vehicle;
 IF organization IS NOT NULL THEN
   INSERT INTO organization_changes(org_id, vehicle_id, entity_type, entity_id, op)
   VALUES (organization, vehicle, kind, record_id,
     CASE WHEN TG_OP = 'DELETE' AND TG_TABLE_NAME NOT IN ('service_record_items', 'service_record_parts', 'expense_parts') THEN 'delete' ELSE 'upsert' END);
 END IF;
 RETURN NULL;
END; $$;

CREATE TABLE account_deletion_cleanup (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    kind text NOT NULL,
    payload text NOT NULL,
    next_attempt_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT account_deletion_cleanup_kind_check CHECK ((kind = ANY (ARRAY['media'::text, 'apple'::text])))
);

CREATE TABLE analytics_records (
    org_id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    kind text NOT NULL,
    id uuid NOT NULL,
    payload jsonb NOT NULL
);

CREATE TABLE analytics_tenures (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    started_at timestamp with time zone NOT NULL,
    ended_at timestamp with time zone,
    vehicle jsonb NOT NULL
);

CREATE TABLE apple_subscriptions (
    environment text NOT NULL,
    original_transaction_id text NOT NULL,
    user_id uuid NOT NULL,
    product_id text NOT NULL,
    plan user_plan NOT NULL,
    state text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    auto_renewing boolean DEFAULT false NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT apple_subscriptions_environment_check CHECK ((environment = ANY (ARRAY['Production'::text, 'Sandbox'::text])))
);

CREATE TABLE audit_events (
    id bigint NOT NULL,
    admin_user_id uuid NOT NULL,
    action text NOT NULL,
    detail jsonb NOT NULL,
    at timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE audit_events ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME audit_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE auth_challenges (
    id uuid NOT NULL,
    user_id uuid,
    email text NOT NULL,
    purpose text NOT NULL,
    digest text NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    consumed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE auth_flows (
    id uuid NOT NULL,
    provider text NOT NULL,
    secret_hash text NOT NULL,
    state text NOT NULL,
    nonce text NOT NULL,
    verifier text NOT NULL,
    claims jsonb,
    claimed_at timestamp with time zone,
    consumed_at timestamp with time zone,
    expires_at timestamp with time zone NOT NULL,
    apple_credential text
);

CREATE TABLE auth_identities (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    provider text NOT NULL,
    subject text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    apple_credential text
);

CREATE TABLE auth_limits (
    key text NOT NULL,
    count integer DEFAULT 0 NOT NULL,
    expires_at timestamp with time zone NOT NULL
);

CREATE TABLE change_log (
    seq bigint NOT NULL,
    user_id uuid NOT NULL,
    entity_type text NOT NULL,
    entity_id uuid NOT NULL,
    op change_op NOT NULL,
    payload jsonb NOT NULL,
    server_ts timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE change_log ALTER COLUMN seq ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME change_log_seq_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE currency_migration_reviews (
    scope_type text NOT NULL,
    scope_id uuid NOT NULL,
    reason text NOT NULL,
    resolved_at timestamp with time zone,
    CONSTRAINT currency_migration_reviews_scope_type_check CHECK ((scope_type = ANY (ARRAY['personal'::text, 'organization'::text])))
);

CREATE TABLE device_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    token text NOT NULL,
    platform text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE document_links (
    id uuid NOT NULL,
    document_id uuid NOT NULL,
    service_record_id uuid,
    fuel_log_id uuid,
    CONSTRAINT document_links_check CHECK (((((service_record_id IS NOT NULL))::integer + ((fuel_log_id IS NOT NULL))::integer) = 1))
);

CREATE TABLE documents (
    id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    name text NOT NULL,
    category document_category NOT NULL,
    notes text,
    media_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_on date,
    created_by uuid,
    revision integer DEFAULT 1 NOT NULL,
    admin_corrected_by uuid,
    ownership_period_id uuid
);

CREATE TABLE driver_assignments (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    driver_id uuid NOT NULL,
    assigned_by uuid NOT NULL,
    assigned_at timestamp with time zone DEFAULT now() NOT NULL,
    unassigned_at timestamp with time zone,
    status assignment_status DEFAULT 'active'::assignment_status NOT NULL
);

CREATE TABLE driving_licenses (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    license_number text,
    license_expiry_date date,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE email_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    purpose text NOT NULL,
    token_hash text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone
);

CREATE TABLE erp_connections (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    name text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    revoked_at timestamp with time zone
);

CREATE TABLE erp_expense_heads (
    org_id uuid NOT NULL,
    "position" bigint NOT NULL
);

CREATE TABLE erp_expense_versions (
    org_id uuid NOT NULL,
    expense_id uuid NOT NULL,
    "position" bigint NOT NULL,
    expense jsonb
);

CREATE TABLE erp_keys (
    id uuid NOT NULL,
    connection_id uuid NOT NULL,
    verifier text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    last_used_at timestamp with time zone,
    revoked_at timestamp with time zone
);

CREATE TABLE expense_parts (
    id uuid NOT NULL,
    expense_id uuid NOT NULL,
    part_id uuid NOT NULL,
    name text NOT NULL
);

CREATE TABLE fleet_agreement_notices (
    term_id uuid NOT NULL,
    ends_on date NOT NULL,
    attempted_at timestamp with time zone NOT NULL,
    sent_at timestamp with time zone
);

CREATE TABLE fleet_agreement_term_vehicles (
    term_id uuid NOT NULL,
    vehicle_id uuid NOT NULL
);

CREATE TABLE fleet_agreement_terms (
    id uuid NOT NULL,
    agreement_id uuid NOT NULL,
    term_number integer NOT NULL,
    provider text NOT NULL,
    starts_on date NOT NULL,
    ends_on date NOT NULL,
    reminder_lead_days integer NOT NULL,
    document_id uuid,
    CONSTRAINT fleet_agreement_term_dates CHECK ((ends_on >= starts_on)),
    CONSTRAINT fleet_agreement_term_lead_positive CHECK ((reminder_lead_days > 0)),
    CONSTRAINT fleet_agreement_term_number_positive CHECK ((term_number > 0))
);

CREATE TABLE fleet_agreements (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    kind fleet_agreement_kind NOT NULL,
    responsible_member_id uuid,
    archived_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE fleet_incident_photos (
    incident_id uuid NOT NULL,
    media_id uuid NOT NULL
);

CREATE TABLE fleet_incident_work_orders (
    incident_id uuid NOT NULL,
    work_order_id uuid NOT NULL,
    org_id uuid NOT NULL,
    vehicle_id uuid NOT NULL
);

CREATE TABLE fleet_incidents (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    reported_by uuid NOT NULL,
    driver_at_event_id uuid,
    event_at timestamp with time zone DEFAULT now() NOT NULL,
    category fleet_incident_category NOT NULL,
    description text NOT NULL,
    closed_by uuid,
    closed_at timestamp with time zone,
    review_note text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    submission_fingerprint text,
    ownership_period_id uuid,
    CONSTRAINT fleet_incidents_closure CHECK ((((closed_at IS NULL) AND (closed_by IS NULL) AND (review_note IS NULL)) OR ((closed_at IS NOT NULL) AND (closed_by IS NOT NULL)))),
    CONSTRAINT fleet_incidents_description_check CHECK ((length(btrim(description)) > 0))
);

CREATE TABLE fuel_logs (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    kind fuel_log_kind NOT NULL,
    fuel_type_id uuid,
    fuel_type_name text NOT NULL,
    unit text NOT NULL,
    logged_on date NOT NULL,
    amount numeric(12,3) NOT NULL,
    cost numeric(12,2) NOT NULL,
    odometer numeric(12,3),
    revision integer DEFAULT 1 NOT NULL,
    admin_corrected_by uuid,
    fill_status text DEFAULT 'unknown'::text NOT NULL,
    currency text DEFAULT 'MMK'::text NOT NULL,
    ownership_period_id uuid,
    battery_level integer,
    battery_level_before integer,
    CONSTRAINT fuel_logs_battery_level_before_check CHECK (((battery_level_before >= 0) AND (battery_level_before <= 100))),
    CONSTRAINT fuel_logs_battery_level_check CHECK (((battery_level >= 0) AND (battery_level <= 100))),
    CONSTRAINT fuel_logs_currency_check CHECK ((currency ~ '^[A-Z]{3}$'::text)),
    CONSTRAINT fuel_logs_fill_status_check CHECK ((fill_status = ANY (ARRAY['full'::text, 'partial'::text, 'unknown'::text])))
);

CREATE TABLE fuel_types (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    name text NOT NULL,
    kind fuel_kind NOT NULL,
    unit text NOT NULL
);

CREATE TABLE gift_grants (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    promotion_id uuid NOT NULL,
    code_id uuid NOT NULL,
    request_id uuid NOT NULL,
    single_use_code_id uuid,
    plan user_plan NOT NULL,
    starts_at timestamp with time zone NOT NULL,
    ends_at timestamp with time zone NOT NULL,
    CONSTRAINT gift_grants_check CHECK ((ends_at > starts_at)),
    CONSTRAINT gift_grants_plan_check CHECK ((plan = ANY (ARRAY['lite'::user_plan, 'standard'::user_plan])))
);

CREATE TABLE inspection_templates (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    name text NOT NULL,
    items jsonb DEFAULT '[]'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    archived boolean DEFAULT false NOT NULL,
    CONSTRAINT inspection_templates_name_check CHECK (((length(name) >= 1) AND (length(name) <= 100)))
);

CREATE TABLE inspections (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    driver_id uuid NOT NULL,
    template_id uuid NOT NULL,
    inspection_type inspection_type NOT NULL,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    completed_at timestamp with time zone,
    status inspection_status DEFAULT 'in_progress'::inspection_status NOT NULL,
    items jsonb DEFAULT '[]'::jsonb NOT NULL,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    ownership_period_id uuid,
    checklist jsonb
);

CREATE TABLE maintenance_catalog (
    id uuid NOT NULL,
    catalog_key text NOT NULL,
    name text NOT NULL,
    interval_days integer,
    interval_distance numeric(12,1),
    fuel_types text[] NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    vehicle_class text DEFAULT 'car'::text NOT NULL,
    lifecycle_template text,
    org_id uuid
);

CREATE TABLE media_cleanup (
    media_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE media_objects (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    blob_key text NOT NULL,
    content_type text NOT NULL,
    byte_size integer NOT NULL,
    sha256 text,
    purpose text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    owner_org_id uuid,
    vehicle_id uuid,
    ownership_period_id uuid,
    CONSTRAINT no_license_image_uploads CHECK ((purpose <> ALL (ARRAY['driving_license'::text, 'license_front'::text, 'license_back'::text])))
);

CREATE TABLE notification_feed (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    vehicle_id uuid,
    plan_item_id uuid,
    title text NOT NULL,
    body text NOT NULL,
    status notification_status DEFAULT 'unread'::notification_status NOT NULL,
    due_reason due_reason,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE operational_currency_control (
    singleton boolean DEFAULT true NOT NULL,
    enabled boolean DEFAULT false NOT NULL,
    CONSTRAINT operational_currency_control_singleton_check CHECK (singleton)
);

CREATE TABLE organization_changes (
    seq bigint NOT NULL,
    org_id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    entity_type text NOT NULL,
    entity_id uuid NOT NULL,
    op text NOT NULL
);

CREATE SEQUENCE organization_changes_seq_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE organization_changes_seq_seq OWNED BY organization_changes.seq;

CREATE TABLE organization_members (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    user_id uuid NOT NULL,
    role organization_role NOT NULL,
    joined_at timestamp with time zone DEFAULT now() NOT NULL,
    invited_by uuid,
    status text DEFAULT 'active'::text NOT NULL,
    display_currency text,
    can_complete_handover boolean DEFAULT false NOT NULL,
    CONSTRAINT organization_members_status_check CHECK ((status = ANY (ARRAY['active'::text, 'deactivated'::text])))
);

CREATE TABLE organization_operations (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    user_id uuid NOT NULL,
    fingerprint text NOT NULL,
    status_code integer,
    result jsonb
);

CREATE TABLE organization_reviews (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    user_id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    operation jsonb NOT NULL,
    reason text NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    reviewed_by uuid,
    reviewer_note text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT organization_reviews_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'accepted'::text, 'rejected'::text])))
);

CREATE TABLE organization_vehicles (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    lifecycle_template lifecycle_template NOT NULL,
    status text NOT NULL,
    revenue_label text,
    added_by uuid NOT NULL,
    added_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    maintenance_template_class text
);

CREATE TABLE organization_workshops (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    partner_id uuid NOT NULL,
    added_by uuid NOT NULL,
    added_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE organizations (
    id uuid NOT NULL,
    name text NOT NULL,
    type organization_type NOT NULL,
    plan organization_plan DEFAULT 'enterprise'::organization_plan NOT NULL,
    status organization_status DEFAULT 'pending'::organization_status NOT NULL,
    admin_user_id uuid NOT NULL,
    created_by uuid NOT NULL,
    activated_by uuid,
    activated_at timestamp with time zone,
    contact_email text,
    contact_phone text,
    settings jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    billing_migrated boolean DEFAULT true NOT NULL,
    currency text,
    currency_locked_at timestamp with time zone,
    CONSTRAINT organizations_currency_check CHECK ((currency ~ '^[A-Z]{3}$'::text)),
    CONSTRAINT organizations_name_check CHECK (((length(name) >= 1) AND (length(name) <= 200)))
);

CREATE TABLE ownership_migration_reviews (
    entity_type text NOT NULL,
    entity_id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    reason text NOT NULL,
    resolved_at timestamp with time zone
);

CREATE TABLE partners (
    id uuid NOT NULL,
    name text NOT NULL,
    type partner_type NOT NULL,
    status partner_status DEFAULT 'draft'::partner_status NOT NULL,
    contact_email text,
    contact_phone text,
    notes text,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE parts (
    id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    name text NOT NULL,
    brand text,
    part_number text,
    notes text,
    created_by uuid,
    revision integer DEFAULT 1 NOT NULL,
    admin_corrected_by uuid,
    ownership_period_id uuid
);

CREATE TABLE plan_items (
    id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    name text NOT NULL,
    interval_days integer,
    interval_distance numeric(12,1),
    next_due_mileage numeric(12,1),
    next_due_on date,
    enabled boolean DEFAULT true NOT NULL,
    notes text,
    catalog_key text,
    created_by uuid,
    time_count integer,
    time_unit text,
    warning_days integer,
    warning_distance numeric(12,1),
    baseline_due_on date,
    baseline_due_mileage numeric(12,1),
    baseline_enabled boolean DEFAULT true NOT NULL,
    manual_on date,
    manual_service_id uuid,
    ownership_period_id uuid,
    initial_service_required boolean DEFAULT false NOT NULL
);

CREATE TABLE plan_schedule_baselines (
    plan_item_id uuid NOT NULL,
    next_due_on date,
    next_due_mileage numeric
);

CREATE TABLE plans (
    id text NOT NULL,
    name text NOT NULL,
    vehicle_limit integer,
    sharing_limit integer,
    storage_bytes bigint,
    ai_tier text NOT NULL,
    price_monthly_mmk integer DEFAULT 0 NOT NULL,
    price_annual_mmk integer DEFAULT 0 NOT NULL,
    stripe_price_id text,
    local_gateway_plan_id text,
    price_monthly_usd numeric(12,2),
    price_annual_usd numeric(12,2),
    price_version integer DEFAULT 1 NOT NULL
);

CREATE TABLE play_subscriptions (
    purchase_token text NOT NULL,
    user_id uuid NOT NULL,
    product_id text NOT NULL,
    base_plan_id text NOT NULL,
    plan user_plan NOT NULL,
    state text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    auto_renewing boolean DEFAULT false NOT NULL,
    acknowledged boolean DEFAULT false NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE promotion_codes (
    id uuid NOT NULL,
    promotion_id uuid NOT NULL,
    code_hash text NOT NULL
);

CREATE TABLE promotions (
    id uuid NOT NULL,
    name text NOT NULL,
    kind text NOT NULL,
    plan user_plan NOT NULL,
    duration_days integer NOT NULL,
    redeem_by timestamp with time zone NOT NULL,
    capacity integer NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    created_by uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT promotions_capacity_check CHECK (((capacity >= 1) AND (capacity <= 1000000))),
    CONSTRAINT promotions_duration_days_check CHECK (((duration_days >= 1) AND (duration_days <= 3650))),
    CONSTRAINT promotions_kind_check CHECK ((kind = ANY (ARRAY['single_use'::text, 'shared'::text]))),
    CONSTRAINT promotions_plan_check CHECK ((plan = ANY (ARRAY['lite'::user_plan, 'standard'::user_plan])))
);

CREATE TABLE refresh_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    family_id uuid,
    token_hash text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    revoked_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    audience text DEFAULT 'dco-owner'::text NOT NULL
);

CREATE TABLE reminder_email_deliveries (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    plan_item_id uuid NOT NULL,
    cycle_key text NOT NULL,
    kind text NOT NULL,
    recipient text NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    last_attempt_at timestamp with time zone,
    sent_at timestamp with time zone,
    last_error text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT reminder_email_deliveries_kind_check CHECK ((kind = ANY (ARRAY['upcoming'::text, 'due'::text])))
);

CREATE TABLE route_events (
    id uuid NOT NULL,
    run_id uuid NOT NULL,
    actor_id uuid NOT NULL,
    run_revision integer NOT NULL,
    payload jsonb NOT NULL,
    event_at timestamp with time zone NOT NULL,
    received_at timestamp with time zone DEFAULT now() NOT NULL,
    status text DEFAULT 'accepted'::text NOT NULL,
    decision_by uuid,
    CONSTRAINT route_events_status_check CHECK ((status = ANY (ARRAY['accepted'::text, 'review'::text, 'rejected'::text])))
);

CREATE TABLE route_runs (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    ownership_period_id uuid NOT NULL,
    template_id uuid NOT NULL,
    template_revision integer NOT NULL,
    plan jsonb NOT NULL,
    scheduled_at timestamp with time zone NOT NULL,
    revision integer DEFAULT 1 NOT NULL,
    driver_id uuid NOT NULL,
    assignment_id uuid NOT NULL,
    state text DEFAULT 'published'::text NOT NULL,
    CONSTRAINT route_runs_state_check CHECK ((state = ANY (ARRAY['published'::text, 'started'::text, 'completed'::text, 'cancelled'::text])))
);

CREATE TABLE route_templates (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    plan jsonb NOT NULL,
    revision integer DEFAULT 1 NOT NULL,
    archived boolean DEFAULT false NOT NULL
);

CREATE TABLE service_record_items (
    id uuid NOT NULL,
    service_record_id uuid NOT NULL,
    plan_item_id uuid,
    name text NOT NULL,
    line_cost numeric(12,2)
);

CREATE TABLE service_record_parts (
    id uuid NOT NULL,
    service_record_id uuid NOT NULL,
    part_id uuid,
    name text NOT NULL
);

CREATE TABLE service_records (
    id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    serviced_on date NOT NULL,
    odometer numeric(12,1),
    total_cost numeric(12,2) NOT NULL,
    workshop_name text,
    notes text,
    receipt_media_id uuid,
    created_by uuid,
    revision integer DEFAULT 1 NOT NULL,
    admin_corrected_by uuid,
    currency text DEFAULT 'MMK'::text NOT NULL,
    title text,
    ownership_period_id uuid,
    is_reading boolean DEFAULT false NOT NULL,
    CONSTRAINT service_records_currency_check CHECK ((currency ~ '^[A-Z]{3}$'::text))
);

CREATE TABLE subscription_notices (
    id text NOT NULL,
    term_id uuid NOT NULL,
    milestone text NOT NULL,
    sent_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE subscription_terms (
    id uuid NOT NULL,
    user_id uuid,
    organization_id uuid,
    plan user_plan NOT NULL,
    source text NOT NULL,
    starts_at timestamp with time zone NOT NULL,
    ends_at timestamp with time zone NOT NULL,
    revoked_at timestamp with time zone,
    payment jsonb,
    reason text,
    created_by uuid NOT NULL,
    request_fingerprint text,
    request_id uuid NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT subscription_terms_check CHECK (((user_id IS NULL) <> (organization_id IS NULL))),
    CONSTRAINT subscription_terms_check1 CHECK ((ends_at > starts_at)),
    CONSTRAINT subscription_terms_check2 CHECK ((((organization_id IS NOT NULL) AND (plan = 'fleet'::user_plan)) OR ((user_id IS NOT NULL) AND (plan = ANY (ARRAY['lite'::user_plan, 'standard'::user_plan]))))),
    CONSTRAINT subscription_terms_check3 CHECK ((((source = 'direct'::text) AND (payment IS NOT NULL)) OR ((source = 'complimentary'::text) AND (reason IS NOT NULL)))),
    CONSTRAINT subscription_terms_source_check CHECK ((source = ANY (ARRAY['direct'::text, 'complimentary'::text])))
);

CREATE TABLE transferred_vehicles (
    id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    org_id uuid NOT NULL,
    buyer_user_id uuid NOT NULL,
    transferred_by uuid NOT NULL,
    transferred_at timestamp with time zone DEFAULT now() NOT NULL,
    warranty_instance_id uuid,
    service_snapshot jsonb DEFAULT '[]'::jsonb NOT NULL,
    vehicle_snapshot jsonb,
    handover_id uuid,
    status text DEFAULT 'active'::text NOT NULL,
    reverted_at timestamp with time zone,
    reverted_by uuid,
    revert_reason text
);

CREATE TABLE trip_amendments (
    id uuid NOT NULL,
    trip_id uuid NOT NULL,
    actor_id uuid NOT NULL,
    request jsonb NOT NULL,
    prior jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE trip_expense_links (
    trip_id uuid NOT NULL,
    kind text NOT NULL,
    source_id uuid NOT NULL,
    CONSTRAINT trip_expense_links_kind_check CHECK ((kind = ANY (ARRAY['fuel_log'::text, 'expense'::text])))
);

CREATE TABLE trip_track_batches (
    trip_id uuid NOT NULL,
    batch_id uuid NOT NULL,
    points jsonb NOT NULL,
    received_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE trip_track_summaries (
    trip_id uuid NOT NULL,
    distance_km double precision,
    complete boolean NOT NULL,
    point_count integer NOT NULL,
    batch_ids uuid[] NOT NULL,
    removed boolean DEFAULT false NOT NULL,
    expires_at timestamp with time zone DEFAULT (now() + '30 days'::interval) NOT NULL
);

CREATE TABLE trips (
    id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    ownership_period_id uuid NOT NULL,
    org_id uuid,
    created_by uuid NOT NULL,
    destination text NOT NULL,
    purpose text NOT NULL,
    billable boolean,
    started_at timestamp with time zone NOT NULL,
    ended_at timestamp with time zone NOT NULL,
    start_odometer numeric(12,1) NOT NULL,
    end_odometer numeric(12,1) NOT NULL,
    odometer_unit mileage_unit NOT NULL,
    revision integer DEFAULT 1 NOT NULL,
    route_run_id uuid,
    route_run_revision integer,
    voided_at timestamp with time zone,
    admin_corrected_by uuid,
    origin text,
    driver_label text,
    note text,
    CONSTRAINT trips_check CHECK ((end_odometer >= start_odometer)),
    CONSTRAINT trips_check1 CHECK ((ended_at > started_at)),
    CONSTRAINT trips_purpose_check CHECK ((purpose = ANY (ARRAY['personal'::text, 'business'::text, 'delivery'::text, 'client_visit'::text, 'inter_branch'::text, 'other'::text]))),
    CONSTRAINT trips_start_odometer_check CHECK ((start_odometer >= (0)::numeric))
);

CREATE TABLE users (
    id uuid NOT NULL,
    email text,
    password_hash text,
    display_name text,
    profile_photo_media_id uuid,
    contact_phone text,
    address text,
    role user_role DEFAULT 'owner'::user_role NOT NULL,
    plan user_plan DEFAULT 'free'::user_plan NOT NULL,
    status account_status DEFAULT 'active'::account_status NOT NULL,
    email_verified boolean DEFAULT false NOT NULL,
    active_vehicle_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    username text NOT NULL,
    must_change_password boolean DEFAULT false NOT NULL,
    auth_version integer DEFAULT 0 NOT NULL,
    billing_managed boolean DEFAULT false NOT NULL,
    free_vehicle_id uuid,
    email_reminders_enabled boolean DEFAULT false NOT NULL,
    email_reminder_lead_days integer DEFAULT 30 NOT NULL,
    currency text DEFAULT 'MMK'::text NOT NULL,
    currency_locked_at timestamp with time zone,
    apple_checkout_pending_until timestamp with time zone,
    CONSTRAINT users_currency_check CHECK ((currency ~ '^[A-Z]{3}$'::text)),
    CONSTRAINT users_email_reminder_lead_days_check CHECK (((email_reminder_lead_days >= 7) AND (email_reminder_lead_days <= 60)))
);

CREATE TABLE vehicle_handover_events (
    id uuid NOT NULL,
    handover_id uuid NOT NULL,
    buyer_user_id uuid NOT NULL,
    event_type text NOT NULL,
    entity_id uuid,
    status text DEFAULT 'queued'::text NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    last_error text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    delivered_at timestamp with time zone,
    CONSTRAINT vehicle_handover_events_attempts_check CHECK ((attempts >= 0)),
    CONSTRAINT vehicle_handover_events_event_type_check CHECK ((event_type = ANY (ARRAY['vehicle'::text, 'plan'::text, 'warranty'::text, 'receipt'::text]))),
    CONSTRAINT vehicle_handover_events_status_check CHECK ((status = ANY (ARRAY['queued'::text, 'delivered'::text, 'failed'::text])))
);

CREATE TABLE vehicle_handovers (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    buyer_user_id uuid NOT NULL,
    created_by uuid NOT NULL,
    completed_by uuid,
    cancelled_by uuid,
    status text DEFAULT 'draft'::text NOT NULL,
    revision integer DEFAULT 1 NOT NULL,
    reviewed_revision integer,
    reviewed_by uuid,
    reviewed_at timestamp with time zone,
    sale_date date,
    current_mileage_km integer,
    plan_snapshot jsonb DEFAULT '[]'::jsonb NOT NULL,
    warranty_choice text DEFAULT 'undecided'::text NOT NULL,
    warranty_template_id uuid,
    warranty_snapshot jsonb,
    vehicle_snapshot jsonb,
    prior_warranty_snapshot jsonb,
    result_snapshot jsonb,
    cancellation_reason text,
    completed_at timestamp with time zone,
    cancelled_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT vehicle_handovers_check CHECK (((warranty_choice <> 'template'::text) OR (warranty_template_id IS NOT NULL))),
    CONSTRAINT vehicle_handovers_check1 CHECK (((status <> 'completed'::text) OR ((reviewed_revision IS NOT NULL) AND (completed_at IS NOT NULL)))),
    CONSTRAINT vehicle_handovers_current_mileage_km_check CHECK (((current_mileage_km IS NULL) OR (current_mileage_km >= 0))),
    CONSTRAINT vehicle_handovers_reviewed_revision_check CHECK (((reviewed_revision IS NULL) OR (reviewed_revision > 0))),
    CONSTRAINT vehicle_handovers_revision_check CHECK ((revision > 0)),
    CONSTRAINT vehicle_handovers_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'completed'::text, 'cancelled'::text]))),
    CONSTRAINT vehicle_handovers_warranty_choice_check CHECK ((warranty_choice = ANY (ARRAY['undecided'::text, 'none'::text, 'template'::text])))
);

CREATE TABLE vehicle_import_jobs (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    created_by uuid NOT NULL,
    file_name text NOT NULL,
    total_rows integer NOT NULL,
    status vehicle_import_status DEFAULT 'processing'::vehicle_import_status NOT NULL,
    results jsonb DEFAULT '[]'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    completed_at timestamp with time zone,
    CONSTRAINT vehicle_import_jobs_total_rows_check CHECK (((total_rows >= 1) AND (total_rows <= 100)))
);

CREATE TABLE vehicle_share_invitations (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    vehicle_id uuid NOT NULL,
    invited_email text,
    invited_by uuid NOT NULL,
    access_level share_access DEFAULT 'view'::share_access NOT NULL,
    token text NOT NULL,
    share_code text,
    expires_at timestamp with time zone NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    accepted_at timestamp with time zone,
    accepted_by uuid
);

CREATE TABLE vehicle_shares (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    vehicle_id uuid NOT NULL,
    user_id uuid NOT NULL,
    granted_by uuid NOT NULL,
    access_level share_access NOT NULL,
    status share_status DEFAULT 'active'::share_status NOT NULL,
    invited_email text,
    share_code text,
    qr_code_data jsonb,
    accepted_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE vehicle_warranties (
    id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    template_id uuid NOT NULL,
    sale_date date NOT NULL,
    sale_mileage_km integer NOT NULL,
    warranty_end_date date NOT NULL,
    warranty_end_mileage integer NOT NULL,
    status warranty_status DEFAULT 'active'::warranty_status NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    terms_snapshot jsonb DEFAULT '{}'::jsonb NOT NULL,
    CONSTRAINT vehicle_warranties_sale_mileage_km_check CHECK ((sale_mileage_km >= 0))
);

CREATE TABLE vehicles (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    name text NOT NULL,
    nickname text,
    make text NOT NULL,
    model text NOT NULL,
    year integer NOT NULL,
    license_plate text NOT NULL,
    vin text,
    color text,
    fuel_type vehicle_fuel_type NOT NULL,
    mileage numeric(12,1) NOT NULL,
    mileage_unit mileage_unit DEFAULT 'mi'::mileage_unit NOT NULL,
    purchase_date date,
    purchase_price numeric(12,2),
    photo_media_id uuid,
    archived boolean DEFAULT false NOT NULL,
    archived_at timestamp with time zone,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    vehicle_class text DEFAULT 'car'::text NOT NULL,
    purchase_currency text DEFAULT 'MMK'::text NOT NULL,
    base_currency text,
    allow_member_currency boolean DEFAULT false NOT NULL,
    CONSTRAINT vehicles_purchase_currency_check CHECK ((purchase_currency ~ '^[A-Z]{3}$'::text))
);

CREATE TABLE warranty_template_workshops (
    id uuid NOT NULL,
    template_id uuid NOT NULL,
    partner_id uuid NOT NULL
);

CREATE TABLE warranty_templates (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    name text NOT NULL,
    duration_years integer NOT NULL,
    mileage_limit_km integer NOT NULL,
    coverage_categories jsonb DEFAULT '[]'::jsonb NOT NULL,
    exclusions text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT warranty_templates_duration_years_check CHECK (((duration_years >= 1) AND (duration_years <= 10))),
    CONSTRAINT warranty_templates_mileage_limit_km_check CHECK (((mileage_limit_km >= 1000) AND (mileage_limit_km <= 500000))),
    CONSTRAINT warranty_templates_name_check CHECK (((length(name) >= 1) AND (length(name) <= 100)))
);

CREATE TABLE work_orders (
    id uuid NOT NULL,
    org_id uuid NOT NULL,
    vehicle_id uuid NOT NULL,
    reported_by uuid NOT NULL,
    reported_at timestamp with time zone DEFAULT now() NOT NULL,
    odometer_km integer NOT NULL,
    issue_type work_order_issue_type NOT NULL,
    description text NOT NULL,
    urgency work_order_urgency NOT NULL,
    photos jsonb DEFAULT '[]'::jsonb NOT NULL,
    status work_order_status DEFAULT 'reported'::work_order_status NOT NULL,
    assigned_to uuid,
    resolved_by uuid,
    resolved_at timestamp with time zone,
    resolution_notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    plan_item_id uuid,
    completion_cost numeric(12,2),
    currency text DEFAULT 'MMK'::text NOT NULL,
    ownership_period_id uuid,
    cancellation_reason text,
    cancelled_by uuid,
    cancelled_at timestamp with time zone,
    completed_service_record_id uuid,
    CONSTRAINT work_orders_currency_check CHECK ((currency ~ '^[A-Z]{3}$'::text)),
    CONSTRAINT work_orders_description_check CHECK (((length(description) >= 10) AND (length(description) <= 2000))),
    CONSTRAINT work_orders_odometer_km_check CHECK ((odometer_km >= 0))
);

CREATE TABLE workshop_members (
    id uuid NOT NULL,
    partner_id uuid NOT NULL,
    user_id uuid NOT NULL,
    invited_by uuid,
    joined_at timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE ONLY organization_changes ALTER COLUMN seq SET DEFAULT nextval('organization_changes_seq_seq'::regclass);

ALTER TABLE ONLY account_deletion_cleanup
    ADD CONSTRAINT account_deletion_cleanup_pkey PRIMARY KEY (id);

ALTER TABLE ONLY analytics_records
    ADD CONSTRAINT analytics_records_pkey PRIMARY KEY (org_id, kind, id);

ALTER TABLE ONLY analytics_tenures
    ADD CONSTRAINT analytics_tenures_pkey PRIMARY KEY (id);

ALTER TABLE ONLY apple_subscriptions
    ADD CONSTRAINT apple_subscriptions_pkey PRIMARY KEY (environment, original_transaction_id);

ALTER TABLE ONLY audit_events
    ADD CONSTRAINT audit_events_pkey PRIMARY KEY (id);

ALTER TABLE ONLY auth_challenges
    ADD CONSTRAINT auth_challenges_pkey PRIMARY KEY (id);

ALTER TABLE ONLY auth_flows
    ADD CONSTRAINT auth_flows_pkey PRIMARY KEY (id);

ALTER TABLE ONLY auth_flows
    ADD CONSTRAINT auth_flows_state_key UNIQUE (state);

ALTER TABLE ONLY auth_identities
    ADD CONSTRAINT auth_identities_pkey PRIMARY KEY (id);

ALTER TABLE ONLY auth_identities
    ADD CONSTRAINT auth_identities_provider_subject_key UNIQUE (provider, subject);

ALTER TABLE ONLY auth_limits
    ADD CONSTRAINT auth_limits_pkey PRIMARY KEY (key);

ALTER TABLE ONLY change_log
    ADD CONSTRAINT change_log_pkey PRIMARY KEY (seq);

ALTER TABLE ONLY currency_migration_reviews
    ADD CONSTRAINT currency_migration_reviews_pkey PRIMARY KEY (scope_type, scope_id);

ALTER TABLE ONLY device_tokens
    ADD CONSTRAINT device_tokens_pkey PRIMARY KEY (id);

ALTER TABLE ONLY device_tokens
    ADD CONSTRAINT device_tokens_user_id_token_key UNIQUE (user_id, token);

ALTER TABLE ONLY document_links
    ADD CONSTRAINT document_links_pkey PRIMARY KEY (id);

ALTER TABLE ONLY documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);

ALTER TABLE ONLY driver_assignments
    ADD CONSTRAINT driver_assignments_pkey PRIMARY KEY (id);

ALTER TABLE ONLY driving_licenses
    ADD CONSTRAINT driving_licenses_pkey PRIMARY KEY (id);

ALTER TABLE ONLY driving_licenses
    ADD CONSTRAINT driving_licenses_user_id_key UNIQUE (user_id);

ALTER TABLE ONLY email_tokens
    ADD CONSTRAINT email_tokens_pkey PRIMARY KEY (id);

ALTER TABLE ONLY erp_connections
    ADD CONSTRAINT erp_connections_pkey PRIMARY KEY (id);

ALTER TABLE ONLY erp_expense_heads
    ADD CONSTRAINT erp_expense_heads_pkey PRIMARY KEY (org_id);

ALTER TABLE ONLY erp_expense_versions
    ADD CONSTRAINT erp_expense_versions_pkey PRIMARY KEY (org_id, expense_id, "position");

ALTER TABLE ONLY erp_keys
    ADD CONSTRAINT erp_keys_pkey PRIMARY KEY (id);

ALTER TABLE ONLY expense_parts
    ADD CONSTRAINT expense_parts_pkey PRIMARY KEY (id);

ALTER TABLE ONLY expenses
    ADD CONSTRAINT expenses_pkey PRIMARY KEY (id);

ALTER TABLE ONLY fleet_agreement_notices
    ADD CONSTRAINT fleet_agreement_notices_pk PRIMARY KEY (term_id, ends_on);

ALTER TABLE ONLY fleet_agreement_terms
    ADD CONSTRAINT fleet_agreement_term_number_unique UNIQUE (agreement_id, term_number);

ALTER TABLE ONLY fleet_agreement_term_vehicles
    ADD CONSTRAINT fleet_agreement_term_vehicles_pk PRIMARY KEY (term_id, vehicle_id);

ALTER TABLE ONLY fleet_agreement_terms
    ADD CONSTRAINT fleet_agreement_terms_pkey PRIMARY KEY (id);

ALTER TABLE ONLY fleet_agreements
    ADD CONSTRAINT fleet_agreements_pkey PRIMARY KEY (id);

ALTER TABLE ONLY fleet_incident_photos
    ADD CONSTRAINT fleet_incident_photos_media_unique UNIQUE (media_id);

ALTER TABLE ONLY fleet_incident_photos
    ADD CONSTRAINT fleet_incident_photos_pk PRIMARY KEY (incident_id, media_id);

ALTER TABLE ONLY fleet_incident_work_orders
    ADD CONSTRAINT fleet_incident_work_orders_pk PRIMARY KEY (incident_id, work_order_id);

ALTER TABLE ONLY fleet_incidents
    ADD CONSTRAINT fleet_incidents_pkey PRIMARY KEY (id);

ALTER TABLE ONLY fuel_logs
    ADD CONSTRAINT fuel_logs_pkey PRIMARY KEY (id);

ALTER TABLE ONLY fuel_types
    ADD CONSTRAINT fuel_types_pkey PRIMARY KEY (id);

ALTER TABLE ONLY gift_grants
    ADD CONSTRAINT gift_grants_pkey PRIMARY KEY (id);

ALTER TABLE ONLY gift_grants
    ADD CONSTRAINT gift_grants_single_use_code_id_key UNIQUE (single_use_code_id);

ALTER TABLE ONLY gift_grants
    ADD CONSTRAINT gift_grants_user_id_promotion_id_key UNIQUE (user_id, promotion_id);

ALTER TABLE ONLY gift_grants
    ADD CONSTRAINT gift_grants_user_id_request_id_key UNIQUE (user_id, request_id);

ALTER TABLE ONLY inspection_templates
    ADD CONSTRAINT inspection_templates_pkey PRIMARY KEY (id);

ALTER TABLE ONLY inspections
    ADD CONSTRAINT inspections_pkey PRIMARY KEY (id);

ALTER TABLE ONLY maintenance_catalog
    ADD CONSTRAINT maintenance_catalog_catalog_key_key UNIQUE (catalog_key);

ALTER TABLE ONLY maintenance_catalog
    ADD CONSTRAINT maintenance_catalog_pkey PRIMARY KEY (id);

ALTER TABLE ONLY media_cleanup
    ADD CONSTRAINT media_cleanup_pkey PRIMARY KEY (media_id);

ALTER TABLE ONLY media_objects
    ADD CONSTRAINT media_objects_pkey PRIMARY KEY (id);

ALTER TABLE ONLY notification_feed
    ADD CONSTRAINT notification_feed_pkey PRIMARY KEY (id);

ALTER TABLE ONLY operational_currency_control
    ADD CONSTRAINT operational_currency_control_pkey PRIMARY KEY (singleton);

ALTER TABLE ONLY organization_changes
    ADD CONSTRAINT organization_changes_pkey PRIMARY KEY (seq);

ALTER TABLE ONLY organization_members
    ADD CONSTRAINT organization_members_org_id_user_id_key UNIQUE (org_id, user_id);

ALTER TABLE ONLY organization_members
    ADD CONSTRAINT organization_members_pkey PRIMARY KEY (id);

ALTER TABLE ONLY organization_members
    ADD CONSTRAINT organization_members_user_id_key UNIQUE (user_id);

ALTER TABLE ONLY organization_operations
    ADD CONSTRAINT organization_operations_pkey PRIMARY KEY (id);

ALTER TABLE ONLY organization_reviews
    ADD CONSTRAINT organization_reviews_pkey PRIMARY KEY (id);

ALTER TABLE ONLY organization_vehicles
    ADD CONSTRAINT organization_vehicles_pkey PRIMARY KEY (id);

ALTER TABLE ONLY organization_vehicles
    ADD CONSTRAINT organization_vehicles_vehicle_id_key UNIQUE (vehicle_id);

ALTER TABLE ONLY organization_workshops
    ADD CONSTRAINT organization_workshops_org_id_partner_id_key UNIQUE (org_id, partner_id);

ALTER TABLE ONLY organization_workshops
    ADD CONSTRAINT organization_workshops_pkey PRIMARY KEY (id);

ALTER TABLE ONLY organizations
    ADD CONSTRAINT organizations_pkey PRIMARY KEY (id);

ALTER TABLE ONLY ownership_migration_reviews
    ADD CONSTRAINT ownership_migration_reviews_pkey PRIMARY KEY (entity_type, entity_id);

ALTER TABLE ONLY partners
    ADD CONSTRAINT partners_pkey PRIMARY KEY (id);

ALTER TABLE ONLY parts
    ADD CONSTRAINT parts_pkey PRIMARY KEY (id);

ALTER TABLE ONLY plan_items
    ADD CONSTRAINT plan_items_pkey PRIMARY KEY (id);

ALTER TABLE ONLY plan_schedule_baselines
    ADD CONSTRAINT plan_schedule_baselines_pkey PRIMARY KEY (plan_item_id);

ALTER TABLE ONLY plans
    ADD CONSTRAINT plans_pkey PRIMARY KEY (id);

ALTER TABLE ONLY play_subscriptions
    ADD CONSTRAINT play_subscriptions_pkey PRIMARY KEY (purchase_token);

ALTER TABLE ONLY promotion_codes
    ADD CONSTRAINT promotion_codes_code_hash_key UNIQUE (code_hash);

ALTER TABLE ONLY promotion_codes
    ADD CONSTRAINT promotion_codes_pkey PRIMARY KEY (id);

ALTER TABLE ONLY promotions
    ADD CONSTRAINT promotions_pkey PRIMARY KEY (id);

ALTER TABLE ONLY refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);

ALTER TABLE ONLY reminder_email_deliveries
    ADD CONSTRAINT reminder_email_deliveries_pkey PRIMARY KEY (id);

ALTER TABLE ONLY route_events
    ADD CONSTRAINT route_events_pkey PRIMARY KEY (id);

ALTER TABLE ONLY route_runs
    ADD CONSTRAINT route_runs_pkey PRIMARY KEY (id);

ALTER TABLE ONLY route_templates
    ADD CONSTRAINT route_templates_pkey PRIMARY KEY (id);

ALTER TABLE ONLY service_record_items
    ADD CONSTRAINT service_record_items_pkey PRIMARY KEY (id);

ALTER TABLE ONLY service_record_parts
    ADD CONSTRAINT service_record_parts_pkey PRIMARY KEY (id);

ALTER TABLE ONLY service_records
    ADD CONSTRAINT service_records_pkey PRIMARY KEY (id);

ALTER TABLE ONLY subscription_notices
    ADD CONSTRAINT subscription_notices_pkey PRIMARY KEY (id);

ALTER TABLE ONLY subscription_terms
    ADD CONSTRAINT subscription_terms_pkey PRIMARY KEY (id);

ALTER TABLE ONLY subscription_terms
    ADD CONSTRAINT subscription_terms_request_id_key UNIQUE (request_id);

ALTER TABLE ONLY transferred_vehicles
    ADD CONSTRAINT transferred_vehicles_pkey PRIMARY KEY (id);

ALTER TABLE ONLY trip_amendments
    ADD CONSTRAINT trip_amendments_pkey PRIMARY KEY (id);

ALTER TABLE ONLY trip_expense_links
    ADD CONSTRAINT trip_expense_links_pkey PRIMARY KEY (kind, source_id);

ALTER TABLE ONLY trip_track_batches
    ADD CONSTRAINT trip_track_batches_pkey PRIMARY KEY (trip_id, batch_id);

ALTER TABLE ONLY trip_track_summaries
    ADD CONSTRAINT trip_track_summaries_pkey PRIMARY KEY (trip_id);

ALTER TABLE ONLY trips
    ADD CONSTRAINT trips_pkey PRIMARY KEY (id);

ALTER TABLE ONLY vehicle_shares
    ADD CONSTRAINT unique_vehicle_user UNIQUE (vehicle_id, user_id);

ALTER TABLE ONLY users
    ADD CONSTRAINT users_email_key UNIQUE (email);

ALTER TABLE ONLY users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);

ALTER TABLE ONLY vehicle_handover_events
    ADD CONSTRAINT vehicle_handover_events_pkey PRIMARY KEY (id);

ALTER TABLE ONLY vehicle_handovers
    ADD CONSTRAINT vehicle_handovers_pkey PRIMARY KEY (id);

ALTER TABLE ONLY vehicle_import_jobs
    ADD CONSTRAINT vehicle_import_jobs_pkey PRIMARY KEY (id);

ALTER TABLE ONLY vehicle_ownership_periods
    ADD CONSTRAINT vehicle_ownership_periods_pkey PRIMARY KEY (id);

ALTER TABLE ONLY vehicle_share_invitations
    ADD CONSTRAINT vehicle_share_invitations_pkey PRIMARY KEY (id);

ALTER TABLE ONLY vehicle_share_invitations
    ADD CONSTRAINT vehicle_share_invitations_share_code_key UNIQUE (share_code);

ALTER TABLE ONLY vehicle_share_invitations
    ADD CONSTRAINT vehicle_share_invitations_token_key UNIQUE (token);

ALTER TABLE ONLY vehicle_shares
    ADD CONSTRAINT vehicle_shares_pkey PRIMARY KEY (id);

ALTER TABLE ONLY vehicle_shares
    ADD CONSTRAINT vehicle_shares_share_code_key UNIQUE (share_code);

ALTER TABLE ONLY vehicle_warranties
    ADD CONSTRAINT vehicle_warranties_pkey PRIMARY KEY (id);

ALTER TABLE ONLY vehicle_warranties
    ADD CONSTRAINT vehicle_warranties_vehicle_id_key UNIQUE (vehicle_id);

ALTER TABLE ONLY vehicles
    ADD CONSTRAINT vehicles_pkey PRIMARY KEY (id);

ALTER TABLE ONLY warranty_template_workshops
    ADD CONSTRAINT warranty_template_workshops_pkey PRIMARY KEY (id);

ALTER TABLE ONLY warranty_template_workshops
    ADD CONSTRAINT warranty_template_workshops_template_id_partner_id_key UNIQUE (template_id, partner_id);

ALTER TABLE ONLY warranty_templates
    ADD CONSTRAINT warranty_templates_pkey PRIMARY KEY (id);

ALTER TABLE ONLY work_orders
    ADD CONSTRAINT work_orders_pkey PRIMARY KEY (id);

ALTER TABLE ONLY workshop_members
    ADD CONSTRAINT workshop_members_partner_id_user_id_key UNIQUE (partner_id, user_id);

ALTER TABLE ONLY workshop_members
    ADD CONSTRAINT workshop_members_pkey PRIMARY KEY (id);

ALTER TABLE ONLY workshop_members
    ADD CONSTRAINT workshop_members_user_id_key UNIQUE (user_id);

CREATE INDEX analytics_records_date ON analytics_records USING btree (org_id, COALESCE((payload ->> 'incurred_on'::text), (payload ->> 'serviced_on'::text), (payload ->> 'logged_on'::text)));

CREATE INDEX analytics_records_legacy_source ON analytics_records USING btree (kind, id) WHERE ((payload ->> 'ownership_period_id'::text) IS NULL);

CREATE INDEX analytics_records_scope ON analytics_records USING btree (org_id, vehicle_id);

CREATE INDEX analytics_tenures_org ON analytics_tenures USING btree (org_id, vehicle_id);

CREATE INDEX apple_subscriptions_user_idx ON apple_subscriptions USING btree (user_id);

CREATE INDEX auth_challenges_account ON auth_challenges USING btree (user_id, purpose);

CREATE INDEX auth_limits_expires_at_idx ON auth_limits USING btree (expires_at);

CREATE INDEX change_log_plan_item_delete_idx ON change_log USING btree (user_id, entity_id) WHERE ((entity_type = 'plan_item'::text) AND (op = 'delete'::change_op));

CREATE INDEX document_links_fuel_idx ON document_links USING btree (fuel_log_id);

CREATE UNIQUE INDEX document_links_fuel_unique ON document_links USING btree (document_id, fuel_log_id) WHERE (fuel_log_id IS NOT NULL);

CREATE INDEX document_links_service_idx ON document_links USING btree (service_record_id);

CREATE UNIQUE INDEX document_links_service_unique ON document_links USING btree (document_id, service_record_id) WHERE (service_record_id IS NOT NULL);

CREATE INDEX documents_ownership_period ON documents USING btree (ownership_period_id, vehicle_id);

CREATE UNIQUE INDEX driver_assignments_active_pair_unique ON driver_assignments USING btree (org_id, driver_id, vehicle_id) WHERE (status = 'active'::assignment_status);

CREATE INDEX driver_assignments_org_idx ON driver_assignments USING btree (org_id);

CREATE INDEX erp_connections_org ON erp_connections USING btree (org_id);

CREATE UNIQUE INDEX erp_expense_change_position ON erp_expense_versions USING btree (org_id, "position") WHERE ("position" > 0);

CREATE INDEX erp_keys_connection ON erp_keys USING btree (connection_id);

CREATE INDEX expenses_ownership_period ON expenses USING btree (ownership_period_id, vehicle_id);

CREATE UNIQUE INDEX expenses_source_unique ON expenses USING btree (source_kind, source_id) WHERE (source_id IS NOT NULL);

CREATE INDEX fleet_agreements_org_idx ON fleet_agreements USING btree (org_id);

CREATE INDEX fleet_incident_work_orders_repair_idx ON fleet_incident_work_orders USING btree (work_order_id);

CREATE UNIQUE INDEX fleet_incidents_link_scope ON fleet_incidents USING btree (org_id, vehicle_id, id);

CREATE INDEX fleet_incidents_org_event_idx ON fleet_incidents USING btree (org_id, event_at DESC, id);

CREATE INDEX fleet_incidents_ownership_period_idx ON fleet_incidents USING btree (ownership_period_id, vehicle_id);

CREATE INDEX fuel_logs_ownership_period ON fuel_logs USING btree (ownership_period_id, vehicle_id);

CREATE UNIQUE INDEX fuel_types_user_name ON fuel_types USING btree (user_id, lower(name));

CREATE INDEX gift_grants_code_idx ON gift_grants USING btree (code_id);

CREATE INDEX gift_grants_user_expiry_idx ON gift_grants USING btree (user_id, ends_at);

CREATE INDEX idx_documents_created_by ON documents USING btree (created_by);

CREATE INDEX idx_expenses_created_by ON expenses USING btree (created_by);

CREATE INDEX idx_parts_created_by ON parts USING btree (created_by);

CREATE INDEX idx_plan_items_created_by ON plan_items USING btree (created_by);

CREATE INDEX idx_service_records_created_by ON service_records USING btree (created_by);

CREATE INDEX inspections_org_idx ON inspections USING btree (org_id);

CREATE INDEX inspections_ownership_period ON inspections USING btree (ownership_period_id, vehicle_id);

CREATE INDEX inspections_vehicle_idx ON inspections USING btree (vehicle_id);

CREATE INDEX maintenance_catalog_class_idx ON maintenance_catalog USING btree (vehicle_class);

CREATE INDEX maintenance_catalog_org_idx ON maintenance_catalog USING btree (org_id);

CREATE INDEX media_objects_owner_org_idx ON media_objects USING btree (owner_org_id);

CREATE INDEX media_objects_ownership_period ON media_objects USING btree (ownership_period_id, vehicle_id);

CREATE INDEX media_objects_user_idx ON media_objects USING btree (user_id);

CREATE INDEX organization_changes_scope ON organization_changes USING btree (org_id, seq);

CREATE INDEX organization_members_org_idx ON organization_members USING btree (org_id);

CREATE UNIQUE INDEX organization_one_admin_idx ON organization_members USING btree (org_id) WHERE (role = 'org_admin'::organization_role);

CREATE INDEX organization_vehicles_org_idx ON organization_vehicles USING btree (org_id);

CREATE INDEX organization_workshops_org_idx ON organization_workshops USING btree (org_id);

CREATE UNIQUE INDEX organizations_admin_active_unique ON organizations USING btree (admin_user_id) WHERE (status <> 'archived'::organization_status);

CREATE INDEX organizations_status_idx ON organizations USING btree (status);

CREATE INDEX parts_ownership_period ON parts USING btree (ownership_period_id, vehicle_id);

CREATE UNIQUE INDEX plan_items_active_catalog_unique ON plan_items USING btree (vehicle_id, catalog_key) WHERE (enabled AND (catalog_key IS NOT NULL));

CREATE INDEX plan_items_ownership_period ON plan_items USING btree (ownership_period_id, vehicle_id);

CREATE INDEX play_subscriptions_user_idx ON play_subscriptions USING btree (user_id);

CREATE UNIQUE INDEX reminder_email_deliveries_cycle_unique ON reminder_email_deliveries USING btree (plan_item_id, cycle_key, kind);

CREATE INDEX reminder_email_deliveries_user_idx ON reminder_email_deliveries USING btree (user_id);

CREATE INDEX route_events_run ON route_events USING btree (run_id, received_at, id);

CREATE INDEX route_runs_driver ON route_runs USING btree (org_id, driver_id, state);

CREATE INDEX route_runs_org_time ON route_runs USING btree (org_id, scheduled_at DESC);

CREATE INDEX route_templates_org ON route_templates USING btree (org_id);

CREATE INDEX service_records_ownership_period ON service_records USING btree (ownership_period_id, vehicle_id);

CREATE INDEX subscription_terms_org ON subscription_terms USING btree (organization_id);

CREATE INDEX subscription_terms_user ON subscription_terms USING btree (user_id);

CREATE UNIQUE INDEX transferred_vehicles_handover_unique ON transferred_vehicles USING btree (handover_id) WHERE (handover_id IS NOT NULL);

CREATE INDEX transferred_vehicles_org_idx ON transferred_vehicles USING btree (org_id);

CREATE INDEX transferred_vehicles_status_idx ON transferred_vehicles USING btree (status);

CREATE INDEX trip_expense_links_trip ON trip_expense_links USING btree (trip_id);

CREATE INDEX trips_author_time ON trips USING btree (created_by, ended_at);

CREATE INDEX trips_org_time ON trips USING btree (org_id, started_at DESC, id);

CREATE INDEX trips_route ON trips USING btree (route_run_id) WHERE (route_run_id IS NOT NULL);

CREATE INDEX trips_vehicle_time ON trips USING btree (vehicle_id, ended_at);

CREATE UNIQUE INDEX users_username_unique_idx ON users USING btree (username);

CREATE INDEX vehicle_handover_events_handover_idx ON vehicle_handover_events USING btree (handover_id, status);

CREATE INDEX vehicle_handovers_org_idx ON vehicle_handovers USING btree (org_id, created_at DESC);

CREATE UNIQUE INDEX vehicle_handovers_pending_unique ON vehicle_handovers USING btree (vehicle_id) WHERE (status = 'draft'::text);

CREATE INDEX vehicle_import_jobs_org_idx ON vehicle_import_jobs USING btree (org_id);

CREATE UNIQUE INDEX vehicle_ownership_period_current ON vehicle_ownership_periods USING btree (vehicle_id) WHERE (ended_at IS NULL);

CREATE INDEX vehicle_ownership_period_org ON vehicle_ownership_periods USING btree (org_id, vehicle_id);

CREATE UNIQUE INDEX vehicles_user_plate_active ON vehicles USING btree (user_id, lower(license_plate)) WHERE (archived = false);

CREATE UNIQUE INDEX vehicles_vin_active ON vehicles USING btree (vin) WHERE ((archived = false) AND (vin IS NOT NULL));

CREATE UNIQUE INDEX work_orders_completed_service_unique ON work_orders USING btree (completed_service_record_id);

CREATE UNIQUE INDEX work_orders_incident_link_scope ON work_orders USING btree (org_id, vehicle_id, id);

CREATE INDEX work_orders_org_idx ON work_orders USING btree (org_id);

CREATE INDEX work_orders_ownership_period ON work_orders USING btree (ownership_period_id, vehicle_id);

CREATE INDEX work_orders_plan_item_idx ON work_orders USING btree (plan_item_id);

CREATE INDEX work_orders_vehicle_idx ON work_orders USING btree (vehicle_id);

CREATE INDEX workshop_members_partner_idx ON workshop_members USING btree (partner_id);

CREATE TRIGGER analytics_expense AFTER INSERT OR DELETE OR UPDATE ON expenses FOR EACH ROW EXECUTE FUNCTION analytics_capture_record();

CREATE TRIGGER analytics_expense_export_deletion BEFORE DELETE ON expenses FOR EACH ROW EXECUTE FUNCTION analytics_capture_expense_deletion();

CREATE TRIGGER analytics_fuel AFTER INSERT OR DELETE OR UPDATE ON fuel_logs FOR EACH ROW EXECUTE FUNCTION analytics_capture_record();

CREATE TRIGGER analytics_service AFTER INSERT OR DELETE OR UPDATE ON service_records FOR EACH ROW EXECUTE FUNCTION analytics_capture_record();

CREATE TRIGGER analytics_service_items AFTER INSERT OR DELETE OR UPDATE ON service_record_items FOR EACH ROW EXECUTE FUNCTION analytics_capture_service_items();

CREATE TRIGGER analytics_tenure AFTER INSERT OR DELETE ON organization_vehicles FOR EACH ROW EXECUTE FUNCTION analytics_capture_tenure();

CREATE TRIGGER attribute_ownership BEFORE INSERT OR UPDATE ON documents FOR EACH ROW EXECUTE FUNCTION attribute_vehicle_record();

CREATE TRIGGER attribute_ownership BEFORE INSERT OR UPDATE ON expenses FOR EACH ROW EXECUTE FUNCTION attribute_vehicle_record();

CREATE TRIGGER attribute_ownership BEFORE INSERT OR UPDATE ON fleet_incidents FOR EACH ROW EXECUTE FUNCTION attribute_vehicle_record();

CREATE TRIGGER attribute_ownership BEFORE INSERT OR UPDATE ON fuel_logs FOR EACH ROW EXECUTE FUNCTION attribute_vehicle_record();

CREATE TRIGGER attribute_ownership BEFORE INSERT OR UPDATE ON inspections FOR EACH ROW EXECUTE FUNCTION attribute_vehicle_record();

CREATE TRIGGER attribute_ownership BEFORE INSERT OR UPDATE ON media_objects FOR EACH ROW EXECUTE FUNCTION attribute_vehicle_record();

CREATE TRIGGER attribute_ownership BEFORE INSERT OR UPDATE ON parts FOR EACH ROW EXECUTE FUNCTION attribute_vehicle_record();

CREATE TRIGGER attribute_ownership BEFORE INSERT OR UPDATE ON plan_items FOR EACH ROW EXECUTE FUNCTION attribute_vehicle_record();

CREATE TRIGGER attribute_ownership BEFORE INSERT OR UPDATE ON service_records FOR EACH ROW EXECUTE FUNCTION attribute_vehicle_record();

CREATE TRIGGER attribute_ownership BEFORE INSERT OR UPDATE ON work_orders FOR EACH ROW EXECUTE FUNCTION attribute_vehicle_record();

CREATE TRIGGER currency_activation BEFORE UPDATE ON operational_currency_control FOR EACH ROW EXECUTE FUNCTION protect_currency_activation();

CREATE TRIGGER document_link_change AFTER INSERT OR DELETE ON document_links FOR EACH ROW EXECUTE FUNCTION track_document_link();

CREATE TRIGGER erp_expense_change AFTER INSERT OR DELETE OR UPDATE ON expenses FOR EACH ROW EXECUTE FUNCTION erp_capture_expense();

CREATE TRIGGER expense_currency_source BEFORE INSERT OR UPDATE ON expenses FOR EACH ROW EXECUTE FUNCTION inherit_expense_currency();

CREATE TRIGGER observe_ownership AFTER INSERT OR DELETE OR UPDATE ON organization_vehicles FOR EACH ROW EXECUTE FUNCTION observe_vehicle_ownership();

CREATE TRIGGER observe_ownership AFTER INSERT OR UPDATE OF user_id ON vehicles FOR EACH ROW EXECUTE FUNCTION observe_vehicle_ownership();

CREATE TRIGGER organization_change AFTER INSERT OR DELETE OR UPDATE ON documents FOR EACH ROW EXECUTE FUNCTION track_organization_record('document');

CREATE TRIGGER organization_change AFTER INSERT OR DELETE OR UPDATE ON expense_parts FOR EACH ROW EXECUTE FUNCTION track_organization_record('expense');

CREATE TRIGGER organization_change AFTER INSERT OR DELETE OR UPDATE ON expenses FOR EACH ROW EXECUTE FUNCTION track_organization_record('expense');

CREATE TRIGGER organization_change AFTER INSERT OR DELETE OR UPDATE ON fuel_logs FOR EACH ROW EXECUTE FUNCTION track_organization_record('fuel_log');

CREATE TRIGGER organization_change AFTER INSERT OR DELETE OR UPDATE ON parts FOR EACH ROW EXECUTE FUNCTION track_organization_record('part');

CREATE TRIGGER organization_change AFTER INSERT OR DELETE OR UPDATE ON plan_items FOR EACH ROW EXECUTE FUNCTION track_organization_record('plan_item');

CREATE TRIGGER organization_change AFTER INSERT OR DELETE OR UPDATE ON service_record_items FOR EACH ROW EXECUTE FUNCTION track_organization_record('service_record');

CREATE TRIGGER organization_change AFTER INSERT OR DELETE OR UPDATE ON service_record_parts FOR EACH ROW EXECUTE FUNCTION track_organization_record('service_record');

CREATE TRIGGER organization_change AFTER INSERT OR DELETE OR UPDATE ON service_records FOR EACH ROW EXECUTE FUNCTION track_organization_record('service_record');

CREATE TRIGGER organization_change AFTER INSERT OR DELETE OR UPDATE ON trips FOR EACH ROW EXECUTE FUNCTION track_organization_record('trip');

CREATE TRIGGER organization_change AFTER INSERT OR DELETE OR UPDATE ON vehicles FOR EACH ROW EXECUTE FUNCTION track_organization_record('vehicle');

CREATE TRIGGER organization_fuel_expense AFTER INSERT OR DELETE OR UPDATE ON fuel_logs FOR EACH ROW EXECUTE FUNCTION maintain_organization_expense();

CREATE TRIGGER organization_service_expense AFTER INSERT OR UPDATE ON service_records FOR EACH ROW WHEN ((NOT new.is_reading)) EXECUTE FUNCTION maintain_organization_expense();

CREATE TRIGGER organization_service_expense_delete AFTER DELETE ON service_records FOR EACH ROW WHEN ((NOT old.is_reading)) EXECUTE FUNCTION maintain_organization_expense();

CREATE TRIGGER record_revision BEFORE UPDATE ON documents FOR EACH ROW EXECUTE FUNCTION advance_vehicle_record_revision();

CREATE TRIGGER record_revision BEFORE UPDATE ON expenses FOR EACH ROW EXECUTE FUNCTION advance_vehicle_record_revision();

CREATE TRIGGER record_revision BEFORE UPDATE ON fuel_logs FOR EACH ROW EXECUTE FUNCTION advance_vehicle_record_revision();

CREATE TRIGGER record_revision BEFORE UPDATE ON parts FOR EACH ROW EXECUTE FUNCTION advance_vehicle_record_revision();

CREATE TRIGGER record_revision BEFORE UPDATE ON service_records FOR EACH ROW EXECUTE FUNCTION advance_vehicle_record_revision();

CREATE TRIGGER zz_currency_write BEFORE INSERT OR UPDATE ON expenses FOR EACH ROW EXECUTE FUNCTION enforce_operational_currency();

CREATE TRIGGER zz_currency_write BEFORE INSERT OR UPDATE ON fuel_logs FOR EACH ROW EXECUTE FUNCTION enforce_operational_currency();

CREATE TRIGGER zz_currency_write BEFORE INSERT OR UPDATE ON service_records FOR EACH ROW WHEN ((NOT new.is_reading)) EXECUTE FUNCTION enforce_operational_currency();

CREATE TRIGGER zz_currency_write BEFORE INSERT OR UPDATE ON vehicles FOR EACH ROW EXECUTE FUNCTION enforce_operational_currency();

CREATE TRIGGER zz_currency_write BEFORE INSERT OR UPDATE ON work_orders FOR EACH ROW EXECUTE FUNCTION enforce_operational_currency();

ALTER TABLE ONLY analytics_records
    ADD CONSTRAINT analytics_records_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY analytics_records
    ADD CONSTRAINT analytics_records_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE;

ALTER TABLE ONLY analytics_tenures
    ADD CONSTRAINT analytics_tenures_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY analytics_tenures
    ADD CONSTRAINT analytics_tenures_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE;

ALTER TABLE ONLY apple_subscriptions
    ADD CONSTRAINT apple_subscriptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY audit_events
    ADD CONSTRAINT audit_events_admin_user_id_fkey FOREIGN KEY (admin_user_id) REFERENCES users(id);

ALTER TABLE ONLY auth_challenges
    ADD CONSTRAINT auth_challenges_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY auth_identities
    ADD CONSTRAINT auth_identities_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY change_log
    ADD CONSTRAINT change_log_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY device_tokens
    ADD CONSTRAINT device_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY document_links
    ADD CONSTRAINT document_links_document_id_fkey FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE;

ALTER TABLE ONLY document_links
    ADD CONSTRAINT document_links_fuel_log_id_fkey FOREIGN KEY (fuel_log_id) REFERENCES fuel_logs(id) ON DELETE CASCADE;

ALTER TABLE ONLY document_links
    ADD CONSTRAINT document_links_service_record_id_fkey FOREIGN KEY (service_record_id) REFERENCES service_records(id) ON DELETE CASCADE;

ALTER TABLE ONLY documents
    ADD CONSTRAINT documents_admin_corrected_by_fkey FOREIGN KEY (admin_corrected_by) REFERENCES users(id);

ALTER TABLE ONLY documents
    ADD CONSTRAINT documents_created_by_fkey FOREIGN KEY (created_by) REFERENCES users(id);

ALTER TABLE ONLY documents
    ADD CONSTRAINT documents_ownership_period_id_fkey FOREIGN KEY (ownership_period_id) REFERENCES vehicle_ownership_periods(id);

ALTER TABLE ONLY documents
    ADD CONSTRAINT documents_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY driver_assignments
    ADD CONSTRAINT driver_assignments_assigned_by_fkey FOREIGN KEY (assigned_by) REFERENCES users(id);

ALTER TABLE ONLY driver_assignments
    ADD CONSTRAINT driver_assignments_driver_id_fkey FOREIGN KEY (driver_id) REFERENCES users(id);

ALTER TABLE ONLY driver_assignments
    ADD CONSTRAINT driver_assignments_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY driver_assignments
    ADD CONSTRAINT driver_assignments_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY driving_licenses
    ADD CONSTRAINT driving_licenses_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

ALTER TABLE ONLY email_tokens
    ADD CONSTRAINT email_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY erp_connections
    ADD CONSTRAINT erp_connections_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY erp_expense_heads
    ADD CONSTRAINT erp_expense_heads_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY erp_expense_versions
    ADD CONSTRAINT erp_expense_versions_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY erp_keys
    ADD CONSTRAINT erp_keys_connection_id_fkey FOREIGN KEY (connection_id) REFERENCES erp_connections(id) ON DELETE CASCADE;

ALTER TABLE ONLY expense_parts
    ADD CONSTRAINT expense_parts_expense_id_fkey FOREIGN KEY (expense_id) REFERENCES expenses(id) ON DELETE CASCADE;

ALTER TABLE ONLY expense_parts
    ADD CONSTRAINT expense_parts_part_id_fkey FOREIGN KEY (part_id) REFERENCES parts(id);

ALTER TABLE ONLY expenses
    ADD CONSTRAINT expenses_admin_corrected_by_fkey FOREIGN KEY (admin_corrected_by) REFERENCES users(id);

ALTER TABLE ONLY expenses
    ADD CONSTRAINT expenses_created_by_fkey FOREIGN KEY (created_by) REFERENCES users(id);

ALTER TABLE ONLY expenses
    ADD CONSTRAINT expenses_ownership_period_id_fkey FOREIGN KEY (ownership_period_id) REFERENCES vehicle_ownership_periods(id);

ALTER TABLE ONLY expenses
    ADD CONSTRAINT expenses_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY fleet_agreement_notices
    ADD CONSTRAINT fleet_agreement_notices_term_id_fkey FOREIGN KEY (term_id) REFERENCES fleet_agreement_terms(id);

ALTER TABLE ONLY fleet_agreement_term_vehicles
    ADD CONSTRAINT fleet_agreement_term_vehicles_term_id_fkey FOREIGN KEY (term_id) REFERENCES fleet_agreement_terms(id);

ALTER TABLE ONLY fleet_agreement_term_vehicles
    ADD CONSTRAINT fleet_agreement_term_vehicles_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY fleet_agreement_terms
    ADD CONSTRAINT fleet_agreement_terms_agreement_id_fkey FOREIGN KEY (agreement_id) REFERENCES fleet_agreements(id);

ALTER TABLE ONLY fleet_agreement_terms
    ADD CONSTRAINT fleet_agreement_terms_document_id_fkey FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE SET NULL;

ALTER TABLE ONLY fleet_agreements
    ADD CONSTRAINT fleet_agreements_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

ALTER TABLE ONLY fleet_agreements
    ADD CONSTRAINT fleet_agreements_responsible_member_id_fkey FOREIGN KEY (responsible_member_id) REFERENCES organization_members(id) ON DELETE SET NULL;

ALTER TABLE ONLY fleet_incident_photos
    ADD CONSTRAINT fleet_incident_photos_incident_id_fkey FOREIGN KEY (incident_id) REFERENCES fleet_incidents(id);

ALTER TABLE ONLY fleet_incident_photos
    ADD CONSTRAINT fleet_incident_photos_media_id_fkey FOREIGN KEY (media_id) REFERENCES media_objects(id);

ALTER TABLE ONLY fleet_incident_work_orders
    ADD CONSTRAINT fleet_incident_work_orders_incident_fk FOREIGN KEY (org_id, vehicle_id, incident_id) REFERENCES fleet_incidents(org_id, vehicle_id, id);

ALTER TABLE ONLY fleet_incident_work_orders
    ADD CONSTRAINT fleet_incident_work_orders_work_order_fk FOREIGN KEY (org_id, vehicle_id, work_order_id) REFERENCES work_orders(org_id, vehicle_id, id);

ALTER TABLE ONLY fleet_incidents
    ADD CONSTRAINT fleet_incidents_closed_by_fkey FOREIGN KEY (closed_by) REFERENCES users(id);

ALTER TABLE ONLY fleet_incidents
    ADD CONSTRAINT fleet_incidents_driver_at_event_id_fkey FOREIGN KEY (driver_at_event_id) REFERENCES users(id);

ALTER TABLE ONLY fleet_incidents
    ADD CONSTRAINT fleet_incidents_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

ALTER TABLE ONLY fleet_incidents
    ADD CONSTRAINT fleet_incidents_ownership_period_id_fkey FOREIGN KEY (ownership_period_id) REFERENCES vehicle_ownership_periods(id);

ALTER TABLE ONLY fleet_incidents
    ADD CONSTRAINT fleet_incidents_reported_by_fkey FOREIGN KEY (reported_by) REFERENCES users(id);

ALTER TABLE ONLY fleet_incidents
    ADD CONSTRAINT fleet_incidents_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY fuel_logs
    ADD CONSTRAINT fuel_logs_admin_corrected_by_fkey FOREIGN KEY (admin_corrected_by) REFERENCES users(id);

ALTER TABLE ONLY fuel_logs
    ADD CONSTRAINT fuel_logs_ownership_period_id_fkey FOREIGN KEY (ownership_period_id) REFERENCES vehicle_ownership_periods(id);

ALTER TABLE ONLY fuel_logs
    ADD CONSTRAINT fuel_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY fuel_logs
    ADD CONSTRAINT fuel_logs_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY fuel_types
    ADD CONSTRAINT fuel_types_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY gift_grants
    ADD CONSTRAINT gift_grants_code_id_fkey FOREIGN KEY (code_id) REFERENCES promotion_codes(id);

ALTER TABLE ONLY gift_grants
    ADD CONSTRAINT gift_grants_promotion_id_fkey FOREIGN KEY (promotion_id) REFERENCES promotions(id);

ALTER TABLE ONLY gift_grants
    ADD CONSTRAINT gift_grants_single_use_code_id_fkey FOREIGN KEY (single_use_code_id) REFERENCES promotion_codes(id);

ALTER TABLE ONLY gift_grants
    ADD CONSTRAINT gift_grants_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY inspection_templates
    ADD CONSTRAINT inspection_templates_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY inspections
    ADD CONSTRAINT inspections_driver_id_fkey FOREIGN KEY (driver_id) REFERENCES users(id);

ALTER TABLE ONLY inspections
    ADD CONSTRAINT inspections_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY inspections
    ADD CONSTRAINT inspections_ownership_period_id_fkey FOREIGN KEY (ownership_period_id) REFERENCES vehicle_ownership_periods(id);

ALTER TABLE ONLY inspections
    ADD CONSTRAINT inspections_template_id_fkey FOREIGN KEY (template_id) REFERENCES inspection_templates(id);

ALTER TABLE ONLY inspections
    ADD CONSTRAINT inspections_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY maintenance_catalog
    ADD CONSTRAINT maintenance_catalog_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY media_cleanup
    ADD CONSTRAINT media_cleanup_media_id_fkey FOREIGN KEY (media_id) REFERENCES media_objects(id) ON DELETE CASCADE;

ALTER TABLE ONLY media_objects
    ADD CONSTRAINT media_objects_owner_org_id_fkey FOREIGN KEY (owner_org_id) REFERENCES organizations(id);

ALTER TABLE ONLY media_objects
    ADD CONSTRAINT media_objects_ownership_period_id_fkey FOREIGN KEY (ownership_period_id) REFERENCES vehicle_ownership_periods(id);

ALTER TABLE ONLY media_objects
    ADD CONSTRAINT media_objects_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY media_objects
    ADD CONSTRAINT media_objects_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY notification_feed
    ADD CONSTRAINT notification_feed_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY notification_feed
    ADD CONSTRAINT notification_feed_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY organization_changes
    ADD CONSTRAINT organization_changes_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

ALTER TABLE ONLY organization_members
    ADD CONSTRAINT organization_members_invited_by_fkey FOREIGN KEY (invited_by) REFERENCES users(id);

ALTER TABLE ONLY organization_members
    ADD CONSTRAINT organization_members_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY organization_members
    ADD CONSTRAINT organization_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

ALTER TABLE ONLY organization_operations
    ADD CONSTRAINT organization_operations_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

ALTER TABLE ONLY organization_operations
    ADD CONSTRAINT organization_operations_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY organization_reviews
    ADD CONSTRAINT organization_reviews_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

ALTER TABLE ONLY organization_reviews
    ADD CONSTRAINT organization_reviews_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES users(id);

ALTER TABLE ONLY organization_reviews
    ADD CONSTRAINT organization_reviews_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY organization_vehicles
    ADD CONSTRAINT organization_vehicles_added_by_fkey FOREIGN KEY (added_by) REFERENCES users(id);

ALTER TABLE ONLY organization_vehicles
    ADD CONSTRAINT organization_vehicles_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY organization_vehicles
    ADD CONSTRAINT organization_vehicles_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY organization_workshops
    ADD CONSTRAINT organization_workshops_added_by_fkey FOREIGN KEY (added_by) REFERENCES users(id);

ALTER TABLE ONLY organization_workshops
    ADD CONSTRAINT organization_workshops_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY organization_workshops
    ADD CONSTRAINT organization_workshops_partner_id_fkey FOREIGN KEY (partner_id) REFERENCES partners(id) ON DELETE CASCADE;

ALTER TABLE ONLY organizations
    ADD CONSTRAINT organizations_activated_by_fkey FOREIGN KEY (activated_by) REFERENCES users(id);

ALTER TABLE ONLY organizations
    ADD CONSTRAINT organizations_admin_user_id_fkey FOREIGN KEY (admin_user_id) REFERENCES users(id);

ALTER TABLE ONLY organizations
    ADD CONSTRAINT organizations_created_by_fkey FOREIGN KEY (created_by) REFERENCES users(id);

ALTER TABLE ONLY ownership_migration_reviews
    ADD CONSTRAINT ownership_migration_reviews_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE;

ALTER TABLE ONLY parts
    ADD CONSTRAINT parts_admin_corrected_by_fkey FOREIGN KEY (admin_corrected_by) REFERENCES users(id);

ALTER TABLE ONLY parts
    ADD CONSTRAINT parts_created_by_fkey FOREIGN KEY (created_by) REFERENCES users(id);

ALTER TABLE ONLY parts
    ADD CONSTRAINT parts_ownership_period_id_fkey FOREIGN KEY (ownership_period_id) REFERENCES vehicle_ownership_periods(id);

ALTER TABLE ONLY parts
    ADD CONSTRAINT parts_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY plan_items
    ADD CONSTRAINT plan_items_created_by_fkey FOREIGN KEY (created_by) REFERENCES users(id);

ALTER TABLE ONLY plan_items
    ADD CONSTRAINT plan_items_ownership_period_id_fkey FOREIGN KEY (ownership_period_id) REFERENCES vehicle_ownership_periods(id);

ALTER TABLE ONLY plan_items
    ADD CONSTRAINT plan_items_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY plan_schedule_baselines
    ADD CONSTRAINT plan_schedule_baselines_plan_item_id_fkey FOREIGN KEY (plan_item_id) REFERENCES plan_items(id) ON DELETE CASCADE;

ALTER TABLE ONLY play_subscriptions
    ADD CONSTRAINT play_subscriptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY promotion_codes
    ADD CONSTRAINT promotion_codes_promotion_id_fkey FOREIGN KEY (promotion_id) REFERENCES promotions(id);

ALTER TABLE ONLY promotions
    ADD CONSTRAINT promotions_created_by_fkey FOREIGN KEY (created_by) REFERENCES users(id);

ALTER TABLE ONLY refresh_tokens
    ADD CONSTRAINT refresh_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY reminder_email_deliveries
    ADD CONSTRAINT reminder_email_deliveries_plan_item_id_fkey FOREIGN KEY (plan_item_id) REFERENCES plan_items(id) ON DELETE CASCADE;

ALTER TABLE ONLY reminder_email_deliveries
    ADD CONSTRAINT reminder_email_deliveries_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

ALTER TABLE ONLY reminder_email_deliveries
    ADD CONSTRAINT reminder_email_deliveries_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE;

ALTER TABLE ONLY route_events
    ADD CONSTRAINT route_events_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES users(id);

ALTER TABLE ONLY route_events
    ADD CONSTRAINT route_events_decision_by_fkey FOREIGN KEY (decision_by) REFERENCES users(id);

ALTER TABLE ONLY route_events
    ADD CONSTRAINT route_events_run_id_fkey FOREIGN KEY (run_id) REFERENCES route_runs(id);

ALTER TABLE ONLY route_runs
    ADD CONSTRAINT route_runs_assignment_id_fkey FOREIGN KEY (assignment_id) REFERENCES driver_assignments(id);

ALTER TABLE ONLY route_runs
    ADD CONSTRAINT route_runs_driver_id_fkey FOREIGN KEY (driver_id) REFERENCES users(id);

ALTER TABLE ONLY route_runs
    ADD CONSTRAINT route_runs_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

ALTER TABLE ONLY route_runs
    ADD CONSTRAINT route_runs_ownership_period_id_fkey FOREIGN KEY (ownership_period_id) REFERENCES vehicle_ownership_periods(id);

ALTER TABLE ONLY route_runs
    ADD CONSTRAINT route_runs_template_id_fkey FOREIGN KEY (template_id) REFERENCES route_templates(id);

ALTER TABLE ONLY route_runs
    ADD CONSTRAINT route_runs_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY route_templates
    ADD CONSTRAINT route_templates_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

ALTER TABLE ONLY service_record_items
    ADD CONSTRAINT service_record_items_service_record_id_fkey FOREIGN KEY (service_record_id) REFERENCES service_records(id) ON DELETE CASCADE;

ALTER TABLE ONLY service_record_parts
    ADD CONSTRAINT service_record_parts_part_id_fkey FOREIGN KEY (part_id) REFERENCES parts(id);

ALTER TABLE ONLY service_record_parts
    ADD CONSTRAINT service_record_parts_service_record_id_fkey FOREIGN KEY (service_record_id) REFERENCES service_records(id) ON DELETE CASCADE;

ALTER TABLE ONLY service_records
    ADD CONSTRAINT service_records_admin_corrected_by_fkey FOREIGN KEY (admin_corrected_by) REFERENCES users(id);

ALTER TABLE ONLY service_records
    ADD CONSTRAINT service_records_created_by_fkey FOREIGN KEY (created_by) REFERENCES users(id);

ALTER TABLE ONLY service_records
    ADD CONSTRAINT service_records_ownership_period_id_fkey FOREIGN KEY (ownership_period_id) REFERENCES vehicle_ownership_periods(id);

ALTER TABLE ONLY service_records
    ADD CONSTRAINT service_records_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY subscription_notices
    ADD CONSTRAINT subscription_notices_term_id_fkey FOREIGN KEY (term_id) REFERENCES subscription_terms(id);

ALTER TABLE ONLY subscription_terms
    ADD CONSTRAINT subscription_terms_created_by_fkey FOREIGN KEY (created_by) REFERENCES users(id);

ALTER TABLE ONLY subscription_terms
    ADD CONSTRAINT subscription_terms_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES organizations(id);

ALTER TABLE ONLY subscription_terms
    ADD CONSTRAINT subscription_terms_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY transferred_vehicles
    ADD CONSTRAINT transferred_vehicles_buyer_user_id_fkey FOREIGN KEY (buyer_user_id) REFERENCES users(id);

ALTER TABLE ONLY transferred_vehicles
    ADD CONSTRAINT transferred_vehicles_handover_id_fkey FOREIGN KEY (handover_id) REFERENCES vehicle_handovers(id);

ALTER TABLE ONLY transferred_vehicles
    ADD CONSTRAINT transferred_vehicles_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

ALTER TABLE ONLY transferred_vehicles
    ADD CONSTRAINT transferred_vehicles_reverted_by_fkey FOREIGN KEY (reverted_by) REFERENCES users(id);

ALTER TABLE ONLY transferred_vehicles
    ADD CONSTRAINT transferred_vehicles_transferred_by_fkey FOREIGN KEY (transferred_by) REFERENCES users(id);

ALTER TABLE ONLY transferred_vehicles
    ADD CONSTRAINT transferred_vehicles_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY transferred_vehicles
    ADD CONSTRAINT transferred_vehicles_warranty_instance_id_fkey FOREIGN KEY (warranty_instance_id) REFERENCES vehicle_warranties(id);

ALTER TABLE ONLY trip_amendments
    ADD CONSTRAINT trip_amendments_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES users(id);

ALTER TABLE ONLY trip_amendments
    ADD CONSTRAINT trip_amendments_trip_id_fkey FOREIGN KEY (trip_id) REFERENCES trips(id);

ALTER TABLE ONLY trip_expense_links
    ADD CONSTRAINT trip_expense_links_trip_id_fkey FOREIGN KEY (trip_id) REFERENCES trips(id);

ALTER TABLE ONLY trip_track_batches
    ADD CONSTRAINT trip_track_batches_trip_id_fkey FOREIGN KEY (trip_id) REFERENCES trips(id);

ALTER TABLE ONLY trip_track_summaries
    ADD CONSTRAINT trip_track_summaries_trip_id_fkey FOREIGN KEY (trip_id) REFERENCES trips(id);

ALTER TABLE ONLY trips
    ADD CONSTRAINT trips_admin_corrected_by_fkey FOREIGN KEY (admin_corrected_by) REFERENCES users(id);

ALTER TABLE ONLY trips
    ADD CONSTRAINT trips_created_by_fkey FOREIGN KEY (created_by) REFERENCES users(id);

ALTER TABLE ONLY trips
    ADD CONSTRAINT trips_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

ALTER TABLE ONLY trips
    ADD CONSTRAINT trips_ownership_period_id_fkey FOREIGN KEY (ownership_period_id) REFERENCES vehicle_ownership_periods(id);

ALTER TABLE ONLY trips
    ADD CONSTRAINT trips_route_run_id_fkey FOREIGN KEY (route_run_id) REFERENCES route_runs(id);

ALTER TABLE ONLY trips
    ADD CONSTRAINT trips_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY vehicle_handover_events
    ADD CONSTRAINT vehicle_handover_events_buyer_user_id_fkey FOREIGN KEY (buyer_user_id) REFERENCES users(id);

ALTER TABLE ONLY vehicle_handover_events
    ADD CONSTRAINT vehicle_handover_events_handover_id_fkey FOREIGN KEY (handover_id) REFERENCES vehicle_handovers(id) ON DELETE CASCADE;

ALTER TABLE ONLY vehicle_handovers
    ADD CONSTRAINT vehicle_handovers_buyer_user_id_fkey FOREIGN KEY (buyer_user_id) REFERENCES users(id);

ALTER TABLE ONLY vehicle_handovers
    ADD CONSTRAINT vehicle_handovers_cancelled_by_fkey FOREIGN KEY (cancelled_by) REFERENCES users(id);

ALTER TABLE ONLY vehicle_handovers
    ADD CONSTRAINT vehicle_handovers_completed_by_fkey FOREIGN KEY (completed_by) REFERENCES users(id);

ALTER TABLE ONLY vehicle_handovers
    ADD CONSTRAINT vehicle_handovers_created_by_fkey FOREIGN KEY (created_by) REFERENCES users(id);

ALTER TABLE ONLY vehicle_handovers
    ADD CONSTRAINT vehicle_handovers_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY vehicle_handovers
    ADD CONSTRAINT vehicle_handovers_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES users(id);

ALTER TABLE ONLY vehicle_handovers
    ADD CONSTRAINT vehicle_handovers_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY vehicle_handovers
    ADD CONSTRAINT vehicle_handovers_warranty_template_id_fkey FOREIGN KEY (warranty_template_id) REFERENCES warranty_templates(id);

ALTER TABLE ONLY vehicle_import_jobs
    ADD CONSTRAINT vehicle_import_jobs_created_by_fkey FOREIGN KEY (created_by) REFERENCES users(id);

ALTER TABLE ONLY vehicle_import_jobs
    ADD CONSTRAINT vehicle_import_jobs_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY vehicle_ownership_periods
    ADD CONSTRAINT vehicle_ownership_periods_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

ALTER TABLE ONLY vehicle_ownership_periods
    ADD CONSTRAINT vehicle_ownership_periods_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY vehicle_ownership_periods
    ADD CONSTRAINT vehicle_ownership_periods_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE;

ALTER TABLE ONLY vehicle_share_invitations
    ADD CONSTRAINT vehicle_share_invitations_accepted_by_fkey FOREIGN KEY (accepted_by) REFERENCES users(id);

ALTER TABLE ONLY vehicle_share_invitations
    ADD CONSTRAINT vehicle_share_invitations_invited_by_fkey FOREIGN KEY (invited_by) REFERENCES users(id);

ALTER TABLE ONLY vehicle_share_invitations
    ADD CONSTRAINT vehicle_share_invitations_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE;

ALTER TABLE ONLY vehicle_shares
    ADD CONSTRAINT vehicle_shares_granted_by_fkey FOREIGN KEY (granted_by) REFERENCES users(id);

ALTER TABLE ONLY vehicle_shares
    ADD CONSTRAINT vehicle_shares_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

ALTER TABLE ONLY vehicle_shares
    ADD CONSTRAINT vehicle_shares_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE;

ALTER TABLE ONLY vehicle_warranties
    ADD CONSTRAINT vehicle_warranties_template_id_fkey FOREIGN KEY (template_id) REFERENCES warranty_templates(id);

ALTER TABLE ONLY vehicle_warranties
    ADD CONSTRAINT vehicle_warranties_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY vehicles
    ADD CONSTRAINT vehicles_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE ONLY warranty_template_workshops
    ADD CONSTRAINT warranty_template_workshops_partner_id_fkey FOREIGN KEY (partner_id) REFERENCES partners(id);

ALTER TABLE ONLY warranty_template_workshops
    ADD CONSTRAINT warranty_template_workshops_template_id_fkey FOREIGN KEY (template_id) REFERENCES warranty_templates(id) ON DELETE CASCADE;

ALTER TABLE ONLY warranty_templates
    ADD CONSTRAINT warranty_templates_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY work_orders
    ADD CONSTRAINT work_orders_assigned_to_fkey FOREIGN KEY (assigned_to) REFERENCES users(id);

ALTER TABLE ONLY work_orders
    ADD CONSTRAINT work_orders_cancelled_by_fkey FOREIGN KEY (cancelled_by) REFERENCES users(id);

ALTER TABLE ONLY work_orders
    ADD CONSTRAINT work_orders_completed_service_record_id_fkey FOREIGN KEY (completed_service_record_id) REFERENCES service_records(id) ON DELETE SET NULL;

ALTER TABLE ONLY work_orders
    ADD CONSTRAINT work_orders_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

ALTER TABLE ONLY work_orders
    ADD CONSTRAINT work_orders_ownership_period_id_fkey FOREIGN KEY (ownership_period_id) REFERENCES vehicle_ownership_periods(id);

ALTER TABLE ONLY work_orders
    ADD CONSTRAINT work_orders_plan_item_id_fkey FOREIGN KEY (plan_item_id) REFERENCES plan_items(id) ON DELETE SET NULL;

ALTER TABLE ONLY work_orders
    ADD CONSTRAINT work_orders_reported_by_fkey FOREIGN KEY (reported_by) REFERENCES users(id);

ALTER TABLE ONLY work_orders
    ADD CONSTRAINT work_orders_resolved_by_fkey FOREIGN KEY (resolved_by) REFERENCES users(id);

ALTER TABLE ONLY work_orders
    ADD CONSTRAINT work_orders_vehicle_id_fkey FOREIGN KEY (vehicle_id) REFERENCES vehicles(id);

ALTER TABLE ONLY workshop_members
    ADD CONSTRAINT workshop_members_invited_by_fkey FOREIGN KEY (invited_by) REFERENCES users(id);

ALTER TABLE ONLY workshop_members
    ADD CONSTRAINT workshop_members_partner_id_fkey FOREIGN KEY (partner_id) REFERENCES partners(id) ON DELETE CASCADE;

ALTER TABLE ONLY workshop_members
    ADD CONSTRAINT workshop_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
