import { eq, sql } from "drizzle-orm";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { auditEvents, organizationMembers, organizations, users } from "../src/db/schema.js";
import { signAccess } from "../src/lib/crypto.js";
import { analyticsFixture } from "./analytics-fixture.js";
import { testEnv, uuid } from "./helpers.js";

describe("audit history", () => {
  let fixture: Awaited<ReturnType<typeof analyticsFixture>>;
  let admin: { authorization: string };
  let fleetPath: string;
  const adminPath = "/v1/admin/audit-events";
  const otherOrg = uuid();
  const operationId = uuid();
  const workOrder = uuid();
  const incident = uuid();
  const snapshot = {
    username: "Driver.One", role: "org_driver", source: "Mobile", action: "Updated",
    itemType: "Work order", itemId: workOrder, itemLabel: "WO-42", summary: "Status changed",
    vehicle: { id: uuid(), name: "Van 07", licensePlate: "7A-1234", hidden: "private VIN" },
    changes: [{ field: "Status", before: "Reported", after: "In progress", hidden: "private note" }],
    relatedIds: [incident], extra: "private data",
  };

  beforeAll(async () => {
    fixture = await analyticsFixture();
    const { db, orgId, userId } = fixture;
    fleetPath = `/v1/organizations/${orgId}/audit-events`;
    const [staff] = await db.select().from(users).where(eq(users.role, "admin"));
    const session = await signAccess(testEnv, { sub: staff.id, role: "admin", plan: "standard", aud: testEnv.JWT_ADMIN_AUD });
    admin = { authorization: `Bearer ${session.token}` };
    await db.insert(organizations).values({ id: otherOrg, name: "South", type: "commercial",
      status: "active", adminUserId: staff.id, createdBy: staff.id });
    const fleet = { scope: "fleet", orgId, operationId, action: "test", detail: { orgId, note: "private payload" } };
    await db.insert(auditEvents).values([
      { ...fleet, snapshot },
      { ...fleet, snapshot: { ...snapshot, itemId: uuid(), itemLabel: "Same operation", relatedIds: [] } },
      { ...fleet, operationId: null, snapshot: { ...snapshot, itemId: incident, itemLabel: "Linked incident", relatedIds: [] } },
      { ...fleet, orgId: otherOrg, snapshot: { ...snapshot, itemLabel: "South only" } },
      { ...fleet, scope: "platform", orgId: null, snapshot: { ...snapshot, itemLabel: "Platform only" } },
      { ...fleet, operationId: null, snapshot: { ...snapshot, username: "System admin", role: "System admin",
        source: "Admin", itemType: "Organization", itemLabel: "North", itemId: orgId, reason: "private reason" } },
      { adminUserId: userId, action: "fleet_work_order_changed", detail: { orgId, workOrderId: uuid(),
        before: { status: "reported" }, after: { status: "completed" }, note: "private memo" } },
      { adminUserId: userId, action: "fleet_work_order_changed", detail: { workOrderId: uuid(), note: orgId } },
    ]);
  });

  afterAll(async () => {
    await fixture.app.close();
    await fixture.client.close();
  });

  it("scopes filters, detail, reverse links and related operations, leaving raw fields out", async () => {
    const { app, headers } = fixture;
    const result = await app.inject({ url: fleetPath, headers });
    expect(result.statusCode, result.body).toBe(200);
    expect(result.json().items).toHaveLength(5);
    expect(result.body).not.toMatch(/private|South only|Platform only|relatedIds|operationId|changes/);
    const find = (name: string) => result.json().items.find((x: { itemLabel: string }) => x.itemLabel === name);
    const detail = await app.inject({ url: `${fleetPath}/${find("WO-42").id}`, headers });
    expect(detail.statusCode, detail.body).toBe(200);
    expect(detail.body).not.toMatch(/private|South only|Platform only|relatedIds/);
    expect(detail.json().related.map((e: typeof snapshot) => e.itemLabel)).toEqual(["Same operation", "Linked incident"]);
    const linked = await app.inject({ url: `${fleetPath}/${find("Linked incident").id}`, headers });
    expect(linked.json().related.map((e: typeof snapshot) => e.itemLabel)).toEqual(["WO-42"]);
    const status = await app.inject({ url: `${fleetPath}/${find("North").id}`, headers });
    expect(status.json()).toMatchObject({ username: "System admin", operationId: null, related: [] });
    expect(status.body).not.toMatch(/private|relatedIds|reason/);
    const legacy = await app.inject({ url: fleetPath + "?source=Unknown", headers });
    expect(legacy.json().items).toEqual([expect.objectContaining({ username: null, role: null, itemType: "Work order" })]);
    const filters = "?search=7a-12&username=driver&source=Mobile&action=upd&itemType=order";
    expect((await app.inject({ url: fleetPath + filters, headers })).json().items).toHaveLength(3);
    for (const search of ["South", "Platform", "%", "private"]) {
      const filtered = await app.inject({ url: fleetPath + "?search=" + encodeURIComponent(search), headers });
      expect(filtered.json().items).toEqual([]);
    }

    const platform = await app.inject({ url: adminPath, headers: admin });
    expect(platform.json().items).toEqual([expect.objectContaining({ itemLabel: "Platform only" })]);
    const hidden = await app.inject({ url: `${fleetPath}/${platform.json().items[0].id}`, headers });
    const missing = await app.inject({ url: fleetPath + "/9999999", headers });
    expect(hidden.statusCode).toBe(404);
    expect(hidden.json()).toEqual(missing.json());
    expect((await app.inject({ url: `${adminPath}/${find("WO-42").id}`, headers: admin })).statusCode).toBe(404);
  });

  it("checks portal audience and current membership for every read", async () => {
    const { app, headers, userId, db } = fixture;
    const { token } = await signAccess(testEnv, { sub: userId, role: "owner", plan: "fleet", aud: testEnv.JWT_OWNER_AUD });
    for (const suffix of ["", "/1"]) {
      for (const [path, auth] of [[adminPath, headers], [fleetPath, admin], [fleetPath, { authorization: `Bearer ${token}` }],
        [`/v1/organizations/${otherOrg}/audit-events`, headers]] as const) {
        expect((await app.inject({ url: path + suffix, headers: auth })).statusCode).toBe(403);
      }
    }
    try {
      for (const role of ["org_manager", "org_mechanic", "org_driver"] as const) {
        await db.update(organizationMembers).set({ role }).where(eq(organizationMembers.userId, userId));
        for (const suffix of ["", "/1"]) expect((await app.inject({ url: fleetPath + suffix, headers })).statusCode).toBe(403);
      }
    } finally {
      await db.update(organizationMembers).set({ role: "org_admin" }).where(eq(organizationMembers.userId, userId));
    }
  });

  it("pages exact microsecond timestamps and bigint IDs without gaps", async () => {
    const { app, db } = fixture;
    await db.execute(sql`
      INSERT INTO audit_events (id, at, action, detail, scope, snapshot) OVERRIDING SYSTEM VALUE
      SELECT 9007199254740992 + n, '2025-01-01T00:00:00.000123Z'::timestamptz, 'test', '{}', 'platform',
        ${JSON.stringify(snapshot)}::jsonb FROM generate_series(1, 51) AS n`);
    const url = adminPath + "?from=2025-01-01T00:00:00Z&to=2025-01-02T00:00:00Z";
    const first = await app.inject({ url, headers: admin });
    expect(first.json().items).toHaveLength(50);
    expect(first.json().earliestAt).toBe("2025-01-01T00:00:00.000123Z");
    const second = await app.inject({ url: url + "&cursor=" + encodeURIComponent(first.json().nextCursor), headers: admin });
    expect(second.json().items).toEqual([expect.objectContaining({ id: "9007199254740993" })]);
    expect(second.json().nextCursor).toBeNull();
    for (const invalid of ["/bogus", "/9223372036854775808", "?cursor=broken", "?from=0000-01-01T00:00:00Z",
      "?to=2026-01-01T00:00:00%2B99:00", "?orgId=" + otherOrg]) {
      expect((await app.inject({ url: adminPath + invalid, headers: admin })).statusCode).toBe(422);
    }
  });

  it("keeps same-operation links and recent edits in a long item history", async () => {
    const { app, db, orgId, headers } = fixture;
    const itemId = uuid();
    const operation = uuid();
    const entries = Array.from({ length: 55 }, (_, index) => ({
      scope: "fleet", orgId, action: "test", detail: {}, operationId: index < 2 ? operation : null,
      snapshot: { ...snapshot, itemId, relatedIds: [], source: "Workshop", itemLabel: "Edit " + index },
    }));
    const [first] = await db.insert(auditEvents).values(entries).returning({ id: auditEvents.id });
    const list = await app.inject({ url: fleetPath + "?source=Workshop", headers });
    expect(list.json().items[0].itemLabel).toBe("Edit 54");
    const detail = await app.inject({ url: fleetPath + "/" + first.id, headers });
    const related = detail.json().related;
    expect(related).toHaveLength(50);
    expect(related[0].itemLabel).toBe("Edit 1");
    expect(related.at(-1).itemLabel).toBe("Edit 54");
  });

  it("keeps subscription history restricted to exact subscription targets", async () => {
    const { app, db, orgId, userId } = fixture;
    const termId = uuid();
    await db.insert(auditEvents).values([
      { adminUserId: userId, action: "subscription.create", detail: { after: { id: termId, organizationId: orgId } } },
      { adminUserId: userId, action: "subscription.correct", detail: { after: { id: uuid() }, reason: termId } },
    ]);
    for (const id of [orgId, termId]) {
      const response = await app.inject({ url: "/v1/admin/subscriptions/history?id=" + id, headers: admin });
      expect(response.json().items).toEqual([expect.objectContaining({ action: "subscription.create" })]);
      expect(response.body).not.toMatch(/snapshot|private/);
    }
  });
});
