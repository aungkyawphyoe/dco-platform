import { eq } from "drizzle-orm";
import { expect, it } from "vitest";
import { driverAssignments, organizationMembers, trips, users, vehicles } from "../src/db/schema.js";
import { signAccess } from "../src/lib/crypto.js";
import { analyticsFixture } from "./analytics-fixture.js";
import { createTestApp, testEnv, uuid } from "./helpers.js";

it("syncs a free owner's trip once and advances only a higher odometer", async () => {
  const { app, db, client } = await createTestApp();
  try {
    const signup = await app.inject({ method: "POST", url: "/v1/auth/signup",
      payload: { email: "trips-owner@test.local", password: "password1" } });
    const headers = { authorization: `Bearer ${signup.json().access_token}` };
    const vehicleId = uuid();
    const created = await app.inject({ method: "POST", url: "/v1/vehicles", headers, payload: {
      id: vehicleId, name: "Family car", make: "Honda", model: "Civic", year: 2020,
      license_plate: "TRIPS-1", fuel_type: "petrol", mileage: 110, mileage_unit: "km",
    } });
    expect(created.statusCode, created.body).toBe(201);
    const time = Date.now();
    const operation = {
      entity_id: uuid(), entity_type: "trip", op: "upsert", client_ts: new Date(time).toISOString(),
      payload: { vehicle_id: vehicleId, origin: "Home", destination: "Office", driver_label: "Aye", note: "Delivery", purpose: "business",
        started_at: new Date(time + 1000).toISOString(), ended_at: new Date(time + 2000).toISOString(),
        start_odometer: 100, end_odometer: 108, odometer_unit: "km" },
    };
    const push = (row: typeof operation) => app.inject({ method: "POST", url: "/v1/sync/push", headers,
      payload: { operations: [row] } });
    for (let attempt = 0; attempt < 2; attempt++) {
      const result = await push(operation);
      expect(result.json().results[0].status, result.body).toMatch(/applied|idempotent/);
    }
    expect(await db.select().from(trips)).toHaveLength(1);
    expect(Number((await db.select().from(vehicles).where(eq(vehicles.id, vehicleId)))[0].mileage)).toBe(110);

    const overlapping = await push({ ...operation, entity_id: uuid() });
    expect(overlapping.json().results[0].error.error.code).toBe("trip_overlap");
    const second = await push({ ...operation, entity_id: uuid(), payload: { ...operation.payload,
      started_at: new Date(time + 2000).toISOString(), ended_at: new Date(time + 3000).toISOString(),
      start_odometer: 110, end_odometer: 122.4 } });
    expect(second.json().results[0].status, second.body).toMatch(/applied|idempotent/);
    const changed = await app.inject({ url: "/v1/sync/changes?cursor=", headers });
    expect(changed.json().changes).toContainEqual(expect.objectContaining({
      entity_type: "trip", entity_id: operation.entity_id, payload: expect.objectContaining({ end_odometer: 108, origin: "Home", driver_label: "Aye", note: "Delivery" }),
    }));
    expect(Number((await db.select().from(vehicles).where(eq(vehicles.id, vehicleId)))[0].mileage)).toBe(122.4);
  } finally {
    await app.close();
    await client.close();
  }
}, 30000);

it("keeps fleet trips author-scoped and quarantines submissions after revocation", async () => {
  const { app, db, client, headers, orgId, vehicleId, userId } = await analyticsFixture();
  const base = `/v1/organizations/${orgId}`;
  async function driver(name: string) {
    const id = uuid();
    await db.insert(users).values({ id, email: `${name}@test.local`, username: name,
      displayName: name, role: "owner", plan: "free" });
    await db.insert(organizationMembers).values({ id: uuid(), orgId, userId: id, role: "org_driver" });
    const [assignment] = await db.insert(driverAssignments).values({ id: uuid(), orgId, vehicleId, driverId: id, assignedBy: userId, status: "active" }).returning();
    const { token } = await signAccess(testEnv, { sub: id, role: "owner", plan: "free", aud: testEnv.JWT_OWNER_AUD });
    return { id, assignment: assignment.id, headers: { authorization: `Bearer ${token}` } };
  }
  try {
    const actor = await driver("trip_driver_a");
    const other = await driver("trip_driver_b");
    const time = Date.now();
    const operation = {
      operation_id: uuid(), entity_type: "trip", entity_id: uuid(), vehicle_id: vehicleId, op: "upsert", expected_revision: null,
      payload: { vehicle_id: vehicleId, destination: "Warehouse", purpose: "delivery", billable: true,
        started_at: new Date(time + 1000).toISOString(), ended_at: new Date(time + 2000).toISOString(),
        start_odometer: 12000, end_odometer: 12008, odometer_unit: "km" },
    };
    const push = (row: typeof operation) => app.inject({ method: "POST", url: `${base}/sync/push`,
      headers: actor.headers, payload: { operations: [row] } });
    const result = await push(operation);
    expect(result.json().results[0], result.body).toMatchObject({ status: "applied" });

    const pull = (auth: typeof actor.headers) => app.inject({ url: `${base}/sync/changes`, headers: auth });
    expect((await pull(actor.headers)).json().changes).toContainEqual(expect.objectContaining({ entity_id: operation.entity_id }));
    expect((await pull(other.headers)).json().changes).not.toContainEqual(expect.objectContaining({ entity_id: operation.entity_id }));
    expect((await app.inject({ url: `${base}/trips`, headers: other.headers })).statusCode).toBe(403);
    const portal = await app.inject({ url: `${base}/trips?billable=true&from=${new Date(time).toISOString().slice(0, 10)}`, headers });
    expect(portal.json().items, portal.body).toMatchObject([{ id: operation.entity_id, driver_name: "trip_driver_a" }]);

    await db.update(driverAssignments).set({ status: "completed", unassignedAt: new Date() }).where(eq(driverAssignments.id, actor.assignment));
    const pending = { ...operation, operation_id: uuid(), entity_id: uuid(), payload: { ...operation.payload,
      started_at: new Date(time + 3000).toISOString(), ended_at: new Date(time + 4000).toISOString(), end_odometer: 12012 } };
    const review = await push(pending);
    expect(review.json().results[0], review.body).toMatchObject({ status: "review" });
    expect(await db.select().from(trips)).toHaveLength(1);
    const accepted = await app.inject({ method: "POST", url: `${base}/reviews/${pending.operation_id}/decision`,
      headers, payload: { decision: "accept", expected_revision: null } });
    expect(accepted.statusCode, accepted.body).toBe(200);
    expect(await db.select().from(trips)).toHaveLength(2);
    expect(Number((await db.select().from(vehicles).where(eq(vehicles.id, vehicleId)))[0].mileage)).toBe(12012);
  } finally {
    await app.close();
    await client.close();
  }
}, 30000);
