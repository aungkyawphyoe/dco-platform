import { currentRecord } from "../lib/record-ownership.js";
import { incomingCurrency } from '../lib/operational-currency.js';
import { activeFreeVehicleId, assertPersonalVehicleWritable } from "../lib/subscription-access.js";
import { effectiveSubscription } from "../lib/gifts.js";
import { and, asc, desc, eq, isNull } from "drizzle-orm";
import type { FastifyPluginAsync } from "fastify";
import { z } from "zod";
import type { Db } from "../db/client.js";
import { documents, expenses, mediaObjects, organizationVehicles, planItems, serviceRecords, users, vehicleShareInvitations, vehicleShares, vehicleWarranties, vehicles } from "../db/schema.js";
import { AppError } from "../lib/errors.js";
import { assertVehicleLimit } from "../lib/limits.js";
import { assertPersonalGarageAllowed } from "../lib/personal-garage.js";
import { dateOnly, num, recordChange, reqNum } from "../lib/dbx.js";
import { publicUser, publicVehicle } from "../lib/serialize.js";
import { requireOwner } from "./auth.js";
import { fanOutVehicleChange, getVehicleSharesDetail, getVehicleAccessLevel, requireVehicleAccess } from "./vehicle-shares.js";

const fuelEnum = z.enum(["petrol", "electric", "hybrid_plugin"]);

const vehicleWrite = z.object({
  id: z.string().uuid(),
  name: z.string().min(1),
  nickname: z.string().optional().nullable(),
  make: z.string().min(1),
  model: z.string().min(1),
  year: z.number().int(),
  license_plate: z.string().min(1).max(20),
  vin: z.string().length(17).optional().nullable(),
  color: z.string().optional().nullable(),
  fuel_type: fuelEnum,
  mileage: z.number().min(0),
  mileage_unit: z.enum(["mi", "km"]).optional(),
  purchase_date: z.string().optional().nullable(),
  purchase_price: z.number().optional().nullable(),
  photo_media_id: z.string().uuid().optional().nullable(),
});

const vehiclePatch = vehicleWrite.partial().omit({ id: true });

function yearOk(year: number): boolean {
  return year >= 1900 && year <= new Date().getFullYear() + 1;
}

export async function nextMaintenance(db: Db, vehicleId: string, mileage: number) {
    const items = await db.select().from(planItems).where(and(eq(planItems.vehicleId, vehicleId), eq(planItems.enabled, true), currentRecord(planItems)));
  let best: (typeof items)[number] | null = null;
  let bestScore = Number.POSITIVE_INFINITY;
  const today = new Date().toISOString().slice(0, 10);
  for (const item of items) {
    const dueMileage = num(item.nextDueMileage);
    const dueOn = dateOnly(item.nextDueOn);
    let score = Number.POSITIVE_INFINITY;
    if (dueMileage != null) score = Math.min(score, dueMileage - mileage);
    if (dueOn) {
      const days = (Date.parse(dueOn) - Date.parse(today)) / 86400000;
      score = Math.min(score, days);
    }
    if (score < bestScore) {
      bestScore = score;
      best = item;
    }
  }
  if (!best) return null;
  const dueMileage = num(best.nextDueMileage);
  const dueOn = dateOnly(best.nextDueOn);
  const overdue = (dueMileage != null && dueMileage <= mileage) || (dueOn != null && dueOn <= today);
  return {
    plan_item_id: best.id,
    name: best.name,
    due_mileage: dueMileage,
    due_on: dueOn,
    overdue,
  };
}

export async function getOwnedVehicle(db: Db, userId: string, vehicleId: string, includeArchived = false) {
  const [row] = await db.select().from(vehicles).where(eq(vehicles.id, vehicleId)).limit(1);
  if (!row || row.userId !== userId) throw new AppError(404, "not_found", "Vehicle not found");
  const [organizationLink] = await db.select().from(organizationVehicles).where(eq(organizationVehicles.vehicleId, vehicleId)).limit(1);
  if (organizationLink) throw new AppError(404, "not_found", "Vehicle is managed in Fleet mode");
  if (!includeArchived && row.archived) throw new AppError(404, "not_found", "Vehicle not found");
  await assertPersonalVehicleWritable(db, vehicleId);
  return row;
}

