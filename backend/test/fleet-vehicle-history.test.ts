import { eq } from "drizzle-orm";
import { expect, it } from "vitest";
import { organizationMembers, organizationVehicles, serviceRecords, users } from "../src/db/schema.js";
import { signAccess } from "../src/lib/crypto.js";
import { analyticsFixture } from "./analytics-fixture.js";
import { testEnv, uuid } from "./helpers.js";

it("traces incident repairs to completed services and respects roles and ownership periods", async () => {
  const { app, client, db, headers, orgId, userId, vehicleId } = await analyticsFixture();
  const base = `/v1/organizations/${orgId}`;
  const history = `${base}/vehicles/${vehicleId}/history`;
  try {
    const mechanicId = uuid();
    await db.insert(users).values({ id: mechanicId, email: "history-mechanic@test.local", username: "history_mechanic",
      displayName: "History mechanic", role: "owner", plan: "fleet" });
    await db.insert(organizationMembers).values({ id: uuid(), orgId, userId: mechanicId, role: "org_mechanic" });
    const { token } = await signAccess(testEnv, { sub: mechanicId, role: "owner", plan: "fleet", aud: testEnv.JWT_FLEET_AUD });
    const mechanicHeaders = { authorization: `Bearer ${token}` };

    const incidentId = uuid();
    const incident = await app.inject({ method: "POST", url: `${base}/incidents`, headers, payload: {
      id: incidentId, vehicle_id: vehicleId, category: "accident", description: "Damage on both sides",
      event_at: "2025-02-01T09:00:00Z",
    } });
    expect(incident.statusCode, incident.body).toBe(201);
    const repairIds = [uuid(), uuid()];
    const generatedServices = [];
    for (const [index, repairId] of repairIds.entries()) {
      const repair = await app.inject({ method: "POST", url: `${base}/incidents/${incidentId}/work-orders`, headers, payload: {
        id: repairId, description: `Repair damaged panel ${index + 1}`, issue_type: "wear_tear", urgency: "medium", odometer_km: 12000,
      } });
      expect(repair.statusCode, repair.body).toBe(201);
      const orderPath = `${base}/work-orders/${repairId}`;
      const start = await app.inject({ method: "PATCH", url: orderPath, headers, payload: {
        status: "in_progress", ...(index === 0 ? { assigned_to: mechanicId } : {}),
      } });
      expect(start.statusCode, start.body).toBe(200);
      const completion = { method: "PATCH" as const, url: orderPath, headers, payload: {
        status: "completed", completion_cost: 50000, resolution_notes: "Panel repaired",
      } };
      const completed = await app.inject(completion);
      expect(completed.statusCode, completed.body).toBe(200);
      const serviceId = completed.json().service_record.id;
      generatedServices.push(serviceId);
      expect(completed.json().completed_service_record_id).toBe(serviceId);
      expect((await app.inject(completion)).statusCode).toBe(400);
    }
    const standaloneId = uuid();
    await db.insert(serviceRecords).values({ id: standaloneId, vehicleId, createdBy: userId,
      title: "Routine oil change", servicedOn: "2025-03-01", totalCost: "20000" });

    const timeline = await app.inject({ url: history, headers });
    expect(timeline.statusCode, timeline.body).toBe(200);
    const { items, hasMore } = timeline.json();
    expect(items).toHaveLength(6);
    expect(hasMore).toBe(false);
    expect(items.at(-1)).toMatchObject({ kind: "incident", id: incidentId, work_orders: expect.arrayContaining(
      repairIds.map(id => expect.objectContaining({ id })),
    ) });
    for (const [index, repairId] of repairIds.entries()) {
      expect(items).toContainEqual(expect.objectContaining({ kind: "work_order", id: repairId, service_record_id: generatedServices[index] }));
      expect(items).toContainEqual(expect.objectContaining({ kind: "service", id: generatedServices[index], work_order_id: repairId }));
    }
    const serviceTimeline = await app.inject({ url: `${history}?kind=service`, headers });
    expect(serviceTimeline.json().items).toHaveLength(3);
    expect(serviceTimeline.json().items.at(-1)).toMatchObject({ id: standaloneId, work_order_id: null });
    const mechanicTimeline = await app.inject({ url: history, headers: mechanicHeaders });
    expect(mechanicTimeline.json().items).not.toContainEqual(expect.objectContaining({ id: repairIds[1] }));
    expect(mechanicTimeline.json().items.find((entry: { id: string }) => entry.id === incidentId))
      .toMatchObject({ work_orders: [{ id: repairIds[0] }] });
    expect(mechanicTimeline.json().items.find((entry: { id: string }) => entry.id === generatedServices[1]))
      .toMatchObject({ work_order_id: null });
    const mechanicIncident = await app.inject({ url: `${base}/incidents/${incidentId}`, headers: mechanicHeaders });
    expect(mechanicIncident.json().repairs).toMatchObject([{ id: repairIds[0] }]);

    await db.delete(organizationVehicles).where(eq(organizationVehicles.vehicleId, vehicleId));
    expect((await app.inject({ url: history, headers })).statusCode).toBe(404);
    await db.insert(organizationVehicles).values({ id: uuid(), orgId, vehicleId, addedBy: userId,
      status: "available", lifecycleTemplate: "commercial" });
    expect((await app.inject({ url: history, headers })).json()).toEqual({ items: [], hasMore: false });
    expect((await app.inject({ url: `${base}/incidents/${incidentId}`, headers })).statusCode).toBe(200);

    const newServiceIds = Array.from({ length: 31 }, () => uuid()).sort();
    await db.insert(serviceRecords).values(newServiceIds.map(id => ({
      id, vehicleId, createdBy: userId, servicedOn: "2026-09-01", totalCost: "10000",
    })));
    const firstPage = await app.inject({ url: `${history}?kind=service`, headers });
    const secondPage = await app.inject({ url: `${history}?kind=service&page=2`, headers });
    expect(firstPage.json().hasMore).toBe(true);
    expect(secondPage.json().hasMore).toBe(false);
    expect([...firstPage.json().items, ...secondPage.json().items].map(entry => entry.id)).toEqual(newServiceIds);
  } finally {
    await app.close();
    await client.close();
  }
}, 30000);
