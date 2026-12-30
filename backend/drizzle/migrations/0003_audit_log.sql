ALTER TABLE audit_events
  ALTER COLUMN admin_user_id DROP NOT NULL,
  ADD COLUMN scope text,
  ADD COLUMN org_id uuid,
  ADD COLUMN operation_id uuid,
  ADD COLUMN snapshot jsonb,
  ADD COLUMN snapshot_version integer NOT NULL DEFAULT 1,
  ADD CONSTRAINT audit_scope CHECK (
    (scope IS NULL AND org_id IS NULL AND snapshot IS NULL AND operation_id IS NULL)
    OR (scope IS NOT NULL AND snapshot IS NOT NULL AND
      ((scope = 'fleet' AND org_id IS NOT NULL) OR (scope = 'platform' AND org_id IS NULL)))
  );

CREATE VIEW audit_feed AS
  SELECT id, at, scope, org_id, operation_id, snapshot
  FROM audit_events WHERE scope IS NOT NULL AND snapshot_version = 1;

CREATE FUNCTION project_legacy_audit() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
  ctx jsonb := nullif(current_setting('autox.audit', true), '')::jsonb;
  kind text;
  verb text;
  target text;
  tenant text;
  diff jsonb := '[]';
  uuid_pattern constant text := '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$';
  actor_name text;
  actor_role text;