export async function getAccessibleVehicle(
  db: Db,
  userId: string,
  vehicleId: string,
  requiredPermission: "full" | "drive_only",
  includeArchived = false,
) {
  const [row] = await db.select().from(vehicles).where(eq(vehicles.id, vehicleId)).limit(1);
  if (!row || row.archived) throw new AppError(404, "not_found", "Vehicle not found");
  const [organizationLink] = await db.select().from(organizationVehicles).where(eq(organizationVehicles.vehicleId, vehicleId)).limit(1);
  if (organizationLink) throw new AppError(404, "not_found", "Vehicle is managed in Fleet mode");
  const requiredLevel = requiredPermission === "full" ? "add_edit_own" : "view";
  await requireVehicleAccess(db, userId, vehicleId, requiredLevel);
  return row;
}

async function assertPlateVin(db: Db, userId: string, plate: string, vin: string | null | undefined, exceptId?: string) {
  const all = await db.select().from(vehicles).where(eq(vehicles.userId, userId));
  const plateTaken = all.find(
    (v) => !v.archived && v.licensePlate.toLowerCase() === plate.toLowerCase() && v.id !== exceptId,
  );
  if (plateTaken) throw new AppError(409, "plate_taken", "License plate already used on this account");
  if (vin) {
    const vinRows = await db.select().from(vehicles);
    const vinTaken = vinRows.find((v) => !v.archived && v.vin && v.vin === vin && v.id !== exceptId);
    if (vinTaken) throw new AppError(409, "vin_taken", "VIN already belongs to another vehicle");
  }
}

