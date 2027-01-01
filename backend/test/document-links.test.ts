import { afterEach, describe, expect, it } from "vitest";
import { eq } from "drizzle-orm";
import { createTestApp, uuid } from "./helpers.js";
import { documents, documentLinks, expenses, serviceRecords, vehicles, organizations, organizationMembers, organizationVehicles, driverAssignments } from "../src/db/schema.js";
import { storeWithQuota, storageUsage } from "../src/lib/storage.js";

const opened: Awaited<ReturnType<typeof createTestApp>>[] = [];
afterEach(async () => { for (const ctx of opened.splice(0)) { await ctx.app.close(); await ctx.client.close(); } });

async function setup() {
  const ctx = await createTestApp(); opened.push(ctx);
  const signed = await ctx.app.inject({ method: "POST", url: "/v1/auth/signup", payload: { email: `${uuid()}@test.local`, password: "password1" } });
  const userId = signed.json().user.id as string;
  const headers = { authorization: `Bearer ${signed.json().access_token}` };
  const ids = [uuid(), uuid()];
  for (const id of ids) await ctx.db.insert(vehicles).values({ id, userId, name: "Car", make: "Toyota", model: "Corolla", year: 2020, licensePlate: uuid(), fuelType: "petrol", mileage: "0" });
  const services = [uuid(), uuid(), uuid()];
  for (let i = 0; i < services.length; i++) await ctx.db.insert(serviceRecords).values({ id: services[i], vehicleId: ids[i === 2 ? 1 : 0], createdBy: userId, servicedOn: "2026-10-20", odometer: "100", totalCost: "20" });
  return { ...ctx, userId, headers, vehicleId: ids[0], otherVehicleId: ids[1], services };
}

