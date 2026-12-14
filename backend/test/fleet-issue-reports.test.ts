import { eq } from "drizzle-orm";
import { expect, it } from "vitest";
import {
  driverAssignments, expenses, fleetIncidents, mediaObjects, organizationMembers, organizations,
  serviceRecords, users, workOrders,
} from "../src/db/schema.js";
import { signAccess } from "../src/lib/crypto.js";
import { analyticsFixture } from "./analytics-fixture.js";
import { testEnv, uuid } from "./helpers.js";

async function workspace() {
  const fixture = await analyticsFixture();
  const { app, db, orgId, vehicleId, userId, headers } = fixture;
  const base = `/v1/organizations/${orgId}`;
  await db.update(organizations).set({ currency: "MMK" }).where(eq(organizations.id, orgId));

  async function member(role: "org_driver" | "org_mechanic", name: string) {
    const id = uuid();
    await db.insert(users).values({ id, username: name, email: `${name}@test.local`, role: "owner", plan: "free" });
    await db.insert(organizationMembers).values({ id: uuid(), orgId, userId: id, role });
    const aud = role === "org_driver" ? testEnv.JWT_OWNER_AUD : testEnv.JWT_FLEET_AUD;
    const { token } = await signAccess(testEnv, { sub: id, aud, role: "owner", plan: "free" });
    return { id, headers: { authorization: `Bearer ${token}` } };
  }

  const driver = await member("org_driver", "issue_driver");
  await db.insert(driverAssignments).values({
    id: uuid(), orgId, vehicleId, driverId: driver.id, assignedBy: userId, assignedAt: new Date("2025-02-01"),
  });
  const event = {
    id: uuid(), vehicle_id: vehicleId, event_at: "2025-05-02T10:00:00.000Z",
    category: "damage", severity: "high", description: "Coolant leak after parking",
  };
  const submit = (payload: object, actor = driver.headers) =>
    app.inject({ method: "POST", url: `${base}/issue-reports`, headers: actor, payload });
  async function inbox(query = "", actor = headers) {
    const response = await app.inject({ url: `${base}/work-order-inbox?${query}`, headers: actor });
    expect(response.statusCode, response.body).toBe(200);
    return response.json();
  }
  return { ...fixture, base, member, driver, event, submit, inbox };
}

