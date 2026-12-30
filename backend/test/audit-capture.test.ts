import { PGlite } from "@electric-sql/pglite";
import { expect, it } from "vitest";
import { applyInitSql } from "../src/db/migrate.js";
import { analyticsFixture } from "./analytics-fixture.js";
import { uuid } from "./helpers.js";

it("migrates populated item histories without exposing unverified organizations or old payloads", async () => {
  const db = new PGlite();
  try {
    const org = uuid(), repair = uuid(), incident = uuid(), user = uuid();
    const originals = [
      ["fleet_work_order_changed", { orgId: org, workOrderId: repair, before: { status: "reported" }, after: { status: "completed", notes: "private" } }],
      ["fleet_incident_closed", { orgId: org, incidentId: incident, note: "private" }],
      ["fleet_incident_closed", { orgId: "invalid", incidentId: incident }],
      ["other.action", { orgId: org }],
      ["mobile_release.publish", { platform: "ios", app_store_url: "private" }],
      ["catalog.update", { catalogKey: "head_lights" }],
      ["mobile_release.publish", { platform: "invalid" }],
    ];
    const history = () => db.query("SELECT id,admin_user_id,at,action,detail FROM audit_events ORDER BY id");
    let before;
    await applyInitSql({
      query: (sql, params) => db.query(sql, params),
      exec: async sql => {
        if (sql.includes("CREATE VIEW audit_feed")) {
          await db.query("INSERT INTO users(id,username) VALUES ($1,'fixture')", [user]);
          for (const [action, detail] of originals) {
            await db.query("INSERT INTO audit_events(admin_user_id,action,detail) VALUES ($1,$2,$3)", [user, action, detail]);
          }
          before = (await history()).rows;
        }
        return db.exec(sql);
      },
    });
    await applyInitSql(db);
    expect((await history()).rows).toEqual(before);
    const { rows } = await db.query("SELECT * FROM audit_feed ORDER BY id");
    expect(rows).toHaveLength(4);
    expect(rows[2]).toMatchObject({ scope: "platform", snapshot: { itemId: "ios", action: "Published" } });
    expect(rows[3]).toMatchObject({ scope: "platform", snapshot: { itemId: "head_lights", action: "Updated" } });
    await db.exec("UPDATE audit_events SET snapshot_version=2 WHERE action='catalog.update'");
    expect((await db.query("SELECT * FROM audit_feed")).rows).toHaveLength(3);
    expect(rows[0]).toMatchObject({ org_id: org, scope: "fleet", snapshot: { role: null, username: null, itemId: repair,
      changes: [{ field: "Status", before: "reported", after: "completed" }] } });
    expect(JSON.stringify(rows)).not.toContain("private");
  } finally { await db.close(); }
});

it("records event-time context, excludes duplicate legacy rows, and rolls changes back on audit failure", async () => {
  const { app, client, userId, orgId, vehicleId } = await analyticsFixture();
  try {
    const operationId = uuid();
    await client.transaction(async tx => {
      await tx.query("SELECT set_config('autox.audit',$1,true)", [JSON.stringify({
        actorId: userId, orgId, operationId, source: "Mobile",
      })]);
      await tx.query("UPDATE vehicles SET license_plate='AB123' WHERE id=$1", [vehicleId]);
      await tx.query("UPDATE vehicles SET license_plate='AB123',updated_at=now() WHERE id=$1", [vehicleId]);
      await tx.query("INSERT INTO documents(id,vehicle_id,name,category,notes) VALUES ($1,$2,'Insurance','insurance','private')", [uuid(), vehicleId]);
      await tx.query("INSERT INTO audit_events(admin_user_id,action,detail) VALUES ($1,'fleet.document.post',$2)",
        [userId, { organization_id: orgId, document_id: uuid() }]);
    });
    await client.query("UPDATE users SET username='renamed' WHERE id=$1", [userId]);
    await client.query("UPDATE vehicles SET name='renamed' WHERE id=$1", [vehicleId]);
    const { rows } = await client.query("SELECT * FROM audit_feed ORDER BY id");
    expect(rows).toHaveLength(2);
    expect(rows[0]).toMatchObject({ org_id: orgId, operation_id: operationId, snapshot: { username: "analytics_preview",
      role: "org_admin", source: "Mobile", itemId: vehicleId, vehicle: { name: "Toyota Probox", licensePlate: "AB123" },
      changes: [{ field: "License plate", before: "YGN 6S-2841", after: "AB123" }] } });
    expect(JSON.stringify(rows)).not.toContain("private");
    await client.exec("ALTER TABLE audit_events ADD CONSTRAINT force_failure CHECK (scope <> 'fleet') NOT VALID");
    await expect(client.transaction(async tx => {
      await tx.query("SELECT set_config('autox.audit',$1,true)", [JSON.stringify({ source: "Integration", operationId: uuid() })]);
      await tx.query("UPDATE vehicles SET license_plate='FAIL' WHERE id=$1", [vehicleId]);
    })).rejects.toThrow(/force_failure/);
    expect((await client.query("SELECT license_plate FROM vehicles WHERE id=$1", [vehicleId])).rows).toEqual([{ license_plate: "AB123" }]);
  } finally { await app.close(); await client.close(); }
});

