import { sql } from "drizzle-orm";
import pg from "pg";
import { expect, it } from "vitest";
import { buildApp } from "../src/app.js";
import { auditIntegration } from "../src/db/audit-context.js";
import { createPgDb } from "../src/db/client.js";
import { driverAssignments, organizationMembers, organizations, users } from "../src/db/schema.js";
import { signAccess } from "../src/lib/crypto.js";
import { playAccountId } from "../src/lib/google-play.js";
import { createMailer } from "../src/lib/mail.js";
import { createMediaStore } from "../src/lib/media.js";
import { syncPlayPurchase } from "../src/lib/play-subscriptions.js";
import { testEnv, uuid } from "./helpers.js";

const url = process.env.AUDIT_TEST_DATABASE_URL;
it.skipIf(!url)("isolates pooled writes across imports, driver retries, integration callbacks and a fleet transfer", async () => {
  const schema = "audit_test_" + uuid().replaceAll("-", "");
  const owner = new pg.Client({ connectionString: url });
  await owner.connect();
  try {
    await owner.query(`CREATE SCHEMA ${schema}`);
    const target = new URL(url!);
    target.searchParams.set("options", "-csearch_path=" + schema);
    const { db, pool } = await createPgDb(target.toString());
    const app = await buildApp({ db, env: testEnv, mailer: createMailer(testEnv), media: createMediaStore(testEnv) });
    try {
      const host = await app.listen({ host: "127.0.0.1", port: 0 });
      const [north, south, driver, staff, customer] = Array.from({ length: 5 }, uuid);
      const fleetA = uuid(), fleetB = uuid();
      for (const id of [north, south, driver, staff, customer]) {
        await db.insert(users).values({ id, username: "test_" + id.slice(0, 8), role: id === staff ? "admin" : "owner" });
      }
      for (const [id, admin] of [[fleetA, north], [fleetB, south]]) {
        await db.insert(organizations).values({ id, name: id, type: "commercial", status: "active", adminUserId: admin, createdBy: admin, billingMigrated: false });
        await db.insert(organizationMembers).values({ id: uuid(), orgId: id, userId: admin, role: "org_admin" });
      }
      await db.insert(organizationMembers).values({ id: uuid(), orgId: fleetA, userId: driver, role: "org_driver" });
      async function request(user: string, path: string, body?: FormData | Record<string, unknown>, status = 200, method = body ? "POST" : "GET") {
        const { token } = await signAccess(testEnv, { sub: user, plan: "free", role: user === staff ? "admin" : "owner",
          aud: user === staff ? testEnv.JWT_ADMIN_AUD : user === driver ? testEnv.JWT_OWNER_AUD : testEnv.JWT_FLEET_AUD });
        const response = await fetch(host + "/v1" + path, {
          method, headers: { ...(method === "DELETE" ? { "if-match": "1" } : {}), authorization: "Bearer " + token, ...(body && !(body instanceof FormData) ? { "content-type": "application/json" } : {}) },
          body: body instanceof FormData ? body : JSON.stringify(body),
        });
        expect(response.status, path).toBe(status);
        return response.json();
      }
      const root = "/organizations/" + fleetA;
      const feed = root + "/audit-events";
      const other = "/organizations/" + fleetB + "/audit-events";
      const data = new FormData();
      data.append("file", new Blob([
        "name,make,model,year,plate,vin,fuel_type\n",
        "First van,Toyota,Hiace,2022,TEST-OV1,12345678901234567,petrol\n",
        "Rejected van,Toyota,Hiace,2022,TEST-OV2,invalid,petrol\n",
      ], { type: "text/csv" }), "fleet.csv");
      const job = await request(north, root + "/vehicles/import", data, 202);
      let result;
      for (let attempt = 0; attempt < 100; attempt++) {
        result = await request(north, root + "/vehicles/import/" + job.job_id);
        if (result.status !== "processing") break;
        await new Promise(resolve => setTimeout(resolve, 20));
      }
      expect(result).toMatchObject({ success_count: 1, fail_count: 1 });
      const vehicleId = result.rows[0].vehicle_id;
      const imported = await request(north, feed + "?itemType=Vehicle&search=TEST-OV1");
      expect(imported.items).toHaveLength(1);
      const vehicleEvent = await request(north, feed + "/" + imported.items[0].id);
      expect(vehicleEvent.related).toContainEqual(expect.objectContaining({ itemId: job.job_id }));
      expect((await request(north, feed + "?search=Rejected")).items).toEqual([]);

      await db.insert(driverAssignments).values({ id: uuid(), orgId: fleetA, vehicleId, driverId: driver, assignedBy: north });
      const expense = uuid();
      const operation = { operation_id: uuid(), entity_type: "expense", entity_id: expense, vehicle_id: vehicleId,
        op: "upsert", expected_revision: null, payload: { amount: 2500, category: "parking", incurred_on: "2026-11-01", notes: "never expose" } };
      const unassigned = { ...operation, operation_id: uuid(), entity_id: uuid(), vehicle_id: uuid() };
      const push = () => request(driver, root + "/sync/push", { operations: [operation, unassigned] });
      const purchase = uuid();
      const expires = new Date(Date.now() + 86400000).toISOString();
      const sync = () => auditIntegration(() => syncPlayPurchase(db, {
        get: async () => ({ subscriptionState: "SUBSCRIPTION_STATE_ACTIVE", acknowledgementState: "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
          externalAccountIdentifiers: { obfuscatedExternalAccountId: playAccountId(customer) },
          lineItems: [{ productId: "autox_standard", offerDetails: { basePlanId: "standard-monthly" }, expiryTime: expires }] }),
        acknowledge: async () => { throw new Error("Already acknowledged"); },
      }, customer, purchase));
      for (let attempt = 0; attempt < 2; attempt++) {
        const [mobile, store] = await Promise.all([push(), sync()]);
        expect(mobile.results[0].status).toBe("applied");
        expect(mobile.results[1].status).toBe("rejected");
        expect(store.verified).toBe(true);
      }
      const mobile = await request(north, feed + "?source=Mobile&itemType=Expense");
      expect(mobile.items).toEqual([expect.objectContaining({ itemId: expense, role: "org_driver" })]);
      const integrations = await request(staff, "/admin/audit-events?source=Integration");
      expect(integrations.items).toHaveLength(1);
      expect(JSON.stringify(integrations)).not.toContain(purchase);
      expect((await request(north, feed + "?source=Integration")).items).toEqual([]);
      expect((await request(staff, "/admin/audit-events?source=Mobile")).items).toEqual([]);

      await pool.query("ALTER TABLE audit_events ADD CONSTRAINT reject_test_event CHECK (scope <> 'fleet') NOT VALID");
      await request(north, root + "/records/expenses/" + expense, undefined, 500, "DELETE");
      expect((await pool.query("SELECT id FROM expenses WHERE id=$1", [expense])).rowCount).toBe(1);
      await pool.query("ALTER TABLE audit_events DROP CONSTRAINT reject_test_event");

      await db.transaction(async tx => {
        await tx.execute(sql`UPDATE vehicles SET user_id=${south} WHERE id=${vehicleId}`);
        await tx.execute(sql`DELETE FROM organization_vehicles WHERE vehicle_id=${vehicleId}`);
        await tx.execute(sql`INSERT INTO organization_vehicles(id, org_id, vehicle_id, lifecycle_template, status, added_by)
          VALUES(gen_random_uuid(), ${fleetB}, ${vehicleId}, 'commercial', 'available', ${south})`);
      });
      expect((await request(south, other + "?search=TEST-OV1")).items).toEqual([]);
      await request(south, other + "/" + mobile.items[0].id, undefined, 404);
      const prior = await request(north, feed + "/" + mobile.items[0].id);
      expect(prior.vehicle.name).toBe("First van");
      expect(JSON.stringify(prior)).not.toContain("never expose");
    } finally {
      await app.close();
      await pool.end();
    }
  } finally {
    await owner.query(`DROP SCHEMA IF EXISTS ${schema} CASCADE`);
    await owner.end();
  }
}, 40000);
