import { eq } from "drizzle-orm";
import { notificationFeed, users, vehicles, vehicleShares } from "../src/db/schema.js";
import { describe, expect, it } from "vitest";
import { createTestApp, testEnv, uuid } from "./helpers.js";

async function signup(app: { inject: Function }, label: string) {
  const email = `${label}-${uuid()}@test.local`;
  const res = await app.inject({
    method: "POST",
    url: "/v1/auth/signup",
    payload: { email, password: "password1" },
  }) as { statusCode: number; json: () => { access_token: string; user: { id: string } } };
  expect(res.statusCode).toBe(201);
  return { id: res.json().user.id, token: res.json().access_token };
}

async function adminToken(app: { inject: Function }) {
  const res = await app.inject({
    method: "POST",
    url: "/v1/auth/login",
    payload: { email: testEnv.BOOTSTRAP_ADMIN_EMAIL, password: testEnv.BOOTSTRAP_ADMIN_PASSWORD },
  }) as { statusCode: number; json: () => { access_token: string } };
  expect(res.statusCode).toBe(200);
  return res.json().access_token;
}

async function setPlan(app: { inject: Function }, userId: string, plan: string) {
  const res = await app.inject({
    method: "PATCH",
    url: `/v1/admin/users/${userId}`,
    headers: { authorization: `Bearer ${await adminToken(app)}` },
    payload: { plan },
  });
  expect(res.statusCode).toBe(200);
}

const auth = (token: string) => ({ authorization: `Bearer ${token}` });

function vehiclePayload(id = uuid()) {
  return {
    id,
    name: "Daily",
    make: "Toyota",
    model: "Camry",
    year: 2020,
    license_plate: `ABC${id.slice(0, 4)}`,
    fuel_type: "petrol",
    mileage: 10000,
  };
}

async function createVehicle(app: { inject: Function }, token: string, payload = vehiclePayload()) {
  const res = await app.inject({ method: "POST", url: "/v1/vehicles", headers: auth(token), payload });
  return { statusCode: res.statusCode, body: res.json() as Record<string, unknown>, payload };
}