it("projects a separate status event with no staff identity, operation link, or unrelated fields", async () => {
  const { app, client, orgId } = await analyticsFixture();
  try {
    const { rows: [admin] } = await client.query<{ id: string }>("SELECT id FROM users WHERE role='admin'");
    const operationId = uuid();
    await client.transaction(async tx => {
      await tx.query("SELECT set_config('autox.audit',$1,true)", [JSON.stringify({ actorId: admin.id, role: "admin", source: "Admin", operationId })]);
      await tx.query("UPDATE organizations SET status='suspended',contact_phone='sensitive' WHERE id=$1", [orgId]);
    });
    const { rows } = await client.query("SELECT * FROM audit_feed ORDER BY scope");
    expect(rows).toHaveLength(2);
    expect(rows[0]).toMatchObject({ scope: "fleet", org_id: orgId, operation_id: null, snapshot: {
      username: "System admin", role: "System admin", changes: [{ field: "Status", before: "active", after: "suspended" }] } });
    expect(JSON.stringify(rows[0])).not.toContain(admin.id);
    expect(rows[1]).toMatchObject({ scope: "platform", org_id: null, operation_id: operationId, snapshot: { role: "admin", action: "Suspended" } });
    expect(JSON.stringify(rows)).not.toContain("sensitive");
  } finally { await app.close(); await client.close(); }
});

it("combines a vehicle status and profile edit and limits personal and billing data", async () => {
  const { app, client, userId, orgId, vehicleId } = await analyticsFixture();
  try {
    await client.transaction(async tx => {
      await tx.query("SELECT set_config('autox.audit',$1,true)", [JSON.stringify({
        actorId: userId, orgId, operationId: uuid(), source: "Fleet Portal",
      })]);
      await tx.query("UPDATE organization_vehicles SET status='assigned' WHERE vehicle_id=$1", [vehicleId]);
      await tx.query("UPDATE vehicles SET vehicle_class='truck' WHERE id=$1", [vehicleId]);
      await tx.query("SELECT set_config('autox.audit',$1,true)", [JSON.stringify({ actorId: userId, source: "Mobile", operationId: uuid() })]);
      await tx.query("UPDATE fuel_types SET name='personal' WHERE user_id=$1", [userId]);
      await tx.query("UPDATE organization_members SET role='org_driver' WHERE user_id=$1", [userId]);
      await tx.query("UPDATE fuel_types SET name='Diesel' WHERE user_id=$1", [userId]);
      await tx.query("SELECT set_config('autox.audit',$1,true)", [JSON.stringify({ source: "Integration", operationId: uuid() })]);
      await tx.query(`INSERT INTO apple_subscriptions(environment,original_transaction_id,user_id,product_id,plan,state,expires_at)
        VALUES ('Production','sensitive-transaction',$1,'standard','standard','active',now())`, [userId]);
      await tx.query(`INSERT INTO play_subscriptions(purchase_token,user_id,product_id,base_plan_id,plan,state,expires_at)
        VALUES ('sensitive-token',$1,'standard','monthly','standard','active',now())`, [userId]);
    });
    const { rows } = await client.query("SELECT * FROM audit_feed ORDER BY id");
    expect(rows).toHaveLength(5);
    expect(rows[0]).toMatchObject({ snapshot: { itemType: "Vehicle", changes: [
      { field: "Status", after: "assigned" }, { field: "Vehicle class", after: "truck" },
    ] } });
    expect(rows[2]).toMatchObject({ scope: "fleet", snapshot: { itemType: "Fuel type", role: "org_driver" } });
    expect(rows[3]).toMatchObject({ scope: "platform", snapshot: { itemType: "Apple subscription", username: "Integration" } });
    expect(rows[4]).toMatchObject({ scope: "platform", snapshot: { itemType: "Google Play subscription", username: "Integration" } });
    expect(JSON.stringify(rows)).not.toContain("sensitive");
  } finally { await app.close(); await client.close(); }
});

