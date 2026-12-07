import { eq } from "drizzle-orm";
import { expect, it } from "vitest";
import { expenses, organizationMembers, organizations, organizationVehicles, vehicles } from "../src/db/schema.js";
import { signAccess } from "../src/lib/crypto.js";
import { createTestApp, testEnv, uuid } from "./helpers.js";

it("isolates ERP expenses and replays edits across snapshot pagination and key rotation", async () => {
  const { db, app, client } = await createTestApp();
  const feed = "/v1/external/expenses";
  try {
    async function account() {
      const signup = await app.inject({ method: "POST", url: "/v1/auth/signup",
        payload: { email: `${uuid()}@test.local`, password: "password1" } });
      expect(signup.statusCode, signup.body).toBe(201);
      return String(signup.json().user.id);
    }
    async function fleet(user: string) {
      const orgId = uuid();
      await db.insert(organizations).values({ id: orgId, name: "Fleet", type: "commercial", status: "active",
        billingMigrated: false, adminUserId: user, createdBy: user });
      await db.insert(organizationMembers).values({ id: uuid(), orgId, userId: user, role: "org_admin" });
      const jwt = await signAccess(testEnv, { sub: user, role: "owner", plan: "free", aud: testEnv.JWT_FLEET_AUD });
      const headers = { authorization: `Bearer ${jwt.token}` };
      const base = `/v1/organizations/${orgId}/erp/connections`;
      const issued = await app.inject({ method: "POST", url: base, headers, payload: { name: "Finance ERP" } });
      expect(issued.statusCode, issued.body).toBe(201);
      expect(issued.headers["cache-control"]).toBe("no-store");
      const { connectionId, secret } = issued.json();
      return { orgId, base, headers, connectionId, key: String(secret) };
    }
    const user = await account();
    const buyer = await account();
    const a = await fleet(user);
    const b = await fleet(buyer);
    const manager = await account();
    await db.insert(organizationMembers).values({ id: uuid(), orgId: a.orgId, userId: manager, role: "org_manager" });
    const managerToken = await signAccess(testEnv, { sub: manager, role: "owner", plan: "free", aud: testEnv.JWT_FLEET_AUD });
    const managerHeaders = { authorization: `Bearer ${managerToken.token}` };
    expect((await app.inject({ url: `/v1/organizations/${a.orgId}/erp/reference`, headers: managerHeaders })).statusCode).toBe(200);
    expect((await app.inject({ url: a.base, headers: managerHeaders })).statusCode).toBe(403);
    expect((await app.inject({ url: a.base, headers: b.headers })).statusCode).toBe(403);
    const vehicleId = uuid();
    const linkId = uuid();
    await db.insert(vehicles).values({ id: vehicleId, userId: user, name: "Truck 07", make: "Toyota",
      model: "Hilux", year: 2020, licensePlate: "07", fuelType: "petrol", mileage: "0" });
    const personal = uuid();
    await db.insert(expenses).values({ id: personal, vehicleId, createdBy: user, amount: "125.88",
      category: "parking", incurredOn: "2026-10-29" });
    await db.insert(organizationVehicles).values({ id: linkId, orgId: a.orgId, vehicleId,
      lifecycleTemplate: "commercial", status: "available", addedBy: user });
    const [first, second] = [uuid(), uuid()].sort();
    await db.insert(expenses).values([first, second].map(id => ({
      id, vehicleId, createdBy: user, amount: "185000.25", category: "maintenance" as const, incurredOn: "2026-10-29",
    })));

    const read = (key: string, url = feed) => app.inject({ url, headers: { "x-api-key": key } });
    const opening = await read(a.key, `${feed}?limit=1`);
    expect(opening.statusCode, opening.body).toBe(200);
    expect(opening.json().items).toEqual([expect.objectContaining({ id: first, amount: "185000.25" })]);
    const next = opening.json().next_cursor;
    await db.update(expenses).set({ amount: "184000.25" }).where(eq(expenses.id, second));
    await db.delete(expenses).where(eq(expenses.id, first));

    expect((await read(b.key, `${feed}?cursor=${next}`)).statusCode).toBe(400);
    expect((await read(a.key, `${feed}?cursor=${next}broken`)).statusCode).toBe(400);
    expect((await read(a.key, `${feed}?incurred_from=2026-10-30`)).json().items).toEqual([]);
    expect((await read(b.key)).json().items).toEqual([]);
    const lastUrl = `${feed}?cursor=${next}&limit=1`;
    const last = await read(a.key, lastUrl);
    expect(last.json().items).toEqual([expect.objectContaining({ id: second, amount: "185000.25" })]);
    expect((await read(a.key, lastUrl)).json().items).toEqual(last.json().items);

    const rotate = await app.inject({ method: "POST", url: `${a.base}/${a.connectionId}/rotate`, headers: a.headers });
    expect(rotate.statusCode, rotate.body).toBe(200);
    const replacement = rotate.json().secret;
    const checkpoint = `${feed}/changes?cursor=${last.json().change_cursor}`;
    const updates = await read(replacement, checkpoint);
    expect(updates.json().items).toEqual([
      { operation: "upsert", expense: expect.objectContaining({ id: second, amount: "184000.25" }) },
      { operation: "delete", id: first },
    ]);
    expect((await read(a.key, checkpoint)).statusCode).toBe(200);
    const connections = await app.inject({ url: a.base, headers: a.headers });
    expect(connections.body).not.toContain(replacement);
    const previous = connections.json().items[0].keys.find((key: { id: string }) => a.key.includes(key.id));
    expect((await app.inject({ method: "POST", url: `${a.base}/${a.connectionId}/keys/${previous.id}/retire`,
      headers: a.headers })).statusCode).toBe(200);
    expect((await read(a.key)).statusCode).toBe(401);

    await db.transaction(async tx => {
      await tx.update(vehicles).set({ userId: buyer }).where(eq(vehicles.id, vehicleId));
      await tx.delete(organizationVehicles).where(eq(organizationVehicles.id, linkId));
    });
    await db.update(vehicles).set({ name: "Private buyer label" }).where(eq(vehicles.id, vehicleId));
    await db.insert(expenses).values({ id: uuid(), vehicleId, createdBy: buyer, amount: "125.00",
      category: "parking", incurredOn: "2026-12-01" });
    expect((await read(replacement)).json().items).toEqual([
      expect.objectContaining({ id: second, vehicle: { id: vehicleId, label: "Truck 07" } }),
    ]);
    expect((await app.inject({ method: "POST", url: feed, headers: { "x-api-key": replacement } })).statusCode).toBe(404);
    expect((await app.inject({ method: "POST", url: `${a.base}/${a.connectionId}/revoke`, headers: a.headers })).statusCode).toBe(200);
    expect((await read(replacement)).statusCode).toBe(401);
    expect((await read(b.key)).statusCode).toBe(200);
  } finally {
    await app.close();
    await client.close();
  }
});