describe("vehicle plan limit enforcement (POST /v1/vehicles)", () => {
  it("free: 403 LIMIT_EXCEEDED at the cap with pricing.md details, idempotent replay still passes", async () => {
    const { app } = await createTestApp();
    const owner = await signup(app, "lim-free");

    const first = await createVehicle(app, owner.token);
    expect(first.statusCode).toBe(201);

    const blocked = await createVehicle(app, owner.token);
    expect(blocked.statusCode).toBe(403);
    const error = blocked.body.error as { code: string; message: string; details: Record<string, unknown> };
    expect(error.code).toBe("LIMIT_EXCEEDED");
    expect(error.message).toBe("Free plan allows 1 vehicle. Upgrade to Lite for 3 vehicles.");
    expect(error.details).toEqual({
      metric: "vehicles",
      current: 1,
      limit: 1,
      upgrade_url: "/pricing",
    });

    const replay = await createVehicle(app, owner.token, first.payload);
    expect(replay.statusCode).toBe(201);
    await app.close();
  });

  it("archived vehicles do not count toward the cap", async () => {
    const { app } = await createTestApp();
    const owner = await signup(app, "lim-arch");

    const first = await createVehicle(app, owner.token);
    expect(first.statusCode).toBe(201);

    const archived = await app.inject({
      method: "POST",
      url: `/v1/vehicles/${first.payload.id}/archive`,
      headers: auth(owner.token),
    });
    expect(archived.statusCode).toBe(200);

    const second = await createVehicle(app, owner.token);
    expect(second.statusCode).toBe(201);
    await app.close();
  });

  it("archives a managed Free selection, syncs a writable replacement and revokes access", async () => {
    const { app, db } = await createTestApp();
    try {
      const owner = await signup(app, "managed-owner");
      const member = await signup(app, "managed-member");
      const { payload: old } = await createVehicle(app, owner.token);
      await db.update(users).set({ billingManaged: true, freeVehicleId: old.id }).where(eq(users.id, owner.id));
      await db.insert(vehicleShares).values({
        id: uuid(), vehicleId: old.id, userId: member.id, grantedBy: owner.id,
        accessLevel: "view", status: "active",
      });
      const notificationId = uuid();
      await db.insert(notificationFeed).values({
        id: notificationId, vehicleId: old.id, userId: owner.id, title: "Service due", body: "Private note",
      });

      const request = (url: string, method: "GET" | "POST" | "PATCH" = "GET", payload?: object) =>
        app.inject({ method, url: `/v1${url}`, headers: auth(owner.token), payload });
      const archive = await request(`/vehicles/${old.id}/archive`, "POST");
      expect(archive.statusCode).toBe(200);
      expect(archive.json()).toEqual({ id: old.id, archived: true, archived_at: expect.any(String) });
      expect((await request("/me/subscription")).json()).toMatchObject({ free_vehicle_id: null });

      const replacement = { ...vehiclePayload(), license_plate: old.license_plate };
      const push = await request("/sync/push", "POST", { operations: [
        { entity_type: "vehicle", entity_id: old.id, op: "archive",
          payload: { id: old.id }, client_ts: new Date().toISOString() },
        { entity_type: "vehicle", entity_id: replacement.id, op: "upsert",
          payload: replacement, client_ts: new Date().toISOString() },
      ] });
      expect(push.statusCode).toBe(200);
      expect(push.json().results.map((r: { status: string }) => r.status)).toEqual(["applied", "idempotent"]);
      expect((await request("/me/subscription")).json()).toMatchObject({ free_vehicle_id: replacement.id });
      expect((await request(`/vehicles/${replacement.id}`, "PATCH", { name: "Replacement" })).statusCode).toBe(200);
      expect((await request(`/vehicles/${old.id}`)).statusCode).toBe(404);
      expect((await request(`/vehicles/${old.id}/expenses`)).statusCode).toBe(404);
      expect((await request("/notifications")).json()).toEqual({ items: [] });
      expect((await request(`/notifications/${notificationId}`, "PATCH", { status: "read" })).statusCode).toBe(404);
      expect((await request("/vehicles?include_archived=true")).json().items).toEqual([
        expect.objectContaining({ id: replacement.id }),
      ]);
      expect((await request("/vehicles", "POST", old)).statusCode).toBe(409);
      expect((await request(`/vehicles/${old.id}/archive`, "POST")).json()).toEqual(archive.json());
      const [archived] = await db.select().from(vehicles).where(eq(vehicles.id, old.id));
      expect(archived).toMatchObject({
        name: "Archived vehicle", licensePlate: "", vin: null, make: old.make, model: old.model,
      });
      for (const token of [owner.token, member.token]) {
        const changes = await app.inject({ url: "/v1/sync/changes?cursor=", headers: auth(token) });
        const entries = changes.json().changes.filter((change: { entity_id: string, op: string }) =>
          change.entity_id === old.id && change.op !== "delete");
        expect(entries).toEqual([expect.objectContaining({ op: "archive", payload: archive.json() })]);
      }
      expect((await app.inject({ url: `/v1/vehicles/${old.id}`, headers: auth(member.token) })).statusCode).toBe(404);
    } finally {
      await app.close();
    }
  });

  it("lets a downgraded Free owner select among remaining vehicles after archive", async () => {
    const { app, db } = await createTestApp();
    try {
      const owner = await signup(app, "managed-downgrade");
      await setPlan(app, owner.id, "lite");
      const [first, second, third] = [
        await createVehicle(app, owner.token),
        await createVehicle(app, owner.token),
        await createVehicle(app, owner.token),
      ];
      await db.update(users).set({ billingManaged: true, plan: "free", freeVehicleId: first.payload.id })
        .where(eq(users.id, owner.id));
      const post = (url: string, payload?: object) =>
        app.inject({ method: "POST", url, headers: auth(owner.token), payload });
      expect((await post("/v1/me/free-vehicle", { vehicle_id: second.payload.id })).statusCode).toBe(409);
      expect((await post(`/v1/vehicles/${first.payload.id}/archive`)).statusCode).toBe(200);
      // Earlier versions could leave the archived selection behind.
      await db.update(users).set({ freeVehicleId: first.payload.id }).where(eq(users.id, owner.id));
      expect((await post("/v1/me/free-vehicle", { vehicle_id: second.payload.id })).statusCode).toBe(200);
      expect((await post(`/v1/vehicles/${third.payload.id}/archive`)).statusCode).toBe(200);
      expect((await app.inject({ url: "/v1/me/subscription", headers: auth(owner.token) })).json())
        .toMatchObject({ free_vehicle_id: second.payload.id });
    } finally {
      await app.close();
    }
  });

  it("lite: caps at 3 with an upgrade message toward Standard", async () => {
    const { app } = await createTestApp();
    const owner = await signup(app, "lim-lite");
    await setPlan(app, owner.id, "lite");

    for (let i = 0; i < 3; i++) {
      expect((await createVehicle(app, owner.token)).statusCode).toBe(201);
    }

    const blocked = await createVehicle(app, owner.token);
    expect(blocked.statusCode).toBe(403);
    const error = blocked.body.error as { code: string; message: string; details: Record<string, unknown> };
    expect(error.code).toBe("LIMIT_EXCEEDED");
    expect(error.message).toBe("Lite plan allows 3 vehicles. Upgrade to Standard for 10 vehicles.");
    expect(error.details).toMatchObject({ current: 3, limit: 3 });
    await app.close();
  });

  it("unlimited tier passes far past any numeric cap", async () => {
    const { app } = await createTestApp();
    const owner = await signup(app, "lim-fleet");
    await setPlan(app, owner.id, "fleet");

    for (let i = 0; i < 12; i++) {
      expect((await createVehicle(app, owner.token)).statusCode).toBe(201);
    }
    await app.close();
  });

  it("sync push surfaces LIMIT_EXCEEDED as a rejected operation", async () => {
    const { app } = await createTestApp();
    const owner = await signup(app, "lim-sync");

    expect((await createVehicle(app, owner.token)).statusCode).toBe(201);

    const push = await app.inject({
      method: "POST",
      url: "/v1/sync/push",
      headers: auth(owner.token),
      payload: {
        operations: [
          {
            entity_type: "vehicle",
            entity_id: uuid(),
            op: "upsert",
            payload: vehiclePayload(),
            client_ts: new Date().toISOString(),
          },
        ],
      },
    });
    expect(push.statusCode).toBe(200);
    const [result] = (push.json() as { results: Array<{ status: string; error?: { error?: { code?: string } } }> }).results;
    expect(result.status).toBe("rejected");
    expect(result.error?.error?.code).toBe("LIMIT_EXCEEDED");
    await app.close();
  });
});