it("routes driver submissions once, preserves the original report and records a no-repair review", async () => {
  const { app, client, db, base, driver, vehicleId, userId, orgId, headers, event, submit, inbox } = await workspace();
  try {
    const originalCosts = await db.select({ id: expenses.id }).from(expenses);
    const photoId = uuid();
    await db.insert(mediaObjects).values({
      id: photoId, userId: driver.id, ownerOrgId: orgId, vehicleId, purpose: "incident_photo",
      blobKey: `test/${photoId}`, contentType: "image/jpeg", byteSize: 1,
    });
    const payload = { ...event, photo_ids: [photoId] };
    const first = await submit(payload);
    expect(first.statusCode, first.body).toBe(201);
    expect(first.json()).toMatchObject({ kind: "incident", id: event.id });
    const url = `${base}/incidents/${event.id}`;
    const before = (await app.inject({ url, headers })).json();
    const correction = await app.inject({ method: "PATCH", url, headers, payload: {
      severity: "medium", category: "other", description: "Cracked radiator confirmed", expected_updated_at: before.updatedAt,
    } });
    expect(correction.statusCode, correction.body).toBe(200);
    const stale = { expected_updated_at: before.updatedAt };
    expect((await app.inject({ method: "PATCH", url, headers, payload: { ...stale, severity: "critical" } })).statusCode).toBe(409);
    expect((await app.inject({ method: "POST", url: `${url}/close`, headers,
      payload: { ...stale, review_note: "Stale review" } })).statusCode).toBe(409);
    expect((await submit(payload)).json()).toEqual(first.json());
    const conflict = await submit({ ...payload, severity: "critical" });
    expect(conflict.statusCode).toBe(409);
    expect(conflict.json().error.code).toBe("issue_report_conflict");
    expect(await db.select().from(fleetIncidents)).toHaveLength(1);
    const open = await inbox("view=all&q=radiator");
    expect(open.items).toMatchObject([{ kind: "incident", id: event.id, repairs: [],
      incident: { severity: "medium", category: "other", closedAt: null } }]);
    const review = await app.inject({ method: "POST", url: `${url}/close`, headers,
      payload: { review_note: "Vendor covered this damage" } });
    expect(review.statusCode, review.body).toBe(200);
    expect((await inbox()).items).toEqual([]);
    expect((await inbox("view=history")).items).toMatchObject([{ id: event.id }]);
    expect((await inbox("view=incidents")).items).toMatchObject([{ id: event.id }]);
    const detail = (await app.inject({ url, headers })).json();
    expect(detail).toMatchObject({
      photoIds: [photoId], closedBy: userId, reviewNote: "Vendor covered this damage",
      originalReport: { severity: event.severity, category: event.category, description: event.description,
        eventAt: event.event_at, driverAtEventId: driver.id },
    });
    expect(detail.history).toContainEqual(expect.objectContaining({ actorId: userId, note: "Vendor covered this damage" }));
    expect((await app.inject({ method: "POST", url: `${url}/reopen`, headers, payload: stale })).statusCode).toBe(409);
    expect(await db.select().from(workOrders)).toEqual([]);
    expect(await db.select().from(serviceRecords)).toEqual([]);
    expect(await db.select({ id: expenses.id }).from(expenses)).toEqual(originalCosts);
  } finally {
    await app.close();
    await client.close();
  }
});

it("keeps ordinary repairs retry-safe and restricts access by assignment and audience", async () => {
  const { app, client, db, base, driver, member, event, submit, inbox } = await workspace();
  try {
    const repair = { ...event, category: "wear_tear", odometer_km: 12000 };
    const other = await member("org_driver", "unassigned_driver");
    expect((await submit(repair, other.headers)).statusCode).toBe(403);
    expect((await app.inject({ url: `${base}/work-order-inbox`, headers: driver.headers })).statusCode).toBe(403);
    const first = await submit(repair);
    expect(first.statusCode, first.body).toBe(201);
    expect(first.json()).toMatchObject({ kind: "work_order", id: event.id });
    expect((await submit(repair)).json()).toEqual(first.json());
    for (const changed of [{ ...repair, odometer_km: 12001 }, event]) {
      const conflict = await submit(changed);
      expect(conflict.statusCode, conflict.body).toBe(409);
      expect(conflict.json().error.code).toBe("issue_report_conflict");
    }
    expect(await db.select().from(workOrders)).toHaveLength(1);
    expect(await db.select().from(fleetIncidents)).toEqual([]);
    expect((await inbox()).items).toMatchObject([{ kind: "work_order", id: event.id,
      order: { reported_by: driver.id, issue_type: "wear_tear", urgency: "high", odometer_km: 12000 } }]);
    expect((await inbox("view=incidents")).items).toEqual([]);
    expect((await inbox(`vehicle_id=${uuid()}`)).items).toEqual([]);
  } finally {
    await app.close();
    await client.close();
  }
});