it("attributes license edits to the fleet manager, conceals credentials, and ignores repeated saves", async () => {
  const { app, client, orgId, headers } = await analyticsFixture();
  try {
    const driver = uuid();
    await client.query("INSERT INTO users(id,username) VALUES ($1,'test_driver')", [driver]);
    await client.query("INSERT INTO organization_members(id,org_id,user_id,role) VALUES ($1,$2,$3,'org_driver')",
      [uuid(), orgId, driver]);
    for (const number of ["SECRET01", "SECRET01", "SECRET02"]) {
      const result = await app.inject({ method: "PUT", url: `/v1/organizations/${orgId}/members/${driver}/license`,
        headers, payload: { license_number: number, license_expiry_date: "2031-01-02" } });
      expect(result.statusCode, result.body).toBe(200);
    }
    const { rows } = await client.query("SELECT * FROM audit_feed ORDER BY id");
    expect(rows).toHaveLength(2);
    expect(rows[1]).toMatchObject({ org_id: orgId, snapshot: { username: "analytics_preview", role: "org_admin",
      itemLabel: "test_driver", changes: [{ field: "License details", before: "Hidden", after: "Hidden" }] } });
    expect(JSON.stringify(rows)).not.toMatch(/SECRET|2031-01-02/);
  } finally { await app.close(); await client.close(); }
});

it("keeps historical expense parts with the original fleet and hides the next owner's vehicle details", async () => {
  const { app, client, orgId, userId, vehicleId } = await analyticsFixture();
  try {
    const next = uuid(), nextAdmin = uuid(), part = uuid();
    const { rows: [expense] } = await client.query<{ id: string }>("SELECT id FROM expenses WHERE vehicle_id=$1 LIMIT 1", [vehicleId]);
    await client.query("INSERT INTO parts(id,vehicle_id,name) VALUES ($1,$2,'Filter')", [part, vehicleId]);
    await client.query("INSERT INTO users(id,username) VALUES ($1,'buyer')", [nextAdmin]);
    await client.query(`INSERT INTO organizations(id,name,type,status,admin_user_id,created_by)
      VALUES ($1,'Next fleet','commercial','active',$2,$2)`, [next, nextAdmin]);
    await client.query("DELETE FROM organization_vehicles WHERE vehicle_id=$1", [vehicleId]);
    await client.query(`INSERT INTO organization_vehicles(id,vehicle_id,org_id,lifecycle_template,status,added_by)
      VALUES ($1,$2,$3,'commercial','available',$4)`, [uuid(), vehicleId, next, nextAdmin]);
    await client.query("UPDATE vehicles SET name='Private new name' WHERE id=$1", [vehicleId]);
    await client.transaction(async tx => {
      await tx.query("SELECT set_config('autox.audit',$1,true)", [JSON.stringify({
        actorId: userId, operationId: uuid(), source: "Workshop", role: "workshop",
      })]);
      await tx.query("INSERT INTO expense_parts(id,expense_id,part_id,name) VALUES ($1,$2,$3,'Filter')",
        [uuid(), expense.id, part]);
    });
    const { rows } = await client.query("SELECT * FROM audit_feed ORDER BY id");
    expect(rows).toHaveLength(1);
    expect(rows[0]).toMatchObject({ org_id: orgId, snapshot: { role: "workshop", source: "Workshop",
      itemType: "Expense part", vehicle: null } });
    expect(JSON.stringify(rows)).not.toContain("Private new name");
  } finally { await app.close(); await client.close(); }
});