export const vehiclesPlugin: FastifyPluginAsync = async (app) => {
  // Confirmed Access Decision 22: a driver identity never has personal data.
  // Gate the whole personal-garage vehicles surface for org_driver/active-driver
  // users; the client Garage tab reads through org/driver endpoints instead.
  app.addHook("preHandler", async (request) => {
    if (request.authUser?.sub) await assertPersonalGarageAllowed(app.db, request.authUser.sub);
  });

  app.get("/vehicles", async (request) => {
    requireOwner(request);
    const userId = request.authUser!.sub;
    const rows = await app.db.select().from(vehicles).where(eq(vehicles.userId, userId));
    const organizationRows = await app.db.select({ vehicleId: organizationVehicles.vehicleId }).from(organizationVehicles);
    const organizationVehicleIds = new Set(organizationRows.map((row) => row.vehicleId));
    const filtered = rows.filter((vehicle) => !organizationVehicleIds.has(vehicle.id) && !vehicle.archived);
    const items = [];
    for (const row of filtered) {
      items.push(publicVehicle(row, await nextMaintenance(app.db, row.id, reqNum(row.mileage))));
    }
    return { items };
  });

  app.post("/vehicles", async (request, reply) => app.db.transaction(async (tx) => {
    requireOwner(request);
    const body = vehicleWrite.parse(request.body);
    if (!yearOk(body.year)) throw new AppError(422, "invalid_year", "Year must be 1900 through next year");
    const userId = request.authUser!.sub;
    const [user] = await tx.select().from(users).where(eq(users.id, userId)).for("update");
    if (!user) throw new AppError(401, "unauthorized", "Unknown user");
    const [existing] = await tx.select().from(vehicles).where(eq(vehicles.id, body.id)).limit(1);
    if (existing) {
      if (existing.archived && existing.userId === userId) {
        throw new AppError(409, "vehicle_archived", "This vehicle has been archived");
      }
      if (existing.userId !== userId) throw new AppError(409, "id_conflict", "Vehicle id already exists");
      return reply.code(201).send(publicVehicle(existing, await nextMaintenance(tx, existing.id, reqNum(existing.mileage))));
    }
    // Plate/vin conflicts are request-validity errors (409) independent of
    // tier — report them before the plan capacity check (403).
    await assertPlateVin(tx, userId, body.license_plate, body.vin ?? null);
    const subscription = await effectiveSubscription(tx, userId);
    await assertVehicleLimit(tx, userId, subscription.plan);
    const purchaseCurrency = body.purchase_price != null ? await incomingCurrency(tx,request.body,[body.purchase_price]) : "MMK";
    const [row] = await tx
      .insert(vehicles)
      .values({
        id: body.id,
        userId,
        name: body.name,
        nickname: body.nickname ?? null,
        make: body.make,
        model: body.model,
        year: body.year,
        licensePlate: body.license_plate,
        vin: body.vin ?? null,
        color: body.color ?? null,
        fuelType: body.fuel_type,
        mileage: String(body.mileage),
        mileageUnit: body.mileage_unit ?? "mi",
        purchaseDate: body.purchase_date ?? null,
        purchaseCurrency,
        purchasePrice: body.purchase_price != null ? String(body.purchase_price) : null,
        photoMediaId: body.photo_media_id ?? null,
      })
      .returning();
    if (!user.activeVehicleId) {
      await tx.update(users).set({ activeVehicleId: row.id }).where(eq(users.id, userId));
    }
    if (subscription.plan === "free" && user.billingManaged) {
      const selection = await activeFreeVehicleId(tx, userId, user.freeVehicleId);
      const owned = selection ? [] : await tx.select({ id: vehicles.id }).from(vehicles)
        .where(and(eq(vehicles.userId, userId), eq(vehicles.archived, false))).limit(2);
      if (owned.length === 1 && owned[0].id === row.id) {
        await tx.update(users).set({ freeVehicleId: row.id }).where(eq(users.id, userId));
      }
    }
    const payload = publicVehicle(row, null);
    await recordChange(tx, { userId, entityType: "vehicle", entityId: row.id, op: "upsert", payload });
    return reply.code(201).send(payload);
  }));

  app.get("/vehicles/:vehicleId", async (request) => {
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    const row = await getAccessibleVehicle(app.db, request.authUser!.sub, vehicleId, "drive_only");
    return publicVehicle(row, await nextMaintenance(app.db, row.id, reqNum(row.mileage)));
  });

  app.patch("/vehicles/:vehicleId", async (request) => app.db.transaction(async (tx) => {
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    const body = vehiclePatch.parse(request.body ?? {});
    await tx.select({ id: users.id }).from(users).where(eq(users.id, request.authUser!.sub)).for("update");
    await tx.select({ id: vehicles.id }).from(vehicles).where(eq(vehicles.id, vehicleId)).for("update");
    const row = await getOwnedVehicle(tx, request.authUser!.sub, vehicleId);
    const raw = request.body as {purchase_currency?:string;currency?:string};
    const purchaseCurrency = body.purchase_price != null || raw.purchase_currency !== undefined || raw.currency !== undefined
      ? await incomingCurrency(tx,request.body,[body.purchase_price],row.purchasePrice != null ? {currency:row.purchaseCurrency,amounts:[row.purchasePrice]} : undefined)
      : row.purchaseCurrency;
    if (body.year !== undefined && !yearOk(body.year)) {
      throw new AppError(422, "invalid_year", "Year must be 1900 through next year");
    }
    if (body.mileage !== undefined && body.mileage < reqNum(row.mileage)) {
      throw new AppError(409, "mileage_decrease", "Mileage cannot decrease");
    }
    if (body.license_plate || body.vin !== undefined) {
      await assertPlateVin(
        tx,
        request.authUser!.sub,
        body.license_plate ?? row.licensePlate,
        body.vin === undefined ? row.vin : body.vin,
        row.id,
      );
    }
    const [updated] = await tx
      .update(vehicles)
      .set({
        purchaseCurrency,
        ...(body.name !== undefined ? { name: body.name } : {}),
        ...(body.nickname !== undefined ? { nickname: body.nickname } : {}),
        ...(body.make !== undefined ? { make: body.make } : {}),
        ...(body.model !== undefined ? { model: body.model } : {}),
        ...(body.year !== undefined ? { year: body.year } : {}),
        ...(body.license_plate !== undefined ? { licensePlate: body.license_plate } : {}),
        ...(body.vin !== undefined ? { vin: body.vin } : {}),
        ...(body.color !== undefined ? { color: body.color } : {}),
        ...(body.fuel_type !== undefined ? { fuelType: body.fuel_type } : {}),
        ...(body.mileage !== undefined ? { mileage: String(body.mileage) } : {}),
        ...(body.mileage_unit !== undefined ? { mileageUnit: body.mileage_unit } : {}),
        ...(body.purchase_date !== undefined ? { purchaseDate: body.purchase_date } : {}),
        ...(body.purchase_price !== undefined
          ? { purchasePrice: body.purchase_price != null ? String(body.purchase_price) : null }
          : {}),
        ...(body.photo_media_id !== undefined ? { photoMediaId: body.photo_media_id } : {}),
        updatedAt: new Date(),
      })
      .where(eq(vehicles.id, vehicleId))
      .returning();
    const payload = publicVehicle(updated, await nextMaintenance(tx, updated.id, reqNum(updated.mileage)));
    await fanOutVehicleChange(tx, {
      vehicleId: updated.id,
      entityType: "vehicle",
      entityId: updated.id,
      op: "upsert",
      payload,
    });
    return payload;
  }));

  app.post("/vehicles/:vehicleId/archive", async (request) => app.db.transaction(async (tx) => {
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    const userId = request.authUser!.sub;
    const [user] = await tx.select().from(users).where(eq(users.id, userId)).for("update");
    const [row] = await tx.select().from(vehicles).where(and(eq(vehicles.id, vehicleId), eq(vehicles.userId, userId))).for("update");
    const [organizationLink] = await tx.select({ id: organizationVehicles.id }).from(organizationVehicles)
      .where(eq(organizationVehicles.vehicleId, vehicleId)).limit(1);
    if (!user || !row || organizationLink) throw new AppError(404, "not_found", "Vehicle not found");

    const archivedAt = row.archivedAt ?? new Date();
    const payload = { id: vehicleId, archived: true, archived_at: archivedAt.toISOString() };
    if (!row.archived) {
      if (row.photoMediaId) {
        await tx.update(mediaObjects).set({ vehicleId }).where(and(
          eq(mediaObjects.id, row.photoMediaId), eq(mediaObjects.userId, userId), isNull(mediaObjects.vehicleId),
        ));
      }
      await tx.update(vehicles).set({
        archived: true, archivedAt, updatedAt: archivedAt, name: "Archived vehicle",
        nickname: null, licensePlate: "", vin: null, color: null, mileage: "0",
        purchaseDate: null, purchasePrice: null, photoMediaId: null,
      }).where(eq(vehicles.id, vehicleId));
      await fanOutVehicleChange(tx, { vehicleId, entityType: "vehicle", entityId: vehicleId, op: "archive", payload });
      await tx.delete(vehicleShares).where(eq(vehicleShares.vehicleId, vehicleId));
      await tx.delete(vehicleShareInvitations).where(eq(vehicleShareInvitations.vehicleId, vehicleId));
    }
    if (user.activeVehicleId === vehicleId || user.freeVehicleId === vehicleId) {
      const [next] = user.activeVehicleId === vehicleId
        ? await tx.select({ id: vehicles.id }).from(vehicles)
          .where(and(eq(vehicles.userId, userId), eq(vehicles.archived, false)))
          .orderBy(desc(vehicles.updatedAt), asc(vehicles.id)).limit(1)
        : [];
      await tx.update(users).set({
        ...(user.activeVehicleId === vehicleId ? { activeVehicleId: next?.id ?? null } : {}),
        ...(user.freeVehicleId === vehicleId ? { freeVehicleId: null } : {}),
      }).where(eq(users.id, userId));
    }
    return payload;
  }));

  app.post("/vehicles/:vehicleId/activate", async (request) => app.db.transaction(async (tx) => {
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    const userId = request.authUser!.sub;
    await tx.select({ id: users.id }).from(users).where(eq(users.id, userId)).for("update");
    const [vehicle] = await tx.select().from(vehicles).where(eq(vehicles.id, vehicleId)).limit(1);
    const allowed =
      vehicle &&
      !vehicle.archived &&
      (vehicle.userId === userId || (await getVehicleAccessLevel(tx, userId, vehicleId)) !== null);
    if (!allowed) throw new AppError(404, "not_found", "Vehicle not found");
    const [updated] = await tx
      .update(users)
      .set({ activeVehicleId: vehicleId })
      .where(eq(users.id, userId))
      .returning();
    return publicUser(updated);
  }));

  app.get("/vehicles/:vehicleId/dashboard", async (request) => {
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    const row = await getAccessibleVehicle(app.db, request.authUser!.sub, vehicleId, "drive_only");
    const [displayOwner] = await app.db.select({currency:users.currency}).from(users).where(eq(users.id,row.allowMemberCurrency ? request.authUser!.sub : row.userId));
    const expenseRows = await app.db.select().from(expenses).where(and(eq(expenses.vehicleId, vehicleId), currentRecord(expenses)));
    const now = new Date();
    const monthPrefix = `${now.getUTCFullYear()}-${String(now.getUTCMonth() + 1).padStart(2, "0")}`;
    const total = expenseRows.reduce((s, e) => s + reqNum(e.amount), 0);
    const thisMonth = expenseRows
      .filter((e) => dateOnly(e.incurredOn)?.startsWith(monthPrefix))
      .reduce((s, e) => s + reqNum(e.amount), 0);
    const svc = await app.db
      .select()
      .from(serviceRecords)
      .where(and(eq(serviceRecords.vehicleId, vehicleId), currentRecord(serviceRecords)))
      .orderBy(desc(serviceRecords.servicedOn));
    const docs = await app.db.select().from(documents).where(and(eq(documents.vehicleId, vehicleId), currentRecord(documents)));
    return {
      vehicle: publicVehicle(row, await nextMaintenance(app.db, row.id, reqNum(row.mileage))),
      ownership: {
        total_spent: total,
        this_month_spent: thisMonth,
        currency: (row.allowMemberCurrency ? null : row.baseCurrency) ?? displayOwner.currency,
        services_count: svc.length,
        documents_count: docs.length,
      },
      recent_services: svc.slice(0, 3).map((s) => ({
        id: s.id,
        serviced_on: dateOnly(s.servicedOn),
        title: s.workshopName || "Service",
        total_cost: reqNum(s.totalCost),
        currency: s.currency,
      })),
      next_maintenance: await nextMaintenance(app.db, row.id, reqNum(row.mileage)),
    };
  });

  // Vehicle detail with shares, documents, shared users
  app.get("/vehicles/:vehicleId/detail", async (request) => {
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    const detail = await getVehicleSharesDetail(app.db, vehicleId, request.authUser!.sub);
    if (!detail) throw new AppError(403, "no_vehicle_access", "No access to this vehicle");
    return detail;
  });

  app.get("/vehicles/:vehicleId/warranty", async (request) => {
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    const vehicle = await getAccessibleVehicle(app.db, request.authUser!.sub, vehicleId, "drive_only");
    const [warranty] = await app.db.select().from(vehicleWarranties).where(eq(vehicleWarranties.vehicleId, vehicleId)).limit(1);
    if (!warranty) throw new AppError(404, "warranty_not_found", "Vehicle has no warranty record");
    const expiredByDate = (dateOnly(warranty.warrantyEndDate) ?? "9999-12-31") < new Date().toISOString().slice(0, 10);
    const expiredByMileage = reqNum(vehicle.mileage) > warranty.warrantyEndMileage;
    const status = warranty.status === "active" && (expiredByDate || expiredByMileage) ? "expired" : warranty.status;
    return {
      id: warranty.id,
      vehicle_id: warranty.vehicleId,
      template_id: warranty.templateId,
      sale_date: dateOnly(warranty.saleDate),
      sale_mileage_km: warranty.saleMileageKm,
      warranty_end_date: dateOnly(warranty.warrantyEndDate),
      warranty_end_mileage: warranty.warrantyEndMileage,
      status,
      expired_by: status === "expired" ? (expiredByDate ? "time" : "mileage") : null,
      terms: warranty.termsSnapshot,
    };
  });
};
