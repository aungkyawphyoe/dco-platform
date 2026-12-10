CREATE TABLE IF NOT EXISTS account_deletion_cleanup (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  kind text NOT NULL CHECK (kind IN ('media', 'apple')),
  payload text NOT NULL,
  next_attempt_at timestamptz NOT NULL DEFAULT now()
);

CREATE OR REPLACE FUNCTION erase_personal_account(target uuid) RETURNS void AS $$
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
$$ LANGUAGE plpgsql;
