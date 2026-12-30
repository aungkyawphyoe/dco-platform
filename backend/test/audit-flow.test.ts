import { expect, it } from "vitest";
import { analyticsFixture } from "./analytics-fixture.js";
import { signAccess } from "../src/lib/crypto.js";
import { driverAssignments, organizationMembers, partners, users } from "../src/db/schema.js";
import { testEnv, uuid } from "./helpers.js";

it("traces a replayed driver change and a portal follow-up without persisting private details", async () => {
  const { app, db, client, headers, orgId, vehicleId, userId } = await analyticsFixture();
  try {
    const driverId = uuid();
    await db.insert(users).values({ id: driverId, username: "van_driver", displayName: "Driver", role: "owner", plan: "fleet" });
    await db.insert(organizationMembers).values({ id: uuid(), userId: driverId, orgId, role: "org_driver" });
    await db.insert(driverAssignments).values({ id: uuid(), driverId, orgId, vehicleId, assignedBy: userId });
    const { token } = await signAccess(testEnv, { sub: driverId, role: "owner", plan: "fleet" });
    const root = `/v1/organizations/${orgId}`;
    const id = uuid();
    const operation = {
      operation_id: uuid(), entity_type: "expense", entity_id: id, vehicle_id: vehicleId,
      op: "upsert", expected_revision: null,
      payload: { category: "parking", incurred_on: "2026-11-21", amount: 1200, notes: "private expense note" },
    };
    for (let attempt = 0; attempt < 2; attempt++) {
      const result = await app.inject({ method: "POST", url: root + "/sync/push",
        headers: { authorization: `Bearer ${token}` }, payload: { operations: [operation] } });
      expect(result.json().results[0]).toMatchObject({ status: "applied" });
    }
    const edit = await app.inject({ method: "PATCH", url: root + "/records/expenses/" + id,
      headers: { ...headers, "if-match": "1" }, payload: { amount: 1600 } });
    expect(edit.statusCode, edit.body).toBe(200);
    const rows = await client.query<{ snapshot: Record<string, unknown> }>(
      "select snapshot from audit_feed where org_id=$1 and snapshot->>'itemId'=$2 order by id", [orgId, id]);
    expect(rows.rows.map(r => r.snapshot)).toMatchObject([
      { username: "van_driver", role: "org_driver", source: "Mobile", vehicle: { id: vehicleId } },
      { username: "analytics_preview", role: "org_admin", source: "Fleet Portal" },
    ]);
    expect(rows.rows[1].snapshot.changes).toContainEqual({ field: "Amount", before: "1200.00 MMK", after: "1600.00 MMK" });
    const feed = await app.inject({ headers, url: root + "/audit-events?source=Fleet%20Portal" });
    const event = feed.json().items.find((row: { itemId: string }) => row.itemId === id);
    const detail = await app.inject({ headers, url: root + "/audit-events/" + event.id });
    expect(detail.json().related).toContainEqual(expect.objectContaining({ source: "Mobile", itemId: id }));
    expect(JSON.stringify(rows.rows)).not.toContain("private expense note");
    expect((await client.query("select nullif(current_setting('autox.audit',true),'') as context")).rows)
      .toEqual([{ context: null }]);
  } finally { await app.close(); await client.close(); }
}, 30000);

it("rolls back a standalone change when event storage fails", async () => {
  const { app, db, client, orgId, headers } = await analyticsFixture();
  try {
    const partnerId = uuid();
    await db.insert(partners).values({ id: partnerId, name: "Rollback shop", type: "workshop", status: "verified" });
    await client.exec("alter table audit_events add constraint reject_test_event check (scope is null)");
    const result = await app.inject({ method: "POST", url: `/v1/organizations/${orgId}/workshops`, headers,
      payload: { partner_id: partnerId } });
    expect(result.statusCode, result.body).toBe(500);
    expect((await client.query("select * from organization_workshops")).rows).toHaveLength(0);
  } finally { await app.close(); await client.close(); }
}, 30000);