BEGIN
  IF ctx IS NOT NULL AND NEW.action NOT IN ('user.send_password_reset', 'organization.invite_resend',
      'fleet.member.reset_password', 'legacy.reconcile') THEN RETURN NEW; END IF;

  SELECT m.item, m.action_label, NEW.detail->>m.key, NEW.detail->>m.org_key
    INTO kind, verb, target, tenant
  FROM (VALUES
    ('fleet_work_order_changed', 'Work order', 'Updated', 'workOrderId', 'orgId'),
    ('fleet_incident_reported', 'Incident', 'Reported', 'incidentId', 'orgId'),
    ('fleet_incident_updated', 'Incident', 'Updated', 'incidentId', 'orgId'),
    ('fleet_incident_closed', 'Incident', 'Closed', 'incidentId', 'orgId'),
    ('fleet_incident_reopened', 'Incident', 'Reopened', 'incidentId', 'orgId'),
    ('fleet_incident_repair_linked', 'Incident', 'Linked repair', 'incidentId', 'orgId'),
    ('fleet_incident_repair_created', 'Incident', 'Created repair', 'incidentId', 'orgId'),
    ('fleet_agreement_created', 'Agreement', 'Created', 'agreementId', 'orgId'),
    ('fleet_agreement_renewed', 'Agreement', 'Renewed', 'agreementId', 'orgId'),
    ('fleet_agreement_term_updated', 'Agreement', 'Updated', 'agreementId', 'orgId'),
    ('fleet_agreement_owner_changed', 'Agreement', 'Reassigned', 'agreementId', 'orgId'),
    ('fleet_agreement_archived', 'Agreement', 'Archived', 'agreementId', 'orgId'),
    ('fleet.document.post', 'Document', 'Created', 'document_id', 'organization_id'),
    ('fleet.document.patch', 'Document', 'Updated', 'document_id', 'organization_id'),
    ('fleet.document.delete', 'Document', 'Deleted', 'document_id', 'organization_id'),
    ('fleet.member.reset_password', 'Member', 'Reset password', 'userId', 'orgId'),
    ('erp.connection.created', 'ERP connection', 'Created', 'connectionId', 'orgId'),
    ('erp.connection.rotate', 'ERP connection', 'Rotated key', 'connectionId', 'orgId'),
    ('erp.connection.retire', 'ERP connection', 'Retired key', 'connectionId', 'orgId'),
    ('erp.connection.revoke', 'ERP connection', 'Revoked', 'connectionId', 'orgId'),
    ('user.create', 'User', 'Created', 'userId', NULL),
    ('user.delete', 'User', 'Deleted', 'userId', NULL),
    ('user.deactivate', 'User', 'Deactivated', 'userId', NULL),
    ('user.reactivate', 'User', 'Reactivated', 'userId', NULL),
    ('user.send_password_reset', 'User', 'Sent password reset', 'userId', NULL),
    ('user.profile_update', 'User', 'Updated profile', 'userId', NULL),
    ('user.access_update', 'User', 'Updated access', 'userId', NULL),
    ('user.role_change', 'User', 'Changed role', 'userId', NULL),
    ('user.plan_change', 'User', 'Changed plan', 'userId', NULL),
    ('legacy.reconcile', 'Transfer', 'Reconciled', 'transfer_id', NULL),
    ('partner.create', 'Partner', 'Created', 'partnerId', NULL),
    ('partner.update', 'Partner', 'Updated', 'partnerId', NULL),
    ('workshop.account_link', 'Workshop', 'Linked account', 'partnerId', NULL),
    ('promotion.create', 'Promotion', 'Created', 'promotionId', NULL),
    ('promotion.disable', 'Promotion', 'Disabled', 'promotionId', NULL),
    ('organization.create', 'Organization', 'Created', 'organizationId', NULL),
    ('organization.update', 'Organization', 'Updated', 'organizationId', NULL),
    ('organization.invite_resend', 'Organization', 'Resent invitation', 'organizationId', NULL),
    ('organization.active', 'Organization', 'Activated', 'organizationId', NULL),
    ('organization.suspended', 'Organization', 'Suspended', 'organizationId', NULL),
    ('organization.archived', 'Organization', 'Archived', 'organizationId', NULL),
    ('subscription.migrate', 'Subscription', 'Migrated', 'organizationId', NULL),
    ('subscription.free_vehicle', 'Subscription', 'Changed free vehicle', 'userId', NULL)
  ) AS m(code,item,action_label,key,org_key)
  WHERE m.code = NEW.action AND (m.org_key IS NULL OR NEW.detail->>m.org_key ~ uuid_pattern);

  IF NEW.action = 'pricing.publish' THEN
    kind := 'Pricing'; verb := 'Published'; target := 'catalog';
  ELSIF NEW.action IN ('mobile_release.publish','mobile_release.withdraw') AND NEW.detail->>'platform' IN ('ios','android') THEN
    kind := 'Mobile release';
    verb := CASE NEW.action WHEN 'mobile_release.publish' THEN 'Published' ELSE 'Withdrawn' END;
    target := NEW.detail->>'platform';
  ELSIF NEW.action IN ('catalog.create','catalog.update','catalog.delete') AND NEW.detail->>'catalogKey' ~ '^[a-z0-9_]{1,50}$' THEN
    kind := 'Maintenance template';
    verb := CASE NEW.action WHEN 'catalog.create' THEN 'Created' WHEN 'catalog.update' THEN 'Updated' ELSE 'Deleted' END;
    target := NEW.detail->>'catalogKey';
  ELSIF NEW.action IN ('subscription.create','subscription.correct','subscription.extend','subscription.revoke','subscription.upgrade',
                       'subscription.downgrade','subscription.renew','subscription.cancel') THEN
    kind := 'Subscription';
    verb := 'Changed subscription';
    target := coalesce(NEW.detail#>>'{after,id}', NEW.detail#>>'{before,id}');
  END IF;
  IF kind IS NULL OR target IS NULL OR (target !~ uuid_pattern AND kind NOT IN ('Pricing','Mobile release','Maintenance template')) THEN RETURN NEW; END IF;
  IF NEW.action = 'fleet_work_order_changed'
    AND NEW.detail#>>'{before,status}' IN ('reported','in_progress','completed','cancelled')
    AND NEW.detail#>>'{after,status}' IN ('reported','in_progress','completed','cancelled')
    AND NEW.detail#>>'{before,status}' <> NEW.detail#>>'{after,status}' THEN
    diff := jsonb_build_array(jsonb_build_object('field','Status','before',NEW.detail#>>'{before,status}',
      'after',NEW.detail#>>'{after,status}'));
  END IF;

  IF target ~ uuid_pattern THEN target := lower(target); END IF;
  NEW.org_id := tenant::uuid;
  NEW.scope := CASE WHEN tenant IS NULL THEN 'platform' ELSE 'fleet' END;
  IF ctx IS NOT NULL THEN
    SELECT username INTO actor_name FROM users WHERE id = NEW.admin_user_id;
    SELECT role::text INTO actor_role FROM organization_members WHERE user_id = NEW.admin_user_id AND org_id = NEW.org_id;
    actor_role := coalesce(actor_role,ctx->>'role');
    NEW.operation_id := (ctx->>'operationId')::uuid;
  END IF;
  NEW.snapshot := jsonb_build_object('username',actor_name,'role',actor_role,'source',coalesce(ctx->>'source','Unknown'),
    'action',verb,'itemType',kind,'itemId',target,'itemLabel',kind || ' ' || left(target,8),
    'vehicle',NULL,'summary',verb || ' · ' || kind,'changes',diff);
  RETURN NEW;
END $$;

CREATE TRIGGER project_legacy_audit BEFORE INSERT OR UPDATE OF scope ON audit_events
  FOR EACH ROW WHEN (NEW.scope IS NULL) EXECUTE FUNCTION project_legacy_audit();
UPDATE audit_events SET scope = NULL WHERE scope IS NULL;

CREATE INDEX audit_feed_page_idx ON audit_events (scope, org_id, at DESC, id DESC) WHERE scope IS NOT NULL;
CREATE INDEX audit_feed_operation_idx ON audit_events (scope, org_id, operation_id)
  WHERE operation_id IS NOT NULL;
CREATE INDEX audit_feed_item_idx ON audit_events (scope, org_id, (snapshot->>'itemId'))
  WHERE scope IS NOT NULL;

CREATE FUNCTION audit_field_value(data jsonb, field_name text) RETURNS text
LANGUAGE sql IMMUTABLE AS $$
  SELECT (data->>field_name) || coalesce(' ' || CASE
    WHEN field_name = 'amount' THEN coalesce(data->>'unit', data->>'currency')
    WHEN field_name IN ('cost','total_cost','completion_cost','line_cost') THEN data->>'currency'
    WHEN field_name = 'purchase_price' THEN data->>'purchase_currency'
    WHEN field_name = 'mileage' THEN data->>'mileage_unit'
    WHEN field_name IN ('start_odometer','end_odometer') THEN data->>'odometer_unit'
  END, '');
$$;

CREATE FUNCTION capture_audit_event() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
  ctx jsonb := nullif(current_setting('autox.audit', true), '')::jsonb;
  actor uuid := (ctx->>'actorId')::uuid;
  origin text := coalesce(ctx->>'source','Unknown');
  platform boolean := coalesce(ctx->>'role' = 'admin',false) OR origin = 'Admin';
  actor_name text;
  actor_role text;
  before_row jsonb;
  after_row jsonb;
  current_row jsonb;
  tenant uuid;
  vehicle_key uuid;
  period_key uuid;
  record_currency text;
  vehicle_info jsonb;
  target text;
  label text;
  kind text := TG_ARGV[0];
  verb text := CASE TG_OP WHEN 'INSERT' THEN 'Created' WHEN 'DELETE' THEN 'Deleted' ELSE 'Updated' END;
  changes jsonb;
  links jsonb;
  summary text;
  ignored constant text[] := ARRAY['updated_at','revision','admin_corrected_by','auth_version','last_used_at',
    'currency_locked_at','prior_warranty_snapshot','request_fingerprint','submission_fingerprint','request_id','version_counter','price_version','version'];
BEGIN
  IF ctx IS NULL THEN RETURN NULL; END IF;
  before_row := coalesce(to_jsonb(OLD), '{}'::jsonb);
  after_row := coalesce(to_jsonb(NEW), '{}'::jsonb);
  IF TG_OP = 'UPDATE' AND before_row - ignored = after_row - ignored
      AND (TG_TABLE_NAME <> 'mobile_releases' OR before_row->>'version' = after_row->>'version') THEN RETURN NULL; END IF;
  current_row := CASE WHEN TG_OP = 'DELETE' THEN before_row ELSE after_row END;
  tenant := (current_row->>'org_id')::uuid;
  period_key := (current_row->>'ownership_period_id')::uuid;
  vehicle_key := (current_row->>'vehicle_id')::uuid;
  target := coalesce(current_row->>'id', current_row->>'platform');

  IF TG_TABLE_NAME IN ('play_subscriptions','apple_subscriptions') THEN
    IF origin NOT IN ('Integration','System') THEN RETURN NULL; END IF;
    platform := true;
    target := current_row->>'user_id';
    SELECT username INTO label FROM users WHERE id = target::uuid;
  END IF;
  IF platform THEN
    IF TG_TABLE_NAME NOT IN ('users','organizations','partners','workshop_members','maintenance_catalog',
        'plans','subscription_terms','promotions','mobile_releases','operational_currency_control',
        'apple_subscriptions','play_subscriptions','vehicle_handovers') THEN
      RETURN NULL;
    END IF;
    tenant := NULL;
    actor_role := ctx->>'role';
    IF TG_TABLE_NAME = 'vehicle_handovers' THEN
      IF TG_OP <> 'UPDATE' OR after_row->>'status' IS DISTINCT FROM 'corrected' THEN RETURN NULL; END IF;
      verb := 'Corrected';
      SELECT name INTO label FROM organizations WHERE id = (current_row->>'org_id')::uuid;
    ELSIF TG_TABLE_NAME = 'mobile_releases' THEN
      verb := CASE TG_OP WHEN 'DELETE' THEN 'Withdrawn' ELSE 'Published' END;
    ELSIF TG_TABLE_NAME = 'plans' THEN verb := 'Published';
    ELSIF TG_TABLE_NAME = 'organizations' AND TG_OP = 'UPDATE' AND before_row->>'status' <> after_row->>'status' THEN
      verb := CASE after_row->>'status' WHEN 'active' THEN 'Activated' WHEN 'suspended' THEN 'Suspended'
        WHEN 'archived' THEN 'Archived' ELSE 'Updated' END;
      INSERT INTO audit_events(scope,org_id,action,detail,snapshot)
      VALUES ('fleet',target::uuid,'organization.status','{}',jsonb_build_object(
        'username','System admin','role','System admin','source','Admin','action',verb,
        'itemType','Organization','itemId',target,'itemLabel',current_row->>'name','vehicle',NULL,
        'summary','Status changed from ' || (before_row->>'status') || ' to ' || (after_row->>'status'),
        'changes',jsonb_build_array(jsonb_build_object('field','Status','before',before_row->>'status','after',after_row->>'status'))));
    END IF;
    IF TG_TABLE_NAME = 'subscription_terms' THEN
      SELECT name INTO label FROM organizations WHERE id = (current_row->>'organization_id')::uuid;
      IF label IS NULL THEN SELECT username INTO label FROM users WHERE id = (current_row->>'user_id')::uuid; END IF;
    END IF;
    IF TG_TABLE_NAME = 'operational_currency_control' THEN target := 'currency'; END IF;
  ELSE
    CASE TG_TABLE_NAME
      WHEN 'organizations' THEN
        tenant := target::uuid;
        before_row := before_row || jsonb_build_object('threshold_mode',before_row#>>'{settings,lemon_threshold,mode}',
          'threshold_value',before_row#>>'{settings,lemon_threshold,value}');
        after_row := after_row || jsonb_build_object('threshold_mode',after_row#>>'{settings,lemon_threshold,mode}',
          'threshold_value',after_row#>>'{settings,lemon_threshold,value}');
      WHEN 'driving_licenses' THEN
        SELECT m.org_id, u.username INTO tenant, label FROM organization_members m JOIN users u ON u.id = m.user_id
          WHERE m.user_id = (current_row->>'user_id')::uuid AND m.status = 'active' AND m.role = 'org_driver'
            AND (m.user_id = actor OR m.org_id = (ctx->>'orgId')::uuid);
      WHEN 'fuel_types' THEN
        SELECT org_id INTO tenant FROM organization_members WHERE user_id = (current_row->>'user_id')::uuid
          AND status = 'active' AND (role = 'org_driver' OR org_id = (ctx->>'orgId')::uuid);
      WHEN 'vehicles' THEN
        IF TG_OP = 'INSERT' THEN RETURN NULL; END IF;
        vehicle_key := target::uuid;
      WHEN 'organization_vehicles' THEN
        target := vehicle_key::text;
        IF TG_OP = 'DELETE' THEN verb := 'Removed'; END IF;
      WHEN 'organization_members' THEN
        target := current_row->>'user_id';
        SELECT username INTO label FROM users WHERE id = target::uuid;
      WHEN 'organization_workshops' THEN
        SELECT name INTO label FROM partners WHERE id = (current_row->>'partner_id')::uuid;
      WHEN 'erp_keys' THEN
        SELECT org_id,name INTO tenant,label FROM erp_connections WHERE id = (current_row->>'connection_id')::uuid;
      WHEN 'fleet_agreement_terms' THEN
        SELECT org_id INTO tenant FROM fleet_agreements WHERE id = (current_row->>'agreement_id')::uuid;
      WHEN 'fleet_agreement_term_vehicles' THEN
        SELECT a.org_id INTO tenant FROM fleet_agreement_terms t JOIN fleet_agreements a ON a.id=t.agreement_id
          WHERE t.id = (current_row->>'term_id')::uuid;
        target := concat_ws(':',current_row->>'term_id',vehicle_key);
      WHEN 'fleet_incident_work_orders' THEN
        target := concat_ws(':',current_row->>'incident_id',current_row->>'work_order_id');
      WHEN 'route_events' THEN
        SELECT org_id,vehicle_id INTO tenant,vehicle_key FROM route_runs WHERE id = (current_row->>'run_id')::uuid;
      WHEN 'trip_expense_links','trip_amendments' THEN
        SELECT org_id,vehicle_id INTO tenant,vehicle_key FROM trips WHERE id = (current_row->>'trip_id')::uuid;
        target := coalesce(target,concat_ws(':',current_row->>'trip_id',current_row->>'source_id'));
      WHEN 'expense_parts' THEN
        SELECT vehicle_id, ownership_period_id INTO vehicle_key, period_key FROM expenses WHERE id = (current_row->>'expense_id')::uuid;
      WHEN 'service_record_items','service_record_parts' THEN
        SELECT vehicle_id, ownership_period_id, currency INTO vehicle_key, period_key, record_currency FROM service_records WHERE id = (current_row->>'service_record_id')::uuid;
      WHEN 'document_links' THEN
        SELECT vehicle_id, ownership_period_id INTO vehicle_key, period_key FROM documents WHERE id = (current_row->>'document_id')::uuid;
      WHEN 'warranty_template_workshops','vehicle_warranties' THEN
        SELECT org_id INTO tenant FROM warranty_templates WHERE id = (current_row->>'template_id')::uuid;
      ELSE NULL;
    END CASE;

    IF period_key IS NOT NULL THEN
      SELECT org_id INTO tenant FROM vehicle_ownership_periods
        WHERE id = period_key AND vehicle_id = vehicle_key;
    ELSIF current_row ? 'ownership_period_id' OR TG_TABLE_NAME IN
        ('document_links','expense_parts','service_record_items','service_record_parts') THEN
      SELECT org_id INTO tenant FROM vehicle_ownership_periods p
        WHERE p.vehicle_id = vehicle_key AND p.ended_at IS NULL AND p.origin = 'legacy_baseline'
          AND NOT EXISTS (SELECT FROM transferred_vehicles WHERE vehicle_id = vehicle_key);
    ELSIF TG_TABLE_NAME = 'vehicles' THEN
      SELECT org_id INTO tenant FROM organization_vehicles WHERE vehicle_id = vehicle_key;
    END IF;
    IF tenant IS NULL OR (ctx->>'orgId' IS NOT NULL AND tenant <> (ctx->>'orgId')::uuid) THEN RETURN NULL; END IF;
    SELECT role::text INTO actor_role FROM organization_members WHERE org_id = tenant AND user_id = actor;
    IF origin = 'Workshop' AND ctx->>'role' = 'workshop' THEN actor_role := 'workshop'; END IF;
    IF vehicle_key IS NOT NULL THEN
      SELECT jsonb_build_object('id',v.id,'name',v.name,'licensePlate',v.license_plate) INTO vehicle_info
        FROM vehicles v WHERE v.id = vehicle_key AND
        (TG_TABLE_NAME = 'organization_vehicles' OR EXISTS (
          SELECT FROM organization_vehicles ov WHERE ov.vehicle_id = v.id AND ov.org_id = tenant));
      IF vehicle_info IS NULL AND TG_TABLE_NAME IN ('transferred_vehicles','vehicle_handovers')
          AND current_row#>>'{vehicle_snapshot,id}' = vehicle_key::text
          AND current_row#>>'{vehicle_snapshot,name}' IS NOT NULL AND current_row#>>'{vehicle_snapshot,plate}' IS NOT NULL THEN
        vehicle_info := jsonb_build_object('id',vehicle_key,'name',current_row#>>'{vehicle_snapshot,name}',
          'licensePlate',current_row#>>'{vehicle_snapshot,plate}');
      END IF;
      IF kind = 'Vehicle' THEN label := vehicle_info->>'name'; END IF;
    END IF;
  END IF;

  SELECT username INTO actor_name FROM users WHERE id = actor;
  IF actor IS NULL AND origin IN ('Integration','System') THEN
    actor_name := origin;
    actor_role := origin;
  END IF;
  label := coalesce(nullif(label,''),nullif(current_row->>'username',''),nullif(current_row->>'name',''),
    current_row->>'platform',kind || ' ' || left(target,8));
  IF TG_OP = 'UPDATE' THEN
    IF TG_TABLE_NAME = 'users' AND after_row->>'role' IS DISTINCT FROM before_row->>'role' THEN verb := 'Changed role';
    ELSIF TG_TABLE_NAME = 'users' AND after_row->>'status' <> before_row->>'status' THEN
      verb := CASE after_row->>'status' WHEN 'active' THEN 'Reactivated' ELSE 'Deactivated' END;
    ELSIF TG_TABLE_NAME = 'promotions' AND after_row->>'enabled' = 'false' THEN verb := 'Disabled';
    ELSIF TG_TABLE_NAME = 'organization_reviews' AND after_row->>'status' IN ('accepted','rejected') THEN
      verb := CASE after_row->>'status' WHEN 'accepted' THEN 'Approved' ELSE 'Rejected' END;
    ELSIF TG_TABLE_NAME = 'vehicle_handovers' AND after_row->>'reviewed_revision' IS NOT NULL
        AND after_row->>'reviewed_revision' IS DISTINCT FROM before_row->>'reviewed_revision' THEN verb := 'Reviewed';
    ELSIF after_row->>'status' = 'completed' AND before_row->>'status' IS DISTINCT FROM 'completed' THEN verb := 'Completed';
    ELSIF after_row->>'closed_at' IS NULL AND before_row->>'closed_at' IS NOT NULL THEN verb := 'Reopened';
    ELSIF after_row->>'archived' = 'true' AND before_row->>'archived' = 'false' THEN verb := 'Archived';
    ELSIF after_row->>'revoked_at' IS NOT NULL AND before_row->>'revoked_at' IS NULL THEN verb := 'Revoked';
    ELSIF after_row->>'closed_at' IS NOT NULL AND before_row->>'closed_at' IS NULL THEN verb := 'Closed';
    ELSIF after_row->>'assigned_to' IS NOT NULL AND before_row->>'assigned_to' IS DISTINCT FROM after_row->>'assigned_to' THEN verb := 'Assigned';
    END IF;
  END IF;

  IF TG_TABLE_NAME = 'service_record_items' THEN
    before_row := before_row || jsonb_build_object('currency',record_currency);
    after_row := after_row || jsonb_build_object('currency',record_currency);
  END IF;
  SELECT coalesce(jsonb_agg(jsonb_build_object(
    'field',upper(left(k,1)) || replace(substr(k,2),'_',' '),
    'before',audit_field_value(before_row,k),'after',audit_field_value(after_row,k)) ORDER BY pos), '[]')
    INTO changes FROM unnest(string_to_array(TG_ARGV[1], ' ')) WITH ORDINALITY AS fields(k,pos)
    WHERE before_row->>k IS DISTINCT FROM after_row->>k
      AND coalesce(jsonb_typeof(before_row->k),'null') NOT IN ('array','object')
      AND coalesce(jsonb_typeof(after_row->k),'null') NOT IN ('array','object');

  IF TG_TABLE_NAME = 'driving_licenses' THEN
    changes := jsonb_build_array(jsonb_build_object('field','License details',
      'before',CASE WHEN TG_OP <> 'INSERT' THEN 'Hidden' END,'after',CASE WHEN TG_OP <> 'DELETE' THEN 'Hidden' END));
  ELSIF TG_OP = 'UPDATE' AND changes = '[]'::jsonb THEN
    changes := '[{"field":"Restricted details","before":"Hidden","after":"Hidden"}]'::jsonb;
  END IF;

  SELECT coalesce(jsonb_agg(value),'[]') INTO links FROM jsonb_each_text(current_row)
    WHERE key IN ('work_order_id','incident_id','completed_service_record_id','plan_item_id','source_id',
      'trip_id','route_run_id','run_id','assignment_id','handover_id','agreement_id','term_id','document_id',
      'service_record_id','fuel_log_id','expense_id','part_id','connection_id','template_id','warranty_template_id') AND value IS NOT NULL;
  IF TG_TABLE_NAME = 'organization_reviews' AND current_row#>>'{operation,entity_id}' ~ '^[a-fA-F0-9-]{36}$' THEN
    links := links || jsonb_build_array(lower(current_row#>>'{operation,entity_id}'));
  END IF;
  IF kind = 'Work order' THEN
    SELECT links || coalesce(jsonb_agg(incident_id),'[]') INTO links FROM fleet_incident_work_orders
      WHERE work_order_id = target::uuid AND org_id = tenant;
  END IF;
  IF TG_TABLE_NAME = 'driving_licenses' THEN
    summary := verb || ' · ' || kind;
  ELSIF changes#>>'{0,field}' = 'Restricted details' THEN
    summary := 'Updated restricted details';
  ELSIF TG_OP = 'UPDATE' AND jsonb_array_length(changes) > 0 THEN
    summary := (changes#>>'{0,field}') || ' changed from ' || coalesce(changes#>>'{0,before}','(empty)')
      || ' to ' || coalesce(changes#>>'{0,after}','(empty)');
    IF jsonb_array_length(changes) > 1 THEN summary := summary || ' +' || (jsonb_array_length(changes)-1)::text; END IF;
  ELSE
    summary := verb || ' · ' || kind;
  END IF;
  IF TG_TABLE_NAME = 'vehicles' AND TG_OP = 'UPDATE' THEN
    UPDATE audit_events SET snapshot = snapshot || jsonb_build_object(
      'vehicle', vehicle_info, 'itemLabel', label, 'changes', (snapshot->'changes') || changes,
      'summary', CASE WHEN jsonb_array_length(changes) = 0 THEN snapshot->>'summary'
        ELSE (snapshot->>'summary') || ' · ' || summary END)
    WHERE scope = 'fleet' AND org_id = tenant AND operation_id = (ctx->>'operationId')::uuid
      AND action = 'organization_vehicles.update' AND snapshot->>'itemId' = target
      AND xmin = pg_current_xact_id()::xid;
    IF FOUND THEN RETURN NULL; END IF;
  END IF;
  INSERT INTO audit_events(admin_user_id,scope,org_id,operation_id,action,detail,snapshot)
    VALUES(actor,CASE WHEN platform THEN 'platform' ELSE 'fleet' END,tenant,(ctx->>'operationId')::uuid,
      TG_TABLE_NAME || '.' || lower(TG_OP),'{}',jsonb_build_object(
        'username',actor_name,'role',actor_role,'source',origin,'action',verb,
        'itemType',kind,'itemId',target,'itemLabel',label,'vehicle',vehicle_info,
        'summary',summary,'changes',changes,'relatedIds',links,'occurredAt',CASE WHEN origin = 'Mobile' AND TG_OP = 'INSERT'
          THEN to_char((current_row->>'event_at')::timestamptz AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"') END));
  RETURN NULL;
END $$;

CREATE INDEX audit_feed_relations_idx ON audit_events USING gin ((snapshot->'relatedIds')) WHERE scope IS NOT NULL;

DO $$
DECLARE
  spec record;
BEGIN
  FOR spec IN SELECT * FROM (VALUES
    ('organizations','Organization','status name type plan currency billing_migrated threshold_mode threshold_value'),
    ('users','User','role status plan username billing_managed email_verified must_change_password'),
    ('partners','Partner','status name type'),
    ('workshop_members','Workshop member','partner_id user_id'),
    ('plans','Plan','name price_monthly_mmk price_annual_mmk price_monthly_usd price_annual_usd vehicle_limit sharing_limit storage_bytes'),
    ('apple_subscriptions','Apple subscription','state plan expires_at auto_renewing'),
    ('play_subscriptions','Google Play subscription','state plan expires_at auto_renewing acknowledged'),
    ('subscription_terms','Subscription','plan starts_at ends_at revoked_at source'),
    ('promotions','Promotion','enabled name kind plan duration_days redeem_by capacity'),
    ('mobile_releases','Mobile release','version build_number platform'),
    ('operational_currency_control','Currency settings','enabled'),
    ('organization_members','Member','role status can_complete_handover display_currency'),
    ('driving_licenses','Driver license',''),
    ('organization_workshops','Workshop','partner_id'),
    ('erp_connections','ERP connection','name revoked_at'),
    ('erp_keys','ERP key','expires_at revoked_at'),
    ('organization_vehicles','Vehicle','status lifecycle_template maintenance_template_class'),
    ('vehicles','Vehicle','name license_plate archived make model year nickname color fuel_type vehicle_class mileage mileage_unit purchase_date purchase_price purchase_currency base_currency allow_member_currency'),
    ('vehicle_import_jobs','Vehicle import','status total_rows completed_at'),
    ('driver_assignments','Driver assignment','status driver_id assigned_at unassigned_at'),
    ('vehicle_handovers','Handover','status sale_date current_mileage_km warranty_choice reviewed_revision'),
    ('transferred_vehicles','Vehicle transfer','status transferred_at reverted_at'),
    ('maintenance_catalog','Maintenance template','enabled name interval_days interval_distance vehicle_class lifecycle_template'),
    ('inspection_templates','Inspection template','name archived'),
    ('inspections','Inspection','status inspection_type started_at completed_at'),
    ('organization_reviews','Submission review','status'),
    ('work_orders','Work order','status assigned_to severity urgency issue_type odometer_km completion_cost currency'),
    ('fleet_incidents','Incident','category severity event_at closed_at'),
    ('fleet_incident_work_orders','Incident repair','incident_id work_order_id'),
    ('fleet_agreements','Agreement','kind responsible_member_id archived_at'),
    ('fleet_agreement_terms','Agreement term','term_number starts_on ends_on reminder_lead_days'),
    ('fleet_agreement_term_vehicles','Agreement vehicle','term_id vehicle_id'),
    ('trips','Trip','started_at ended_at start_odometer end_odometer odometer_unit billable voided_at'),
    ('trip_amendments','Trip amendment','trip_id'),
    ('trip_expense_links','Trip expense','kind source_id'),
    ('route_templates','Route template','archived'),
    ('route_runs','Route run','state scheduled_at driver_id'),
    ('route_events','Route event','status event_at'),
    ('documents','Document','name category expires_on'),
    ('document_links','Document link','document_id service_record_id fuel_log_id'),
    ('fuel_types','Fuel type','name kind unit'),
    ('fuel_logs','Fuel log','kind fuel_type_name amount unit cost currency logged_on odometer fill_status battery_level battery_level_before'),
    ('expenses','Expense','amount currency category incurred_on source_kind'),
    ('expense_parts','Expense part','name part_id'),
    ('service_records','Service record','serviced_on odometer total_cost currency is_reading'),
    ('service_record_items','Service item','name line_cost'),
    ('service_record_parts','Service part','name part_id'),
    ('parts','Part','name brand part_number'),
    ('plan_items','Maintenance plan','name enabled interval_days interval_distance next_due_on next_due_mileage warning_days warning_distance'),
    ('warranty_templates','Warranty template','name duration_years mileage_limit_km'),
    ('warranty_template_workshops','Warranty workshop','partner_id'),
    ('vehicle_warranties','Vehicle warranty','status sale_date sale_mileage_km warranty_end_date warranty_end_mileage')
  ) AS inventory(table_name,item_type,fields)
  LOOP
    EXECUTE format('CREATE TRIGGER capture_audit AFTER INSERT OR UPDATE OR DELETE ON %I
      FOR EACH ROW EXECUTE FUNCTION capture_audit_event(%L,%L)',spec.table_name,spec.item_type,spec.fields);
  END LOOP;
END $$;