it("creates one linked repair for a driver breakdown and keeps review separate from two repair decisions", async () => {
  const { app, client, db, base, headers, member, event, submit, inbox } = await workspace();
  try {
    const breakdown = { ...event, category: "breakdown", description: "Stalled" };
    expect([400, 422]).toContain((await submit(breakdown)).statusCode);
    const payload = { ...breakdown, odometer_km: 12000 };
    const [first, retry] = await Promise.all([submit(payload), submit(payload)]);
    expect(first.statusCode, first.body).toBe(201);
    expect(retry.json()).toEqual(first.json());
    expect(first.json()).toMatchObject({ id: event.id, kind: "incident", work_order_id: expect.any(String) });
    const repair = first.json().work_order_id;
    const incident = `${base}/incidents/${event.id}`;
    expect(await db.select().from(fleetIncidents)).toHaveLength(1);
    expect(await db.select().from(workOrders)).toMatchObject([{ id: repair, odometerKm: 12000, status: "reported" }]);

    const second = uuid();
    const create = await app.inject({ method: "POST", url: `${incident}/work-orders`, headers, payload: {
      id: second, description: "Replace the battery", issue_type: "wear_tear", urgency: "low", odometer_km: 12000,
    } });
    expect(create.statusCode, create.body).toBe(201);
    const mechanic = await member("org_mechanic", "incident_mechanic");
    expect((await inbox("", mechanic.headers)).items).toEqual([]);
    const orderPath = `${base}/work-orders/${repair}`;
    const start = await app.inject({ method: "PATCH", url: orderPath, headers, payload: {
      status: "in_progress", assigned_to: mechanic.id,
    } });
    expect(start.statusCode, start.body).toBe(200);
    expect((await inbox("", mechanic.headers)).items).toMatchObject([{ id: event.id, repairs: [{ id: repair }] }]);
    expect((await inbox(`order_id=${second}`, mechanic.headers)).items).toEqual([]);
    expect((await app.inject({ method: "POST", url: `${incident}/close`, headers: mechanic.headers })).statusCode).toBe(403);

    const close = await app.inject({ method: "POST", url: `${incident}/close`, headers, payload: { review_note: "Repairs arranged" } });
    expect(close.statusCode, close.body).toBe(200);
    const grouped = await inbox();
    expect(grouped).toMatchObject({ total: 1, hasMore: false, counts: { openIncidents: 0, openRepairs: 2 } });
    expect(grouped.items).toMatchObject([{ kind: "incident", id: event.id, incident: { closedAt: expect.any(String) } }]);
    expect(grouped.items[0].repairs).toHaveLength(2);
    expect(grouped.items[0].repairs).toEqual(expect.arrayContaining([
      expect.objectContaining({ id: repair, status: "in_progress" }),
      expect.objectContaining({ id: second, status: "reported" }),
    ]));
    expect((await inbox("view=repairs")).total).toBe(2);
    expect((await inbox(`order_id=${repair}`)).items).toMatchObject([{ id: repair, kind: "work_order" }]);
    expect((await inbox("view=history")).items).toEqual([]);
    expect((await submit(payload)).json()).toEqual(first.json());

    const reopen = await app.inject({ method: "POST", url: `${incident}/reopen`, headers });
    expect(reopen.statusCode, reopen.body).toBe(200);
    const cancel = await app.inject({ method: "PATCH", url: `${base}/work-orders/${second}`, headers, payload: {
      status: "cancelled", cancellation_reason: "Battery tested OK",
    } });
    expect(cancel.statusCode, cancel.body).toBe(200);
    const finish = () => app.inject({ method: "PATCH", url: orderPath, headers, payload: {
      status: "completed", completion_cost: 50000, resolution_notes: "Repaired starter",
    } });
    const results = await Promise.all([finish(), finish()]);
    expect(results.map(r => r.statusCode).sort()).toEqual([200, 400]);
    expect((await inbox()).items).toMatchObject([{ id: event.id, incident: { closedAt: null } }]);
    expect((await app.inject({ method: "POST", url: `${incident}/close`, headers })).statusCode).toBe(200);
    expect((await inbox()).items).toEqual([]);
    expect((await inbox("view=history&q=battery")).items).toMatchObject([{ id: event.id }]);
    expect(await db.select().from(serviceRecords)).toHaveLength(1);
  } finally {
    await app.close();
    await client.close();
  }
});

