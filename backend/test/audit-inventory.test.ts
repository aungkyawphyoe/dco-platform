import { expect, it } from "vitest";
import { analyticsFixture } from "./analytics-fixture.js";
import { uuid } from "./helpers.js";

const admin = [
  "organizations", "users", "partners", "workshop_members", "plans", "subscription_terms", "promotions",
  "mobile_releases", "operational_currency_control", "maintenance_catalog",
];
const stores = ["apple_subscriptions", "play_subscriptions"];
const fleet = [
  "organizations", "organization_members", "driving_licenses", "organization_workshops", "erp_connections", "erp_keys",
  "organization_vehicles", "vehicles", "vehicle_import_jobs", "driver_assignments", "vehicle_handovers", "transferred_vehicles",
  "maintenance_catalog", "inspection_templates", "inspections", "organization_reviews", "work_orders", "fleet_incidents",
  "fleet_incident_work_orders", "fleet_agreements", "fleet_agreement_terms", "fleet_agreement_term_vehicles", "trips",
  "trip_amendments", "trip_expense_links", "route_templates", "route_runs", "route_events", "documents", "document_links",
  "fuel_types", "fuel_logs", "expenses", "expense_parts", "service_records", "service_record_items", "service_record_parts",
  "parts", "plan_items", "warranty_templates", "warranty_template_workshops", "vehicle_warranties",
];

it("checks every registered trigger against migrated column types, tenant selection, protected edits and retries", async () => {
  const { app, client, orgId, vehicleId, userId } = await analyticsFixture();
  try {
    const { rows } = await client.query<{ name: string; definition: string; columns: string[] }>(`
      SELECT c.relname AS name, pg_get_triggerdef(t.oid) AS definition,
        ARRAY(SELECT attname::text FROM pg_attribute WHERE attrelid=c.oid AND attnum>0) AS columns
      FROM pg_trigger t JOIN pg_class c ON t.tgrelid=c.oid WHERE tgname='capture_audit' AND t.tgenabled='O'`);
    expect(rows.map(r => r.name).sort()).toEqual([...new Set([...admin, ...stores, ...fleet])].sort());
    const { rows: [period] } = await client.query<{ id: string }>(
      "SELECT id FROM vehicle_ownership_periods WHERE vehicle_id=$1 AND ended_at IS NULL", [vehicleId]);
    const ref = uuid();
    const seed = (table: string) => ({
      id: table === "users" ? userId : table === "vehicles" ? vehicleId : table === "organizations" ? orgId : ref,
      user_id: userId, org_id: orgId, vehicle_id: vehicleId, ownership_period_id: period.id, platform: "ios",
      username: "driver", name: "Fleet", license_plate: "T1", connection_id: ref, term_id: ref, agreement_id: ref,
      work_order_id: ref, incident_id: ref, trip_id: ref, run_id: ref, source_id: ref, document_id: ref,
      service_record_id: ref, expense_id: ref, template_id: ref, partner_id: ref,
      ...(table === "mobile_releases" ? { version: "1.0.0" } : {}),
      ...(table === "organization_members" ? { role: "org_driver", status: "active" } : {}),
    });
    // Preserve actual column types and trigger definitions, isolating capture from unrelated constraints and cascades.
    await client.exec("CREATE SCHEMA probe");
    for (const { name, columns, definition } of rows) {
      const fields = definition.match(/, '([^']*)'\)$/)?.[1];
      expect(fields, name).toBeDefined();
      const derived = name === "organizations" ? ["threshold_mode", "threshold_value"] : [];
      expect(fields!.split(" ").filter(f => f && !columns.includes(f) && !derived.includes(f)), name).toEqual([]);
      await client.exec(`CREATE TABLE probe.${name} AS SELECT *, NULL::text AS private_note FROM public.${name} WITH NO DATA`);
      await client.query(`INSERT INTO probe.${name} SELECT * FROM jsonb_populate_record(NULL::probe.${name},$1::jsonb)`, [seed(name)]);
      await client.exec(definition.replace(`ON public.${name} `, `ON probe.${name} `));
    }
    await client.exec("SET search_path TO probe,public");
    for (const [source, tables] of [["Admin", admin], ["Integration", stores], ["Fleet Portal", fleet]] as const) {
      for (const table of tables) {
        const operationId = uuid();
        const context = { source, operationId, actorId: userId, orgId: source === "Fleet Portal" ? orgId : undefined };
        await client.transaction(async tx => {
          await tx.query("SELECT set_config('autox.audit',$1,true)", [JSON.stringify(context)]);
          await tx.query(`INSERT INTO probe.${table} SELECT * FROM jsonb_populate_record(NULL::probe.${table},$1::jsonb)`,
            [{ ...seed(table), private_note: "secret" }]);
          await tx.exec(`UPDATE probe.${table} SET private_note='secret' WHERE private_note IS NOT NULL;
            UPDATE probe.${table} SET private_note='secret2' WHERE private_note IS NOT NULL;
            DELETE FROM probe.${table} WHERE private_note IS NOT NULL`);
        });
        const { rows: captured } = await client.query<{ action: string; snapshot: { itemId: string; action: string } }>(
          "SELECT action,scope,org_id,snapshot FROM audit_events WHERE operation_id=$1 ORDER BY id", [operationId]);
        const operations = table === "vehicles" ? ["update", "delete"] : ["insert", "update", "delete"];
        expect(captured.map(r => r.action), table).toEqual(operations.map(op => `${table}.${op}`));
        const verbs = table === "mobile_releases" ? ["Published", "Published", "Withdrawn"] :
          table === "plans" ? ["Published", "Published", "Published"] :
          table === "vehicles" ? ["Updated", "Deleted"] :
          ["Created", "Updated", table === "organization_vehicles" ? "Removed" : "Deleted"];
        expect(captured.map(r => r.snapshot.action), table).toEqual(verbs);
        for (const entry of captured) {
          expect(entry, table).toMatchObject(source === "Fleet Portal" ? { scope: "fleet", org_id: orgId } :
            { scope: "platform", org_id: null });
          expect(entry.snapshot.itemId, table).toBeTruthy();
          expect(JSON.stringify(entry), table).not.toContain("secret");
        }
      }
    }
    const correction = uuid();
    await client.transaction(async tx => {
      await tx.query("SELECT set_config('autox.audit',$1,true)", [JSON.stringify({
        source: "Admin", role: "admin", actorId: userId, operationId: correction,
      })]);
      await tx.exec(`UPDATE probe.vehicle_handovers SET status='corrected';
        DELETE FROM probe.vehicle_handovers;
        DELETE FROM probe.organization_vehicles;`);
    });
    const corrected = await client.query("SELECT scope,org_id,snapshot FROM audit_events WHERE operation_id=$1", [correction]);
    expect(corrected.rows).toMatchObject([{ scope: "platform", org_id: null, snapshot: { action: "Corrected", vehicle: null } }]);
  } finally { await app.close(); await client.close(); }
}, 30000);
