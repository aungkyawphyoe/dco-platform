import { eq } from "drizzle-orm";
import { expect, it } from "vitest";
import { driverAssignments, expenses, fuelLogs, organizationMembers, organizations, routeEvents, tripAmendments, trips, users, vehicles } from "../src/db/schema.js";
import { signAccess } from "../src/lib/crypto.js";
import { measureTrack } from "../src/modules/trip-tracks.js";
import { analyticsFixture } from "./analytics-fixture.js";
import { testEnv, uuid } from "./helpers.js";

it("publishes a frozen route, accepts competing offline work only through review, and reconciles trips", async () => {
  const { app, db, client, headers, userId, vehicleId, orgId } = await analyticsFixture();
  const base = `/v1/organizations/${orgId}`;
  const originalGps = app.env.TRIP_GPS_ENABLED;
  app.env.TRIP_GPS_ENABLED = "off";
  async function driver(name: string) {
    const id = uuid();
    await db.insert(users).values({ id, email: `${name}@test.local`, username: name,
      displayName: name, role: "owner", plan: "free" });
    await db.insert(organizationMembers).values({ id: uuid(), orgId, userId: id, role: "org_driver" });
    await db.insert(driverAssignments).values({ id: uuid(), orgId, vehicleId, driverId: id, assignedBy: userId });
    const { token } = await signAccess(testEnv, { sub: id, role: "owner", plan: "free", aud: testEnv.JWT_OWNER_AUD });
    return { id, headers: { authorization: `Bearer ${token}` } };
  }
  try {
    await db.update(organizations).set({ currency: "MMK" }).where(eq(organizations.id, orgId));
    const one = await driver("route_first");
    const two = await driver("route_second");
    const t = Date.now() + 2000;
    const timestamp = (n: number) => new Date(t + n * 1000).toISOString();
    const template = uuid(), run = uuid(), firstStop = uuid(), lastStop = uuid();
    const path = [
      { lat: 16.81, lng: 96.15, stop_id: firstStop },
      { lat: 16.815, lng: 96.153 },
      { lat: 16.82, lng: 96.16, stop_id: lastStop },
    ];
    const plan = { path, name: "Warehouse loop", expected_distance_km: 100, distance_alert_percent: 10,
      expected_energy: { quantity: 9, unit: "L" }, energy_alert_percent: 20,
      stops: [{ id: firstStop, name: "Load" }, { id: lastStop, name: "Unload" }] };
    for (const invalid of [
      [path[0]], [path[0], { lat: 91, lng: 0 }, path[2]], [path[2], path[0]],
      [path[0], path[1]], [path[0], path[2], path[1]], [path[0], { ...path[0], stop_id: lastStop }],
    ]) {
      const rejected = await app.inject({ method: "POST", url: `${base}/route-templates`, headers,
        payload: { id: uuid(), plan: { ...plan, path: invalid } } });
      expect(rejected.statusCode).toBe(422);
    }
    const draft = uuid();
    const legacy = await app.inject({ method: "POST", url: `${base}/route-templates`, headers,
      payload: { id: draft, plan: { ...plan, path: undefined } } });
    expect(legacy.statusCode).toBe(201);
    const incomplete = await app.inject({ method: "POST", url: `${base}/route-runs`, headers, payload: {
      id: uuid(), vehicle_id: vehicleId, driver_id: one.id, template_id: draft, template_revision: 1, scheduled_at: timestamp(0),
    } });
    expect(incomplete.statusCode).toBe(422);
    const create = await app.inject({ method: "POST", url: `${base}/route-templates`, headers, payload: { id: template, plan } });
    expect(create.statusCode, create.body).toBe(201);
    const published = await app.inject({ method: "POST", url: `${base}/route-runs`, headers, payload: {
      id: run, vehicle_id: vehicleId, driver_id: one.id, template_id: template, template_revision: 1, scheduled_at: timestamp(0),
    } });
    expect(published.statusCode, published.body).toBe(201);
    const editTemplate = await app.inject({ method: "PATCH", url: `${base}/route-templates/${template}`, headers,
      payload: { revision: 1, plan: { ...plan, path: [path[0], { lat: 16.818, lng: 96.158 }, path[2]], expected_distance_km: 150 } } });
    expect(editTemplate.statusCode, editTemplate.body).toBe(200);
    const stripped = await app.inject({ method: "PATCH", url: `${base}/route-templates/${template}`, headers,
      payload: { revision: 2, plan: { ...plan, path: undefined } } });
    expect(stripped.statusCode).toBe(409);

    const pending = await app.inject({ url: `${base}/driver-routes`, headers: two.headers });
    expect(pending.json().items).toEqual([]);
    const assigned = await app.inject({ url: `${base}/driver-routes`, headers: one.headers });
    expect(assigned.json().items[0].plan).toMatchObject({ expected_distance_km: 100, path });

    const submit = (actor: Awaited<ReturnType<typeof driver>>, payload: object) => app.inject({
      method: "POST", url: `${base}/driver-routes/${run}/events`, headers: actor.headers, payload,
    });
    const start = { id: uuid(), revision: 1, event_at: timestamp(1), action: { kind: "start" } };
    for (let i = 0; i < 2; i++) expect((await submit(one, start)).json()).toEqual({ status: "accepted" });
    expect((await submit(one, { id: uuid(), revision: 1, event_at: timestamp(2), action: {
      kind: "stop", state: "completed", stop_id: firstStop,
    } })).json()).toEqual({ status: "accepted" });
    const sendTrip = (actor: Awaited<ReturnType<typeof driver>>, vehicleTrip: {
      id: string; revision: number; from: number; to: number; start: number; end: number; sourceId?: string;
    }) => app.inject({
      method: "POST", url: `${base}/sync/push`, headers: actor.headers, payload: { operations: [
        { operation_id: uuid(), entity_type: "trip", entity_id: vehicleTrip.id, vehicle_id: vehicleId, op: "upsert",
          expected_revision: null,
          payload: { destination: "Warehouse loop", purpose: "delivery", started_at: timestamp(vehicleTrip.from),
            ended_at: timestamp(vehicleTrip.to), start_odometer: vehicleTrip.start, end_odometer: vehicleTrip.end, odometer_unit: "km",
            route_run_id: run, route_run_revision: vehicleTrip.revision,
            expense_links: vehicleTrip.sourceId ? [{ kind: "expense", source_id: vehicleTrip.sourceId }] : [],
          } },
      ] },
    });
    const toll = uuid();
    await db.insert(expenses).values({ id: toll, category: "tolls", amount: "1000", currency: "MMK",
      vehicleId, createdBy: one.id, incurredOn: new Date(t).toISOString().slice(0, 10) });
    const first = uuid();
    const firstTrip = await sendTrip(one, { id: first, revision: 1, from: 1, to: 61, start: 12000, end: 12051, sourceId: toll });
    expect(firstTrip.json().results[0], firstTrip.body).toMatchObject({ status: "applied" });
    const handoff = await app.inject({ method: "PATCH", url: `${base}/route-runs/${run}`, headers,
      payload: { revision: 1, driver_id: two.id } });
    expect(handoff.statusCode, handoff.body).toBe(200);
    const next = await app.inject({ url: `${base}/driver-routes`, headers: two.headers });
    expect(next.json().items).toMatchObject([{ revision: 2, template_revision: 1, plan: { path } }]);
    const stale = uuid();
    expect((await submit(one, { id: stale, revision: 1, event_at: timestamp(50), action: {
      kind: "stop", state: "completed", stop_id: lastStop,
    } })).json()).toEqual({ status: "review" });

    expect((await submit(two, { id: uuid(), revision: 2, event_at: timestamp(65), action: { kind: "start" } })).json()).toEqual({ status: "accepted" });
    expect((await submit(two, { id: uuid(), revision: 2, event_at: timestamp(70), action: {
      kind: "stop", state: "skipped", stop_id: lastStop, reason: "Receiver absent",
    } })).json()).toEqual({ status: "accepted" });
    const second = uuid();
    const secondTrip = await sendTrip(two, { id: second, revision: 2, from: 65, to: 100, start: 12051, end: 12112 });
    expect(secondTrip.json().results[0], secondTrip.body).toMatchObject({ status: "applied" });
    expect((await submit(two, { id: uuid(), revision: 2, event_at: timestamp(101), action: { kind: "finish" } })).json()).toEqual({ status: "accepted" });
    const reportDate = new Date(t).toISOString().slice(0, 10);
    for (const [days, reading] of [[-2, 11990], [-1, 12150]] as const) {
      await db.insert(fuelLogs).values({
        id: uuid(), userId, vehicleId, kind: "refuel", fuelTypeName: "Diesel", unit: "L",
        fillStatus: "full", loggedOn: new Date(t + days * 86400000).toISOString().slice(0, 10),
        amount: "16", cost: "64000", odometer: String(reading), currency: "MMK",
      });
    }
    const routes = await app.inject({ url: `${base}/route-runs`, headers });
    expect(routes.statusCode, routes.body).toBe(200);
    expect(routes.json().items[0]).toMatchObject({ state: "completed", metrics: {
      gps_complete: false, gps_distance_km: null,
      distance_km: 112, distance_variance_km: 12, alerts: ["distance", "energy"],
      linked_costs: [{ amount: 1000, source_id: toll }], recorded_spend: 1000, estimated_operating_cost: 45800,
    } });
    const compared = await app.inject({ url: `${base}/route-runs/report?from=${reportDate}&through=${reportDate}`, headers });
    expect(compared.json(), compared.body).toMatchObject({ completed_runs: 1, recorded_runs: 1,
      recorded_spend_per_km: 1000 / 112, estimated_cost_per_km: 45800 / 112 });
    expect(await db.select().from(routeEvents).where(eq(routeEvents.id, start.id))).toHaveLength(1);

    app.env.TRIP_GPS_ENABLED = "on";
    const track = `${base}/records/trips/${first}/track`;
    const batch = uuid();
    const points = [{ at: timestamp(2), lat: 16.8, lon: 96.15, accuracy: 5 },
      { at: timestamp(50), lat: 16.81, lon: 96.15, accuracy: 5 }];
    expect((await app.inject({ method: "PUT", url: `${track}/batches/${batch}`, headers: one.headers, payload: { points } })).statusCode).toBe(200);
    const finalized = await app.inject({ method: "POST", url: `${track}/complete`, headers: one.headers,
      payload: { batch_ids: [batch], interrupted: false } });
    expect(finalized.statusCode, finalized.body).toBe(200);
    expect(finalized.json().complete).toBe(true);
    expect((await app.inject({ url: track, headers: two.headers })).statusCode).toBe(404);

    const patch = { operation_id: uuid(), revision: 1, void: true, reason: "Duplicate entry" };
    const voidResult = await app.inject({ method: "PATCH", url: `${base}/records/vehicles/${vehicleId}/trips/${first}`,
      headers, payload: patch });
    expect(voidResult.statusCode, voidResult.body).toBe(200);
    expect(voidResult.json().voided_at).toBeTruthy();
    expect(await db.select().from(tripAmendments)).toHaveLength(1);
    expect(Number((await db.select().from(vehicles).where(eq(vehicles.id, vehicleId)))[0].mileage)).toBe(12112);
    expect(await db.select().from(trips)).toHaveLength(2);
    expect((await app.inject({ url: track, headers: one.headers })).json().points).toEqual([]);
    const corrected = await app.inject({ url: `${base}/route-runs`, headers });
    expect(corrected.json().items[0].metrics).toMatchObject({ distance_km: null, alerts: [] });
  } finally {
    app.env.TRIP_GPS_ENABLED = originalGps;
    await app.close();
    await client.close();
  }
}, 30000);

it("leaves long location gaps out of GPS distance and reports incomplete coverage", () => {
  const from = new Date("2026-12-01T08:00:00Z");
  const to = new Date("2026-12-01T08:30:00Z");
  const result = measureTrack([
    { at: from.toISOString(), lat: 17, lon: 96, accuracy: 5 },
    { at: to.toISOString(), lat: 17.1, lon: 96.1, accuracy: 5 },
  ], from, to, false);
  expect(result).toEqual({ distanceKm: 0, pointCount: 2, complete: false });
});