describe("reusable document attachments", () => {
  it("links one file to multiple logs, unlinks without deleting bytes, and preserves documents when a log is deleted", async () => {
    const { app, db, userId, headers, vehicleId, services } = await setup();
    const media = await storeWithQuota(db, app.media, { id: uuid(), owner: { userId }, vehicleId, purpose: "document", bytes: Buffer.from("%PDF-1.7"), contentType: "application/pdf" });
    const id = uuid();
    const created = await app.inject({ method: "POST", url: `/v1/vehicles/${vehicleId}/documents`, headers,
      payload: { id, name: "Invoice", category: "invoice", media_id: media.id, links: services.slice(0, 2).map(record_id => ({ kind: "service_record", record_id })) } });
    expect(created.statusCode, created.body).toBe(201);
    expect(created.json().links).toHaveLength(2);
    expect((await storageUsage(db, { userId })).used_bytes).toBe(8);
    const unlinked = await app.inject({ method: "PATCH", url: `/v1/documents/${id}`, headers,
      payload: { links: [{ kind: "service_record", record_id: services[1] }] } });
    expect(unlinked.statusCode, unlinked.body).toBe(200);
    expect(unlinked.json().links).toHaveLength(1);
    expect((await storageUsage(db, { userId })).used_bytes).toBe(8);
    await db.delete(serviceRecords).where(eq(serviceRecords.id, services[1]));
    const read = await app.inject({ method: "GET", url: `/v1/documents/${id}`, headers });
    expect(read.json().links).toEqual([]);
    expect(read.json().media_id).toBe(media.id);
    expect((await storageUsage(db, { userId })).used_bytes).toBe(8);
  });

  it("releases replaced files on storage refresh only after the last reference is gone", async () => {
    const { app, db, userId, headers, vehicleId, services } = await setup();
    const upload = () => storeWithQuota(db, app.media, { id: uuid(), owner: { userId }, vehicleId,
      purpose: "document", bytes: Buffer.from("%PDF-1.7"), contentType: "application/pdf" });
    const original = await upload();
    const replacement = await upload();
    const linked = await upload();
    const id = uuid();
    const created = await app.inject({ method: "POST", url: `/v1/vehicles/${vehicleId}/documents`, headers,
      payload: { id, name: "Insurance", category: "insurance", media_id: original.id,
        links: [{ kind: "service_record", record_id: services[0] }] } });
    expect(created.statusCode).toBe(201);
    const replace = async (media_id: string) => {
      const result = await app.inject({ method: "PATCH", url: `/v1/documents/${id}`, headers,
        payload: { media_id, expires_on: "2029-01-01" } });
      expect(result.statusCode).toBe(200);
      expect(result.json().links).toHaveLength(1);
      const storage = await app.inject({ method: "GET", url: "/v1/users/me/storage", headers });
      expect(storage.statusCode).toBe(200);
      return storage.json().used_bytes;
    };
    expect(await replace(replacement.id)).toBe(16);
    await db.update(serviceRecords).set({ receiptMediaId: replacement.id }).where(eq(serviceRecords.id, services[1]));
    expect(await replace(linked.id)).toBe(16);
  });

  it("rejects cross-vehicle links atomically and removes links on explicit document deletion", async () => {
    const { app, db, headers, vehicleId, services } = await setup();
    const id = uuid();
    const bad = await app.inject({ method: "POST", url: `/v1/vehicles/${vehicleId}/documents`, headers,
      payload: { id, name: "Bad link", category: "invoice", links: [{ kind: "service_record", record_id: services[2] }] } });
    expect(bad.statusCode).toBe(422);
    expect(await db.select().from(documents).where(eq(documents.id, id))).toHaveLength(0);
    const created = await app.inject({ method: "POST", url: `/v1/vehicles/${vehicleId}/documents`, headers,
      payload: { id, name: "Invoice", category: "invoice", links: [{ kind: "service_record", record_id: services[0] }] } });
    expect(created.statusCode).toBe(201);
    expect((await app.inject({ method: "DELETE", url: `/v1/documents/${id}`, headers })).statusCode).toBe(204);
    expect(await db.select().from(documentLinks).where(eq(documentLinks.documentId, id))).toHaveLength(0);
    expect(await db.select().from(serviceRecords).where(eq(serviceRecords.id, services[0]))).toHaveLength(1);
  });

  it("keeps one PDF per independent expense through sync, retries, and deletion", async () => {
    const { app, db, headers, userId, vehicleId } = await setup();
    const expenseId = uuid(), id = uuid();
    const media = await storeWithQuota(db, app.media, { id: uuid(), owner: { userId }, vehicleId,
      purpose: "document", bytes: Buffer.from("%PDF-1.7"), contentType: "application/pdf" });
    const link = { kind: "expense", record_id: expenseId };
    const operation = (entity_type: string, entity_id: string, payload: object) => ({
      entity_type, entity_id, op: "upsert", payload: { ...payload, vehicle_id: vehicleId }, client_ts: new Date().toISOString(),
    });
    const doc = operation("document", id, { name: "Parking", category: "receipt", media_id: media.id, links: [link] });
    const expense = operation("expense", expenseId, { category: "parking", amount: 500, incurred_on: "2026-10-20" });
    const push = await app.inject({ method: "POST", url: "/v1/sync/push", headers, payload: { operations: [expense, doc, doc] } });
    expect(push.json().results, push.body).toMatchObject([{ status: "idempotent" }, { status: "idempotent" }, { status: "applied" }]);
    const read = await app.inject({ url: `/v1/documents/${id}`, headers });
    expect(read.json().links).toEqual([link]);
    expect((await storageUsage(db, { userId })).used_bytes).toBe(8);
    const olderEdit = await app.inject({ method: "PATCH", url: `/v1/documents/${id}`, headers, payload: { name: "Parking receipt" } });
    expect(olderEdit.json().links).toEqual([link]);
    const duplicate = await app.inject({ method: "POST", url: `/v1/vehicles/${vehicleId}/documents`, headers,
      payload: { id: uuid(), name: "Duplicate", category: "receipt", links: [link] } });
    expect(duplicate.statusCode, duplicate.body).toBe(409);
    const legacy = await app.inject({ method: "PATCH", url: `/v1/expenses/${expenseId}`, headers, payload: { receipt_media_id: media.id } });
    expect(legacy.statusCode, legacy.body).toBe(409);
    expect((await app.inject({ method: "DELETE", url: `/v1/expenses/${expenseId}`, headers })).statusCode).toBe(204);
    const changes = await app.inject({ url: "/v1/sync/changes?cursor=", headers });
    expect(changes.json().changes.filter((c: { entity_id: string }) => c.entity_id === id).at(-1).payload)
      .toMatchObject({ links: [], media_id: media.id });
    expect((await storageUsage(db, { userId })).used_bytes).toBe(8);
  });

  it("rejects other vehicles, derived expenses and legacy photos, and leaves totals on deletion", async () => {
    const { app, db, headers, userId, vehicleId, otherVehicleId, services } = await setup();
    const add = async (id: string, vehicle: string, receiptMediaId?: string) => {
      await db.insert(expenses).values({ id, vehicleId: vehicle, createdBy: userId, category: "parking", amount: "500", incurredOn: "2026-10-20", receiptMediaId });
      return id;
    };
    const id = uuid();
    const attach = (record_id: string) => app.inject({ method: "POST", url: `/v1/vehicles/${vehicleId}/documents`, headers,
      payload: { id, name: "Receipt", category: "receipt", links: [{ kind: "expense", record_id }] } });
    expect((await attach(await add(uuid(), otherVehicleId))).statusCode).toBe(422);
    expect((await attach(await add(services[0], vehicleId))).json().error.code).toBe("derived_expense");
    expect((await attach(await add(uuid(), vehicleId, uuid()))).json().error.code).toBe("receipt_exists");
    const expenseId = await add(uuid(), vehicleId);
    const created = await attach(expenseId);
    expect(created.statusCode, created.body).toBe(201);
    const media = await storeWithQuota(db, app.media, { id: uuid(), owner: { userId }, vehicleId,
      purpose: "document", bytes: Buffer.from("%PDF-1.7"), contentType: "application/pdf" });
    const upload = await app.inject({ method: "PATCH", url: `/v1/documents/${id}`, headers, payload: { media_id: media.id } });
    expect(upload.json().links).toEqual([{ kind: "expense", record_id: expenseId }]);
    expect((await storageUsage(db, { userId })).used_bytes).toBe(8);
    expect((await app.inject({ method: "DELETE", url: `/v1/documents/${id}`, headers })).statusCode).toBe(204);
    const [record] = await db.select().from(expenses).where(eq(expenses.id, expenseId));
    expect(Number(record.amount)).toBe(500);
    expect((await app.inject({ method: "DELETE", url: `/v1/documents/${id}`, headers })).statusCode).toBe(204);
    expect((await storageUsage(db, { userId })).used_bytes).toBe(0);
    expect(await db.select().from(documentLinks).where(eq(documentLinks.expenseId, expenseId))).toHaveLength(0);
  });

  it("syncs assigned drivers' own receipts and rejects links to another author's expense", async () => {
    const { app, db, headers, userId, vehicleId } = await setup();
    const admin = await app.inject({ method: "POST", url: "/v1/auth/signup", payload: { email: `${uuid()}@test.local`, password: "password1" } });
    const adminId = admin.json().user.id, orgId = uuid();
    await db.insert(organizations).values({ id: orgId, name: "Fleet", type: "commercial", status: "active", billingMigrated: false, adminUserId: adminId, createdBy: adminId });
    await db.insert(organizationMembers).values([{ id: uuid(), orgId, userId: adminId, role: "org_admin" }, { id: uuid(), orgId, userId, role: "org_driver" }]);
    await db.insert(organizationVehicles).values({ id: uuid(), orgId, vehicleId, lifecycleTemplate: "commercial", status: "available", addedBy: adminId });
    await db.insert(driverAssignments).values({ id: uuid(), orgId, vehicleId, driverId: userId, assignedBy: adminId });
    const [own, other] = await db.insert(expenses).values([userId, adminId].map(createdBy => ({ id: uuid(), vehicleId, createdBy, category: "parking" as const, amount: "500", incurredOn: "2026-10-20" }))).returning();
    const operation = (record_id: string) => ({
      operation_id: uuid(), entity_id: uuid(), entity_type: "document", vehicle_id: vehicleId, op: "upsert", expected_revision: null,
      payload: { name: "Parking", category: "receipt", links: [{ kind: "expense", record_id }] }, client_ts: new Date().toISOString(),
    });
    const url = `/v1/organizations/${orgId}/sync`;
    const good = operation(own.id), bad = operation(other.id);
    const result = await app.inject({ method: "POST", url: url + "/push", headers, payload: { operations: [good, bad] } });
    expect(result.json().results, result.body).toMatchObject([{ status: "applied" }, { status: "rejected" }]);
    const pull = await app.inject({ url: url + "/changes", headers });
    expect(pull.json().changes).toContainEqual(expect.objectContaining({ entity_id: good.entity_id, payload: expect.objectContaining({ links: good.payload.links }) }));
    expect(await db.select().from(documents).where(eq(documents.id, bad.entity_id))).toHaveLength(0);
  });
});