it("rolls back invalid evidence and audits assignment changes without moving the repair", async () => {
  const { app, client, db, orgId, userId, base, driver, member, event, headers, submit, inbox } = await workspace();
  try {
    const report = { ...event, category: "breakdown", odometer_km: 13000 };
    expect((await submit({ ...report, photo_ids: [uuid()] })).statusCode).toBe(422);
    expect((await inbox()).total).toBe(0);
    const repair = (await submit(report)).json().work_order_id;
    const url = `${base}/work-orders/${repair}`;
    const patch = (payload: object) => app.inject({ method: "PATCH", url, headers, payload });
    const mine = await app.inject({ url: "/v1/drivers/my-work-orders", headers: driver.headers });
    expect(mine.json().items).toMatchObject([{ id: repair, incident_id: event.id }]);
    const mechanic = await member("org_mechanic", "second_mechanic");
    const assigned = await patch({ assigned_to: mechanic.id, urgency: "critical", description: "Repaired description" });
    expect(assigned.statusCode, assigned.body).toBe(200);
    expect(assigned.json()).toMatchObject({ status: "reported", urgency: "critical", severity: "high" });
    const revision = { expected_updated_at: assigned.json().updated_at };
    expect((await inbox("", mechanic.headers)).total).toBe(1);
    expect((await patch({ assigned_to: driver.id })).statusCode).toBe(422);
    expect((await patch({ ...revision, assigned_to: null })).statusCode).toBe(200);
    expect((await inbox("", mechanic.headers)).total).toBe(0);
    expect((await patch({ ...revision, status: "in_progress" })).statusCode).toBe(409);
    const history = (await app.inject({ url: url + "/history", headers })).json();
    expect(history.items).toHaveLength(2);
    expect(history.items[0]).toMatchObject({ actorId: userId, before: { description: event.description }, after: { assigned_to: mechanic.id } });
    expect((await app.inject({ url: url + "/history", headers: mechanic.headers })).statusCode).toBe(403);
    expect((await inbox("page=2")).items).toEqual([]);
    expect((await app.inject({ url: `/v1/organizations/${uuid()}/work-order-inbox`, headers })).statusCode).toBeGreaterThanOrEqual(403);
  } finally {
    await app.close();
    await client.close();
  }
});

it("pages groups deterministically and counts a shared repair once", async () => {
  const { app, client, base, db, driver, orgId, vehicleId, headers, event, submit, inbox } = await workspace();
  try {
    const breakdown = await submit({ ...event, category: "breakdown", odometer_km: 12000 });
    const repair = breakdown.json().work_order_id;
    const collision = uuid();
    expect((await submit({ ...event, id: collision, category: "accident" })).statusCode).toBe(201);
    const link = `${base}/incidents/${collision}/work-orders/${repair}`;
    expect((await app.inject({ method: "PUT", url: link, headers, payload: {} })).statusCode).toBe(200);
    const grouped = await inbox();
    expect(grouped.counts).toEqual({ openIncidents: 2, openRepairs: 1, urgentRepairs: 1 });
    expect(grouped.items.flatMap((item: { repairs: unknown[] }) => item.repairs)).toHaveLength(1);
    expect((await inbox("view=repairs")).total).toBe(1);
    expect((await inbox("view=incidents")).items).toMatchObject([
      { repairs: [{ id: repair }] }, { repairs: [{ id: repair }] },
    ]);
    const cases = Array.from({ length: 51 }, () => ({
      id: uuid(), orgId, vehicleId, reportedBy: driver.id, eventAt: new Date(event.event_at),
      category: "damage" as const, description: "Scratched mirror",
    }));
    await db.insert(fleetIncidents).values(cases);
    const first = await inbox("q=mirror");
    const second = await inbox("q=mirror&page=2");
    expect(first).toMatchObject({ total: 51, hasMore: true });
    expect(first.items).toHaveLength(50);
    expect(second.hasMore).toBe(false);
    expect([...first.items, ...second.items].map(item => item.id)).toEqual(cases.map(item => item.id).sort());
  } finally {
    await app.close();
    await client.close();
  }
});
