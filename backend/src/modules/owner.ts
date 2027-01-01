import { amendTrip, completeTrip } from "../lib/trips.js";
import { currentRecord } from "../lib/record-ownership.js";
import { saveReminderBaseline, recalculateReminders } from "../lib/reminder-schedule.js";
import { incomingCurrency } from '../lib/operational-currency.js';
import { createHash } from "node:crypto";
import { AsyncLocalStorage } from "node:async_hooks";
import { and, asc, desc, eq, isNull, or, sql } from "drizzle-orm";
import type { FastifyPluginAsync, FastifyRequest } from "fastify";
import { z } from "zod";
import type { Db } from "../db/client.js";
import {
  documents,
  documentLinks,
  changeLog,
  auditEvents,
  driverAssignments,
  organizationVehicles,
  organizationOperations,
  organizationReviews,
  expenseParts,
  expenses,
  fuelLogs,
  fuelTypes,
  maintenanceCatalog,
  mediaObjects,
  mediaCleanup,
  notificationFeed,
  parts,
  planItems,
  serviceRecordItems,
  serviceRecordParts,
  serviceRecords,
  vehicles,
} from "../db/schema.js";
import { assertDocumentMedia, deleteUnreferencedMedia } from "../lib/storage.js";
import { newId } from "../lib/crypto.js";
import { dueFrom, RETIRED_MILEAGE_CATALOG_KEY } from "../lib/catalog.js";
import { dateOnly, num, recordChange, reqNum } from "../lib/dbx.js";
import { AppError } from "../lib/errors.js";
import { assertPersonalGarageAllowed } from "../lib/personal-garage.js";
import {
  loadService,
  publicDoc,
  publicDocumentLink,
  publicExpense,
  publicFuelLog,
  publicPart,
  publicPlan,
} from "../lib/serialize-records.js";
import { requireOwner as requirePersonalOwner, requireFleetClient, requireFleetPortal } from "./auth.js";
import { getOrganizationAccess, assertPasswordChangeClear } from "./fleet.js";
import { getVehicleAccessLevel as personalAccessLevel, getVehicleChangeAudience, fanOutVehicleChange } from "./vehicle-shares.js";
import { getAccessibleVehicle as personalAccessibleVehicle, getOwnedVehicle as personalOwnedVehicle } from "./vehicles.js";

const uuid = z.string().uuid();

function validateBatteryRange(before?: number | null, after?: number | null) {
  if (before != null && (after == null || before > after)) {
    throw new AppError(422, "validation", "Battery level after charging must be at least the level before charging");
  }
}

function canonical(value: unknown): string {
  if (Array.isArray(value)) return `[${value.map(canonical).join(",")}]`;
  if (value && typeof value === "object") return `{${Object.entries(value).sort(([a], [b]) => a.localeCompare(b)).map(([key, child]) => `${JSON.stringify(key)}:${canonical(child)}`).join(",")}}`;
  return JSON.stringify(value) ?? "null";
}

export const ownerPlugin = createRecordPlugin(false);
export const organizationRecordsPlugin = createRecordPlugin(true);

/** Same record schemas and operations, with explicit organization access policy. */
function createRecordPlugin(organizationScoped: boolean): FastifyPluginAsync {
return async (app) => {
  const transaction = new AsyncLocalStorage<Db>();
  const reviewAuthor = new AsyncLocalStorage<string>();
  const requestedOrganization = new AsyncLocalStorage<string>();
  const requireOwner = organizationScoped ? requireFleetClient : requirePersonalOwner;

  async function getVehicleAccessLevel(db: Db, userId: string, vehicleId: string): Promise<"owner" | "view" | "add_edit_own" | null> {
    if (!organizationScoped) return personalAccessLevel(db, userId, vehicleId);
    const [link] = await db.select().from(organizationVehicles).where(eq(organizationVehicles.vehicleId, vehicleId));
    if (!link || (requestedOrganization.getStore() && link.orgId !== requestedOrganization.getStore())) return null;
    const { membership } = await getOrganizationAccess(db, userId, link.orgId, ["org_admin", "org_driver"]);
    if (membership.role === "org_admin") return "owner";
    const [assignment] = await db.select().from(driverAssignments).where(and(
      eq(driverAssignments.orgId, link.orgId), eq(driverAssignments.vehicleId, vehicleId),
      eq(driverAssignments.driverId, userId), eq(driverAssignments.status, "active"),
    ));
    return assignment ? "add_edit_own" : null;
  }

  async function getAccessibleVehicle(db: Db, userId: string, vehicleId: string, permission: "full" | "drive_only", includeArchived = false) {
    if (!organizationScoped) return personalAccessibleVehicle(db, userId, vehicleId, permission, includeArchived);
    const access = await getVehicleAccessLevel(db, userId, vehicleId);
    if (!access || (permission === "full" && access === "view")) throw new AppError(403, "not_assigned_to_vehicle", "Vehicle access is required");
    const [vehicle] = await db.select().from(vehicles).where(eq(vehicles.id, vehicleId));
    if (!vehicle || (!includeArchived && vehicle.archived)) throw new AppError(404, "not_found", "Vehicle not found");
    return vehicle;
  }

  async function getOwnedVehicle(db: Db, userId: string, vehicleId: string) {
    if (!organizationScoped) return personalOwnedVehicle(db, userId, vehicleId);
    if (await getVehicleAccessLevel(db, userId, vehicleId) !== "owner") throw new AppError(403, "plan_managed_by_admin", "Fleet Admin manages maintenance plans");
    return getAccessibleVehicle(db, userId, vehicleId, "full");
  }

/**
 * Fuel logs are vehicle-scoped and may be created by any user holding access to
 * the vehicle, so by-id reads must not be gated on `fuel_logs.user_id` — the
 * vehicle owner has to be able to open logs a shared user created.
 *
 * `read` needs any access level. `write` follows the sharing matrix: the owner
 * may edit any log on their vehicle, an `add_edit_own` sharee only logs they
 * created, and a `view` sharee never writes at all.
 */
async function loadFuelLogFor(db: Db, callerId: string, fuelLogId: string, mode: "read" | "write") {
  const [row] = await db.select().from(fuelLogs).where(and(eq(fuelLogs.id, fuelLogId), currentRecord(fuelLogs))).limit(1);
  if (!row) throw new AppError(404, "not_found", "Fuel log not found");
  const access = await getVehicleAccessLevel(db, callerId, row.vehicleId);
  if (!access) throw new AppError(404, "not_found", "Fuel log not found");
  if (mode === "write" && access === "view") {
    throw new AppError(403, "insufficient_permission", "Full access required");
  }
  if (mode === "write" && access === "add_edit_own" && row.userId !== callerId) {
    throw new AppError(403, "insufficient_permission", "Can only edit own fuel logs");
  }
  if (organizationScoped && mode === "write" && access !== "owner" && row.adminCorrectedBy) {
    throw new AppError(409, "admin_corrected", "Updated by Fleet Admin; submit a correction for review");
  }
  return row;
}

/**
 * Load a plan item with permission check.
 * Read: any access level (view or add_edit_own)
 * Write: only owner (plan items are owner-managed)
 */
async function loadPlanItemFor(db: Db, callerId: string, planItemId: string, mode: "read" | "write") {
  const [row] = await db.select().from(planItems).where(and(eq(planItems.id, planItemId), currentRecord(planItems))).limit(1);
  if (!row) throw new AppError(404, "not_found", "Plan item not found");
  const access = await getVehicleAccessLevel(db, callerId, row.vehicleId);
  if (!access) throw new AppError(404, "not_found", "Plan item not found");
  if (mode === "write" && access !== "owner") {
    throw new AppError(403, "insufficient_permission", "Owner access required for plan items");
  }
  return row;
}

/**
 * Load a service record with permission check.
 * Read: any access level (view or add_edit_own)
 * Write: owner or author (for add_edit_own users, only their own records)
 */
async function loadServiceRecordFor(db: Db, callerId: string, serviceRecordId: string, mode: "read" | "write") {
  const [row] = await db.select().from(serviceRecords).where(and(eq(serviceRecords.id, serviceRecordId), currentRecord(serviceRecords))).limit(1);
  if (!row) throw new AppError(404, "not_found", "Service record not found");
  const access = await getVehicleAccessLevel(db, callerId, row.vehicleId);
  if (!access) throw new AppError(404, "not_found", "Service record not found");
  if (mode === "write" && access === "view") {
    throw new AppError(403, "insufficient_permission", "Full access required");
  }
  if (mode === "write" && access === "add_edit_own" && row.createdBy !== callerId) {
    throw new AppError(403, "insufficient_permission", "Can only edit own service records");
  }
  if (organizationScoped && mode === "write" && access !== "owner" && row.adminCorrectedBy) {
    throw new AppError(409, "admin_corrected", "Updated by Fleet Admin; submit a correction for review");
  }
  return row;
}

/**
 * Load an expense with permission check.
 * Read: any access level (view or add_edit_own)
 * Write: owner or author (for add_edit_own users, only their own records)
 */
async function loadExpenseFor(db: Db, callerId: string, expenseId: string, mode: "read" | "write") {
  const [row] = await db.select().from(expenses).where(and(eq(expenses.id, expenseId), currentRecord(expenses))).limit(1);
  if (!row) throw new AppError(404, "not_found", "Expense not found");
  const access = await getVehicleAccessLevel(db, callerId, row.vehicleId);
  if (!access) throw new AppError(404, "not_found", "Expense not found");
  if (mode === "write" && access === "view") {
    throw new AppError(403, "insufficient_permission", "Full access required");
  }
  if (mode === "write" && access === "add_edit_own" && row.createdBy !== callerId) {
    throw new AppError(403, "insufficient_permission", "Can only edit own expenses");
  }
  if (organizationScoped && mode === "write" && access !== "owner" && row.adminCorrectedBy) {
    throw new AppError(409, "admin_corrected", "Updated by Fleet Admin; submit a correction for review");
  }
  return row;
}

/**
 * Load a document with permission check.
 * Read: any access level (view or add_edit_own)
 * Write: owner or author (for add_edit_own users, only their own records)
 */
async function loadDocumentFor(db: Db, callerId: string, documentId: string, mode: "read" | "write") {
  const [row] = await db.select().from(documents).where(and(eq(documents.id, documentId), currentRecord(documents))).limit(1);
  if (!row) throw new AppError(404, "not_found", "Document not found");
  const access = await getVehicleAccessLevel(db, callerId, row.vehicleId);
  if (!access) throw new AppError(404, "not_found", "Document not found");
  if (mode === "write" && (access === "view" || (!organizationScoped && access !== "owner"))) {
    throw new AppError(403, "insufficient_permission", "Full access required");
  }
  if (mode === "write" && access === "add_edit_own" && row.createdBy !== callerId) {
    throw new AppError(403, "insufficient_permission", "Can only edit own documents");
  }
  if (organizationScoped && mode === "write" && access !== "owner" && row.adminCorrectedBy) {
    throw new AppError(409, "admin_corrected", "Updated by Fleet Admin; submit a correction for review");
  }
  return row;
}

/**
 * Load a part with permission check.
 * Read: any access level (view or add_edit_own)
 * Write: owner or author (for add_edit_own users, only their own records)
 */
async function loadPartFor(db: Db, callerId: string, partId: string, mode: "read" | "write") {
  const [row] = await db.select().from(parts).where(and(eq(parts.id, partId), currentRecord(parts))).limit(1);
  if (!row) throw new AppError(404, "not_found", "Part not found");
  const access = await getVehicleAccessLevel(db, callerId, row.vehicleId);
  if (!access) throw new AppError(404, "not_found", "Part not found");
  if (mode === "write" && access === "view") {
    throw new AppError(403, "insufficient_permission", "Full access required");
  }
  if (mode === "write" && access === "add_edit_own" && row.createdBy !== callerId) {
    throw new AppError(403, "insufficient_permission", "Can only edit own parts");
  }
  if (organizationScoped && mode === "write" && access !== "owner" && row.adminCorrectedBy) {
    throw new AppError(409, "admin_corrected", "Updated by Fleet Admin; submit a correction for review");
  }
  return row;
}

/**
 * Record a change under the acting user, and also under every other user in
 * the vehicle's change audience (the vehicle owner plus users holding an
 * active share). This keeps shared vehicles and their history in sync
 * across everyone who can access them.
 */
async function recordVehicleScopedChange(
  appDb: Db,
  params: {
    actorUserId: string;
    vehicleId: string;
    entityType: string;
    entityId: string;
    op: string;
    payload: Record<string, unknown> | null;
  },
) {
  if (!params.payload) return;

  await recordChange(appDb, {
    userId: params.actorUserId,
    entityType: params.entityType,
    entityId: params.entityId,
    op: params.op as "upsert" | "archive" | "delete",
    payload: params.payload,
  });

  const audience = await getVehicleChangeAudience(appDb, params.vehicleId);
  for (const userId of audience) {
    if (userId === params.actorUserId) continue;
    await recordChange(appDb, {
      userId,
      entityType: params.entityType,
      entityId: params.entityId,
      op: params.op as "upsert" | "archive" | "delete",
      payload: params.payload,
    });
  }
}


  const db = () => transaction.getStore() ?? app.db;
  const uid = (request: { authUser?: { sub: string } }) => request.authUser!.sub;
  async function wasPlanRemoved(userId: string, vehicleId: string, planItemId: string) {
    const [removed] = await db().select({ id: changeLog.entityId }).from(changeLog).where(and(
      eq(changeLog.userId, userId),
      eq(changeLog.entityId, planItemId),
      sql`${changeLog.entityType} = 'plan_item' AND ${changeLog.op} = 'delete'`,
      sql`${changeLog.payload}->>'vehicle_id' = ${vehicleId}`,
    )).limit(1);
    return Boolean(removed);
  }
  async function lockRecordVehicle(request: FastifyRequest) {
    if (!["POST", "PATCH", "DELETE"].includes(request.method)) return;
    const params = request.params as Record<string, string>;
    let vehicleId = params.vehicleId;
    const tables = { planItemId: planItems, serviceRecordId: serviceRecords, expenseId: expenses,
      documentId: documents, fuelLogId: fuelLogs, partId: parts };
    if (!vehicleId) for (const [key, table] of Object.entries(tables)) {
      if (!params[key]) continue;
      const [record] = await db().select({ vehicleId: table.vehicleId }).from(table).where(eq(table.id, uuid.parse(params[key])));
      vehicleId = record?.vehicleId;
    }
    if (vehicleId) await db().select({ id: vehicles.id }).from(vehicles).where(eq(vehicles.id, uuid.parse(vehicleId))).for("update");
  }

  async function checkRevision(request: FastifyRequest) {
    if (request.method !== "PATCH" && request.method !== "DELETE") return;
    const params = request.params as Record<string, string>;
    const tables = { serviceRecordId: serviceRecords, expenseId: expenses, documentId: documents, fuelLogId: fuelLogs, partId: parts };
    for (const [key, table] of Object.entries(tables)) {
      if (!params[key]) continue;
      const [row] = await db().select().from(table).where(and(eq(table.id, uuid.parse(params[key])), currentRecord(table))).for("update");
      if (!row) return;
      await getAccessibleVehicle(db(), uid(request), row.vehicleId, "full");
      const access = await getVehicleAccessLevel(db(), uid(request), row.vehicleId);
      const author = "createdBy" in row ? row.createdBy : "userId" in row ? row.userId : null;
      if (access !== "owner" && author !== uid(request)) throw new AppError(403, "insufficient_permission", "Can only edit own records");
      if (access !== "owner" && row.adminCorrectedBy) throw new AppError(409, "admin_corrected", "Updated by Fleet Admin; submit a correction for review");
      if ("sourceId" in row && row.sourceId) throw new AppError(409, "derived_expense", "Change the linked service or fuel log to correct this expense");
      const expected = request.headers["if-match"];
      if (expected === undefined) throw new AppError(428, "revision_required", "Send the record revision in If-Match");
      if (String(row.revision) !== expected) throw new AppError(409, "revision_conflict", "Record changed; submit a correction for review");
    }
  }

  const guard = async (request: { authUser?: { sub: string } }) => {
    if (!organizationScoped && request.authUser?.sub) await assertPersonalGarageAllowed(db(), request.authUser.sub);
  };
  if (!organizationScoped) {
    app.addHook("onRoute", (route) => {
      if (!["POST", "PATCH", "DELETE"].includes(String(route.method))) return;
      const handler = route.handler;
      route.handler = async function(request, reply) {
        return app.db.transaction(async (tx) => transaction.run(tx as Db, async () => {
          await lockRecordVehicle(request);
          await validatePersonalReferences(request);
          await validateCurrencyRequest(request);
          const params = request.params as { vehicleId?: string; serviceRecordId?: string };
          const reading = (request.body as { is_reading?: boolean } | undefined)?.is_reading === true;
          let scheduleVehicle = route.url.includes("service-records") && !reading ? params.vehicleId : undefined;
          if (route.url.includes("service-records") && params.serviceRecordId) {
            const [record] = await db().select().from(serviceRecords).where(and(eq(serviceRecords.id, params.serviceRecordId), currentRecord(serviceRecords)));
            scheduleVehicle = record?.isReading ? undefined : record?.vehicleId;
          }
          if (scheduleVehicle) await db().execute(sql`UPDATE plan_items SET baseline_due_on=next_due_on,
            baseline_due_mileage=next_due_mileage,baseline_enabled=enabled WHERE vehicle_id=${scheduleVehicle}
            AND baseline_due_on IS NULL AND baseline_due_mileage IS NULL AND manual_on IS NULL AND ${currentRecord(planItems)}`);
          const result = await handler.call(this, request, reply);
          if (scheduleVehicle) for (const row of await recalculateReminders(db(), scheduleVehicle)) {
            await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: scheduleVehicle, entityType: "plan_item", entityId: row.id, op: "upsert", payload: publicPlan(row) });
          }
          return result;
        }));
      };
    });
  }
  async function validateCurrencyRequest(request: FastifyRequest) {
    if (!['POST','PATCH'].includes(request.method)) return;
    const path = request.routeOptions.url ?? '';
    const definitions = [
      { resource: 'service-records', table: serviceRecords, param: 'serviceRecordId', key: 'total_cost', column: 'totalCost' },
      { resource: 'fuel-logs', table: fuelLogs, param: 'fuelLogId', key: 'cost', column: 'cost' },
      { resource: 'expenses', table: expenses, param: 'expenseId', key: 'amount', column: 'amount' },
    ] as const;
    const definition = definitions.find(item => path.split('/').includes(item.resource));
    if (!definition) return;
    if (request.method === 'POST') {
      const vehicleId = (request.params as {vehicleId?:string}).vehicleId;
      if (vehicleId) {
        await db().select({id:vehicles.id}).from(vehicles).where(eq(vehicles.id,uuid.parse(vehicleId))).for('update');
        await getAccessibleVehicle(db(),uid(request),vehicleId,'full');
      }
    }
    const body = z.record(z.unknown()).parse(request.body ?? {});
    const params = request.params as Record<string,string>;
    const id = request.method === 'POST' ? body.id : params[definition.param];
    const existing = typeof id === 'string' ? (await db().select().from(definition.table).where(and(eq(definition.table.id,uuid.parse(id)), currentRecord(definition.table))))[0] : undefined;
    if (request.method === 'POST' && existing) return; // authorized idempotent replay
    if (request.method === 'PATCH' && !existing) return;
    if (request.method === 'PATCH' && existing) {
      if (definition.resource === 'fuel-logs') await loadFuelLogFor(db(),uid(request),existing.id,'write');
      else if (definition.resource === 'service-records') await loadServiceRecordFor(db(),uid(request),existing.id,'write');
      else await loadExpenseFor(db(),uid(request),existing.id,'write');
    }
    if (definition.resource === 'service-records' &&
        (body.is_reading === true || (existing && 'isReading' in existing && existing.isReading))) return;
    if (request.method === 'PATCH' && body[definition.key] === undefined && body.currency === undefined && body.items === undefined) return;
    const amounts: unknown[] = [body[definition.key]];
    const previous: unknown[] = [existing ? (existing as unknown as Record<string,unknown>)[definition.column] : undefined];
    if (definition.resource === 'service-records' && Array.isArray(body.items)) {
      const oldItems = existing ? await db().select().from(serviceRecordItems).where(eq(serviceRecordItems.serviceRecordId,existing.id)) : [];
      for (const item of body.items as { id?:string; name?:string; line_cost?:number }[]) {
        z.record(z.unknown()).parse(item);
        amounts.push(item.line_cost);
        previous.push(oldItems.find(old => item.id ? old.id === item.id : old.name === item.name)?.lineCost);
      }
    }
    const currency = await incomingCurrency(db(),body,amounts,existing ? {currency:existing.currency,amounts:previous} : undefined);
    request.body = {...body,currency};
  }

  async function validatePersonalReferences(request: FastifyRequest) {
    requirePersonalOwner(request);
    const params = request.params as Record<string, string>;
    const body = (request.body ?? {}) as Record<string, unknown>;
    for (const key of ["items", "parts"]) {
      if (Array.isArray(body[key]) && body[key].length > 100) throw new AppError(422, "too_many_items", "At most 100 nested items are allowed");
    }
    const tables = { "plan-items": planItems, "service-records": serviceRecords,
      "parts": parts, "fuel-logs": fuelLogs, "documents": documents, "expenses": expenses };
    const resource = request.routeOptions.url?.split("/").reverse().find(segment => segment in tables);
    let vehicleId = params.vehicleId;
    for (const [key, table] of Object.entries({ serviceRecordId: serviceRecords, expenseId: expenses })) {
      if (!params[key]) continue;
      const [row] = await db().select().from(table).where(and(eq(table.id, uuid.parse(params[key])), currentRecord(table)));
      vehicleId = row?.vehicleId;
    }
    if (request.method === "POST" && resource && typeof body.id === "string") {
      const table = tables[resource as keyof typeof tables];
      const [row] = await db().select().from(table).where(and(eq(table.id, uuid.parse(body.id)), currentRecord(table)));
      if (row) {
        if (row.vehicleId !== vehicleId) throw new AppError(409, "id_conflict", "Record ID already exists");
        const access = await getVehicleAccessLevel(db(), uid(request), row.vehicleId);
        const author = "createdBy" in row ? row.createdBy : "userId" in row ? row.userId : null;
        if (!access || access === "view" || (access !== "owner" && author !== uid(request))) {
          throw new AppError(403, "insufficient_permission", "Record access required");
        }
      }
    }
    if (!vehicleId) return;
    await getAccessibleVehicle(db(), uid(request), vehicleId, "full", true);
    if (typeof body.receipt_media_id === "string") await assertDocumentMedia(db(), uuid.parse(body.receipt_media_id), vehicleId);
    // Service handlers check both active plan links and retained historical links.
    if (resource !== "service-records" && Array.isArray(body.items)) for (const item of body.items as { plan_item_id?: string }[]) {
      if (!item?.plan_item_id) continue;
      const [plan] = await db().select().from(planItems).where(and(eq(planItems.id, uuid.parse(item.plan_item_id)), eq(planItems.vehicleId, vehicleId), currentRecord(planItems))).for("update");
      if (!plan) throw new AppError(422, "invalid_plan_item", "Plan item must belong to this vehicle");
    }
    if (Array.isArray(body.parts)) for (const part of body.parts as { part_id?: string }[]) {
      if (!part?.part_id) continue;
      const [row] = await db().select().from(parts).where(and(eq(parts.id, uuid.parse(part.part_id)), eq(parts.vehicleId, vehicleId), currentRecord(parts)));
      if (!row) throw new AppError(422, "invalid_part", "Part must belong to this vehicle");
    }
  }
  if (organizationScoped) {
    app.addHook("onRoute", (route) => {
      const handler = route.handler;
      route.handler = async function(request, reply) {
        return app.db.transaction(async (tx) => transaction.run(tx as Db, () => requestedOrganization.run(uuid.parse((request.params as { organizationId: string }).organizationId), async () => {
          requireFleetClient(request);
          const orgId = uuid.parse((request.params as { organizationId: string }).organizationId);
          const { membership } = await getOrganizationAccess(db(), uid(request), orgId, ["org_admin", "org_driver"]);
          if (membership.role === "org_admin") {
            requireFleetPortal(request);
            await db().execute(sql`select set_config('autox.record_admin', ${uid(request)}, true)`);
          }
          await assertPasswordChangeClear(db(), uid(request));
          const operationId = request.headers["idempotency-key"];
          const fingerprint = createHash("sha256").update(canonical([request.method, request.url, request.headers["if-match"], request.body])).digest("hex");
          if (operationId) {
            const id = uuid.parse(operationId);
            const inserted = await db().insert(organizationOperations).values({ id, orgId, userId: uid(request), fingerprint }).onConflictDoNothing().returning();
            if (!inserted.length) {
              const [previous] = await db().select().from(organizationOperations).where(eq(organizationOperations.id, id));
              if (previous.userId !== uid(request) || previous.orgId !== orgId || previous.fingerprint !== fingerprint) throw new AppError(409, "operation_id_conflict", "Operation ID already used");
              reply.code(previous.statusCode ?? 200);
              return previous.result;
            }
          }
          const reviewId = request.headers["x-review-id"];
          let approvedReview;
          if (reviewId) {
            requireFleetPortal(request);
            const [review] = await db().select().from(organizationReviews).where(and(eq(organizationReviews.id, uuid.parse(reviewId)), eq(organizationReviews.orgId, orgId))).for("update");
            if (!review || review.status !== "pending" || membership.role !== "org_admin") throw new AppError(409, "review_changed", "Review is no longer pending");
            const operation = review.operation as { entity_type: string; entity_id: string; vehicle_id: string };
            const params = request.params as Record<string, string>;
            const tripRequest = request.routeOptions.url?.includes("/trips") === true;
            if (tripRequest !== (operation.entity_type === "trip")) {
              throw new AppError(422, "review_mismatch", "Review does not match this record type");
            }
            if (tripRequest) {
              const original = z.object({ entity_type: z.literal("trip"), entity_id: uuid, vehicle_id: uuid,
                payload: z.record(z.unknown()) }).parse(review.operation);
              if (original.vehicle_id !== params.vehicleId ||
                  canonical(request.method === "PATCH" ? {
                    ...Object.fromEntries(Object.entries(original.payload).filter(([key]) => key !== "vehicle_id")),
                    operation_id: review.id,
                    revision: Number(request.headers["if-match"]),
                  } : { ...original.payload, id: original.entity_id }) !== canonical(request.body)) {
                throw new AppError(422, "review_mismatch", "Review does not match this trip");
              }
            }
            if (!Object.values(params).includes(operation.entity_id) && (request.body as { id?: string })?.id !== operation.entity_id) throw new AppError(422, "review_mismatch", "Review does not match this record");
            const [link] = await db().select().from(organizationVehicles).where(and(eq(organizationVehicles.orgId, orgId), eq(organizationVehicles.vehicleId, operation.vehicle_id)));
            if (!link) throw new AppError(409, "vehicle_no_longer_in_org", "Cannot accept records for a transferred vehicle");
            approvedReview = review;
          }
          await lockRecordVehicle(request);
          await checkRevision(request);
          let scheduleVehicle: string | undefined;
          if (["POST", "PATCH", "DELETE"].includes(request.method) && request.routeOptions.url?.includes("service-records")) {
            const params = request.params as Record<string, string>;
            const reading = (request.body as { is_reading?: boolean } | undefined)?.is_reading === true;
            scheduleVehicle = reading ? undefined : params.vehicleId;
            if (params.serviceRecordId) {
              const [service] = await db().select().from(serviceRecords).where(and(eq(serviceRecords.id, params.serviceRecordId), currentRecord(serviceRecords)));
              scheduleVehicle = service?.isReading ? undefined : service?.vehicleId;
            }
            if (scheduleVehicle) await db().execute(sql`insert into plan_schedule_baselines (plan_item_id, next_due_on, next_due_mileage)
              select id, next_due_on, next_due_mileage from plan_items where vehicle_id = ${scheduleVehicle} AND ${currentRecord(planItems)}
              on conflict do nothing`);
          }
          const runHandler = async () => {
            await validateOrganizationRequest(request);
            await validateCurrencyRequest(request);
            return handler.call(this, request, reply);
          };
          const result = approvedReview
            ? await reviewAuthor.run(approvedReview.userId, runHandler)
            : await runHandler();
          if (membership.role === "org_admin" && request.routeOptions.url?.includes("/documents") && ["POST", "PATCH", "DELETE"].includes(request.method)) {
            const params = request.params as Record<string, string>;
            await db().insert(auditEvents).values({ adminUserId: uid(request), action: `fleet.document.${request.method.toLowerCase()}`,
              detail: { organization_id: orgId, document_id: params.documentId ?? (request.body as { id?: string })?.id,
                vehicle_id: params.vehicleId, expected_revision: request.headers["if-match"] ?? null } });
          }
          if (scheduleVehicle) {
            await recalculateReminders(db(), scheduleVehicle);
          }
          if (approvedReview) await db().update(organizationReviews).set({ status: "accepted", reviewedBy: uid(request) }).where(eq(organizationReviews.id, approvedReview.id));
          if (operationId) await db().update(organizationOperations).set({ statusCode: reply.statusCode, result: result ?? null }).where(eq(organizationOperations.id, String(operationId)));
          return result;
        })));
      };
    });
    async function validateOrganizationRequest(request: FastifyRequest) {
      requireFleetClient(request);
      const userId = uid(request);
      const orgId = uuid.parse((request.params as { organizationId: string }).organizationId);
      const { membership } = await getOrganizationAccess(db(), userId, orgId, ["org_admin", "org_driver"]);
      await assertPasswordChangeClear(db(), userId);
      // Mobile org data is a Driver surface. Admin record changes use the portal.
      if (membership.role === "org_admin") requireFleetPortal(request);
      const params = request.params as Record<string, string>;
      const body = (request.body ?? {}) as Record<string, unknown>;
      for (const key of ["items", "parts"]) {
        if (Array.isArray(body[key]) && body[key].length > 100) throw new AppError(422, "too_many_items", "At most 100 nested items are allowed");
      }
      // Existing UUIDs must never turn idempotent creates into cross-vehicle reads.
      const recordTables = { "plan-items": planItems, "service-records": serviceRecords,
        "parts": parts, "fuel-logs": fuelLogs, "documents": documents, "expenses": expenses };
      const resource = request.routeOptions.url?.split("/").reverse().find((segment) => segment in recordTables);
      if (request.method === "POST" && resource && typeof body.id === "string") {
        const table = recordTables[resource as keyof typeof recordTables];
        const [existing] = await db().select().from(table).where(and(eq(table.id, uuid.parse(body.id)), currentRecord(table)));
        if (existing && existing.vehicleId !== params.vehicleId) throw new AppError(409, "id_conflict", "Record ID already exists");
        if (existing && membership.role === "org_driver") {
          const author = "createdBy" in existing ? existing.createdBy : "userId" in existing ? existing.userId : null;
          if (author !== userId) throw new AppError(409, "id_conflict", "Record ID already exists");
        }
      }
      let vehicleId = params.vehicleId;
      let currentMedia: string | null = null;
      for (const [key, table] of Object.entries({ serviceRecordId: serviceRecords, expenseId: expenses, documentId: documents })) {
        if (!params[key]) continue;
        const [record] = await db().select().from(table).where(and(eq(table.id, uuid.parse(params[key])), currentRecord(table)));
        vehicleId = record?.vehicleId;
        if (record) currentMedia = "mediaId" in record ? record.mediaId : record.receiptMediaId;
      }
      for (const mediaId of [body.media_id, body.receipt_media_id]) {
        if (typeof mediaId !== "string" || mediaId === currentMedia) continue;
        const [media] = await db().select().from(mediaObjects).where(eq(mediaObjects.id, uuid.parse(mediaId)));
        if (!media || media.ownerOrgId !== orgId || media.vehicleId !== vehicleId) throw new AppError(422, "invalid_media", "Attachment must belong to this organization vehicle");
      }
      if (Array.isArray(body.parts)) {
        for (const ref of body.parts as { part_id?: string }[]) {
          if (!ref.part_id) continue;
          const [part] = await db().select().from(parts).where(and(eq(parts.id, uuid.parse(ref.part_id)), currentRecord(parts)));
          if (!part || part.vehicleId !== vehicleId) throw new AppError(422, "invalid_part", "Part must belong to this vehicle");
        }
      }
      if (Array.isArray(body.items)) {
        for (const item of body.items as { plan_item_id?: string }[]) {
          if (!item.plan_item_id) continue;
          const [plan] = await db().select().from(planItems).where(and(eq(planItems.id, uuid.parse(item.plan_item_id)), currentRecord(planItems)));
          if (!plan || (!vehicleId || plan.vehicleId !== vehicleId)) throw new AppError(422, "invalid_plan_item", "Plan item must belong to this vehicle");
          await getAccessibleVehicle(db(), userId, plan.vehicleId, "full");
        }
      }

    }
  }

  app.get("/vehicles/:vehicleId/plan-items", async (request) => {
    await guard(request);
    const { vehicleId } = request.params as { vehicleId: string };
    await getAccessibleVehicle(db(), uid(request), vehicleId, "drive_only", true);
    const items = await db().select().from(planItems).where(and(eq(planItems.vehicleId, vehicleId), currentRecord(planItems)));
    return { items: items.map(publicPlan) };
  });

  app.post("/vehicles/:vehicleId/plan-items", async (request, reply) => {
    await guard(request);
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    const vehicle = await getOwnedVehicle(db(), uid(request), vehicleId);
    const body = z
      .object({
        id: uuid,
        name: z.string().min(1).max(80),
        interval_days: z.number().int().positive().optional().nullable(),
        time_count: z.number().int().positive().nullable().optional(),
        time_unit: z.enum(["days", "months", "years"]).nullable().optional(),
        warning_days: z.number().int().min(0).nullable().optional(),
        warning_distance: z.number().min(0).nullable().optional(),
        interval_distance: z.number().positive().optional().nullable(),
        next_due_on: z.string().date().optional().nullable(),
        next_due_mileage: z.number().nonnegative().optional().nullable(),
        initial_service_required: z.boolean().optional(),
        notes: z.string().optional().nullable(),
        catalog_key: z.string().optional().nullable(),
        enabled: z.boolean().optional(),
      })
      .parse(request.body);
    const initialServiceRequired = body.initial_service_required ?? false;
    if (Boolean(body.time_count) !== Boolean(body.time_unit)) throw new AppError(422, "invalid_interval", "Choose a time count and unit together");
    if (!initialServiceRequired && (body.time_count || body.interval_days) && body.next_due_on == null) throw new AppError(422, "invalid_interval", "Set the first due date");
    if (!initialServiceRequired && body.interval_distance && body.next_due_mileage == null) throw new AppError(422, "invalid_interval", "Set the first due mileage");
    if (!initialServiceRequired && body.next_due_on == null && body.next_due_mileage == null) {
      throw new AppError(422, "invalid_interval", "Provide a time interval, a distance interval, or both");
    }
    await db().select().from(vehicles).where(eq(vehicles.id, vehicleId)).for("update");
    const [existing] = await db().select().from(planItems).where(and(eq(planItems.id, body.id), currentRecord(planItems))).limit(1);
    if (existing) { reply.code(201); return publicPlan(existing); }
    if (!organizationScoped && await wasPlanRemoved(uid(request), vehicleId, body.id)) {
      throw new AppError(409, "plan_item_removed", "This item was removed from the plan");
    }
    const retired = body.catalog_key === RETIRED_MILEAGE_CATALOG_KEY;
    if (body.catalog_key && !retired) {
      const [catalog] = await db().select().from(maintenanceCatalog).where(and(eq(maintenanceCatalog.catalogKey, body.catalog_key), eq(maintenanceCatalog.enabled, true), isNull(maintenanceCatalog.orgId)));
      if (!catalog) throw new AppError(422, "invalid_catalog_item", "Select an available service item");
    }
    if (!retired && body.catalog_key && body.enabled !== false) {
      const [duplicate] = await db().select().from(planItems).where(and(eq(planItems.vehicleId, vehicleId), eq(planItems.catalogKey, body.catalog_key), eq(planItems.enabled, true), currentRecord(planItems)));
      if (duplicate) throw new AppError(409, "reminder_exists", "This service already has an active reminder");
    }
    const computed = dueFrom(body.interval_days, body.interval_distance, reqNum(vehicle.mileage));
    const due = initialServiceRequired
      ? { nextDueOn: body.next_due_on ?? null, nextDueMileage: body.next_due_mileage ?? null }
      : {
        nextDueOn: body.next_due_on ?? computed.nextDueOn,
        nextDueMileage: body.next_due_mileage ?? computed.nextDueMileage,
      };
    const [row] = await db()
      .insert(planItems)
      .values({
        id: body.id,
        vehicleId,
        name: body.name,
        timeCount: body.time_count ?? null, timeUnit: body.time_unit ?? null,
        warningDays: body.warning_days ?? null, warningDistance: body.warning_distance == null ? null : String(body.warning_distance),
        intervalDays: body.interval_days ?? null,
        intervalDistance: body.interval_distance != null ? String(body.interval_distance) : null,
        nextDueOn: due.nextDueOn,
        nextDueMileage: due.nextDueMileage != null ? String(due.nextDueMileage) : null,
        initialServiceRequired,
        notes: body.notes ?? null,
        catalogKey: body.catalog_key ?? null,
        enabled: !retired && (body.enabled ?? true),
        createdBy: reviewAuthor.getStore() ?? uid(request),
      })
      .returning();
    await saveReminderBaseline(db(), row.id, false);
    const [saved] = await db().select().from(planItems).where(and(eq(planItems.id, row.id), currentRecord(planItems)));
    const payload = publicPlan(saved);
    await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId, entityType: "plan_item", entityId: row.id, op: "upsert", payload });
    reply.code(201); return payload;
  });

  app.get("/vehicles/:vehicleId/suggested-plan-items", async (request) => {
    await guard(request);
    const { vehicleId } = request.params as { vehicleId: string };
    await getAccessibleVehicle(db(), uid(request), vehicleId, "drive_only");
    const rows = await db().select().from(maintenanceCatalog)
      .where(and(eq(maintenanceCatalog.enabled, true), isNull(maintenanceCatalog.orgId)))
      .orderBy(maintenanceCatalog.sortOrder, maintenanceCatalog.name);
    return { items: rows.map((row) => ({ catalog_key: row.catalogKey, name: row.name })) };
  });

  app.patch("/plan-items/:planItemId", async (request) => {
    await guard(request);
    requireOwner(request);
    const { planItemId } = request.params as { planItemId: string };
    await loadPlanItemFor(db(), uid(request), planItemId, "write");
    const body = z
      .object({
        name: z.string().optional(),
        interval_days: z.number().int().positive().nullable().optional(),
        time_count: z.number().int().positive().nullable().optional(),
        time_unit: z.enum(["days", "months", "years"]).nullable().optional(),
        warning_days: z.number().int().min(0).nullable().optional(),
        warning_distance: z.number().min(0).nullable().optional(),
        interval_distance: z.number().positive().nullable().optional(),
        next_due_on: z.string().date().nullable().optional(),
        next_due_mileage: z.number().nonnegative().nullable().optional(),
        initial_service_required: z.boolean().optional(),
        notes: z.string().optional().nullable(),
        enabled: z.boolean().optional(),
      })
      .parse(request.body ?? {});
    const [current] = await db().select().from(planItems).where(and(eq(planItems.id, planItemId), currentRecord(planItems))).for("update");
    const timeCount = body.time_count === undefined ? current.timeCount : body.time_count;
    const timeUnit = body.time_unit === undefined ? current.timeUnit : body.time_unit;
    const days = body.interval_days === undefined ? current.intervalDays : body.interval_days;
    const distance = body.interval_distance === undefined ? current.intervalDistance : body.interval_distance;
    const dueOn = body.next_due_on === undefined ? current.nextDueOn : body.next_due_on;
    const dueMileage = body.next_due_mileage === undefined ? current.nextDueMileage : body.next_due_mileage;
    const initialServiceRequired = body.initial_service_required ?? current.initialServiceRequired;
    if (Boolean(timeCount) !== Boolean(timeUnit)
      || (!initialServiceRequired && ((timeCount || days) && dueOn == null))
      || (!initialServiceRequired && (distance && dueMileage == null))
      || (!initialServiceRequired && (dueOn == null && dueMileage == null))) {
      throw new AppError(422, "invalid_interval", "Set a first due target for each repeat interval");
    }
    const enabled = current.catalogKey !== RETIRED_MILEAGE_CATALOG_KEY && (body.enabled ?? current.enabled);
    if (enabled && current.catalogKey) {
      const duplicates = await db().select().from(planItems).where(and(eq(planItems.vehicleId, current.vehicleId), eq(planItems.catalogKey, current.catalogKey), eq(planItems.enabled, true), currentRecord(planItems)));
      if (duplicates.some(item => item.id !== current.id)) throw new AppError(409, "reminder_exists", "This service already has an active reminder");
    }
    const [updated] = await db()
      .update(planItems)
      .set({
        ...(body.time_count !== undefined ? { timeCount: body.time_count } : {}),
        ...(body.time_unit !== undefined ? { timeUnit: body.time_unit } : {}),
        ...(body.warning_days !== undefined ? { warningDays: body.warning_days } : {}),
        ...(body.warning_distance !== undefined ? { warningDistance: body.warning_distance == null ? null : String(body.warning_distance) } : {}),
        ...(body.name !== undefined ? { name: body.name } : {}),
        ...(body.interval_days !== undefined ? { intervalDays: body.interval_days } : {}),
        ...(body.interval_distance !== undefined
          ? { intervalDistance: body.interval_distance != null ? String(body.interval_distance) : null }
          : {}),
        ...(body.next_due_on !== undefined ? { nextDueOn: body.next_due_on } : {}),
        ...(body.next_due_mileage !== undefined
          ? { nextDueMileage: body.next_due_mileage != null ? String(body.next_due_mileage) : null }
          : {}),
        ...(body.notes !== undefined ? { notes: body.notes } : {}),
        ...(body.initial_service_required !== undefined ? { initialServiceRequired: body.initial_service_required } : {}),
        enabled,
      })
      .where(and(eq(planItems.id, planItemId), currentRecord(planItems)))
      .returning();
    await saveReminderBaseline(db(), updated.id, true);
    const [saved] = await db().select().from(planItems).where(and(eq(planItems.id, updated.id), currentRecord(planItems)));
    const payload = publicPlan(saved);
    await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: updated.vehicleId, entityType: "plan_item", entityId: updated.id, op: "upsert", payload });
    return payload;
  });

  app.delete("/plan-items/:planItemId", async (request, reply) => {
    await guard(request);
    requireOwner(request);
    const { planItemId } = request.params as { planItemId: string };
    const [row] = await db().select().from(planItems).where(and(eq(planItems.id, planItemId), currentRecord(planItems))).limit(1);
    if (!row) { reply.code(204); return null; }
    await loadPlanItemFor(db(), uid(request), planItemId, "write");
    const [removed] = await db().delete(planItems).where(and(eq(planItems.id, planItemId), currentRecord(planItems))).returning({ id: planItems.id });
    if (removed) {
      await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: row.vehicleId, entityType: "plan_item", entityId: planItemId, op: "delete", payload: { id: planItemId, vehicle_id: row.vehicleId } });
    }
    reply.code(204); return null;
  });

  {
    app.delete("/service-records/:serviceRecordId", async (request, reply) => {
      await guard(request);
      const { serviceRecordId } = request.params as { serviceRecordId: string };
      const existing = await loadService(db(), serviceRecordId);
      if (!existing) { reply.code(204); return null; }
      await loadServiceRecordFor(db(), uid(request), serviceRecordId, "write");
      await db().delete(serviceRecordItems).where(eq(serviceRecordItems.serviceRecordId, serviceRecordId));
      await db().delete(serviceRecordParts).where(eq(serviceRecordParts.serviceRecordId, serviceRecordId));
      await db().delete(serviceRecords).where(and(eq(serviceRecords.id, serviceRecordId), currentRecord(serviceRecords)));
      await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: existing.vehicle_id, entityType: "service_record", entityId: serviceRecordId, op: "delete", payload: { id: serviceRecordId } });
      reply.code(204); return null;
    });
    if (organizationScoped) app.delete("/fuel-logs/:fuelLogId", async (request, reply) => {
      const { fuelLogId } = request.params as { fuelLogId: string };
      await loadFuelLogFor(db(), uid(request), fuelLogId, "write");
      await db().delete(fuelLogs).where(and(eq(fuelLogs.id, fuelLogId), currentRecord(fuelLogs)));
      reply.code(204); return null;
    });
  }

  const serviceBody = z.object({
    is_reading: z.boolean().optional(),
    title: z.string().optional().nullable(),
    id: uuid,
    serviced_on: z.string(),
    odometer: z.number().min(0).nullable().optional(),
    total_cost: z.number().min(0),
    workshop_name: z.string().optional().nullable(),
    notes: z.string().optional().nullable(),
    receipt_media_id: uuid.optional().nullable(),
    items: z.array(z.object({
      id: uuid.optional(),
      plan_item_id: uuid.optional().nullable(),
      catalog_key: z.string().optional().nullable(),
      name: z.string(),
      line_cost: z.number().optional().nullable(),
    })).max(100),
    parts: z.array(z.object({ part_id: uuid, name: z.string(), id: uuid.optional() })).max(100).optional(),
  });

  function validateServiceContents(service: {
    is_reading?: boolean;
    odometer?: number | null;
    total_cost: number;
    items: readonly unknown[];
    parts?: readonly unknown[];
  }) {
    if (service.is_reading) {
      if (service.odometer == null || service.items.length || service.parts?.length || service.total_cost !== 0) {
        throw new AppError(422, "invalid_reading", "An odometer reading requires mileage and has no services, parts, or cost");
      }
    } else if (!service.items.length) {
      throw new AppError(422, "validation", "Add at least one service");
    }
  }

  app.post("/vehicles/:vehicleId/trips", async (request, reply) => {
    await guard(request);
    requireOwner(request);
    const vehicleId = uuid.parse((request.params as { vehicleId: string }).vehicleId);
    const author = reviewAuthor.getStore() ?? uid(request);
    if (organizationScoped && !reviewAuthor.getStore()) {
      requirePersonalOwner(request);
    }
    const vehicle = organizationScoped
      ? await getAccessibleVehicle(db(), uid(request), vehicleId, "full")
      : await getOwnedVehicle(db(), uid(request), vehicleId);
    const { payload, mileageUpdate } = await completeTrip(db(), {
      body: request.body, vehicle, author, orgId: requestedOrganization.getStore(), reviewed: Boolean(reviewAuthor.getStore()),
    });
    if (mileageUpdate && !organizationScoped) {
      await fanOutVehicleChange(db(), { vehicleId, entityType: "vehicle", entityId: vehicleId,
        op: "upsert", payload: { id: vehicleId, name: mileageUpdate.name, mileage: reqNum(mileageUpdate.mileage) } });
    }
    reply.code(201);
    return payload;
  });

  app.patch("/vehicles/:vehicleId/trips/:tripId", async request => {
    await guard(request);
    requireOwner(request);
    const { vehicleId, tripId } = z.object({ vehicleId: uuid, tripId: uuid }).parse(request.params);
    const actor = uid(request);
    const orgId = requestedOrganization.getStore();
    const staff = orgId ? await getVehicleAccessLevel(db(), actor, vehicleId) === "owner" : false;
    const vehicle = orgId ? await getAccessibleVehicle(db(), actor, vehicleId, "full") : await getOwnedVehicle(db(), actor, vehicleId);
    const { payload, mileageUpdate } = await amendTrip(db(), {
      body: request.body, vehicle, tripId, actor, orgId, staff, reviewed: Boolean(reviewAuthor.getStore()),
    });
    if (mileageUpdate && !orgId) {
      await fanOutVehicleChange(db(), { vehicleId, entityType: "vehicle", entityId: vehicleId,
        op: "upsert", payload: { id: vehicleId, name: mileageUpdate.name, mileage: reqNum(mileageUpdate.mileage) } });
    }
    return payload;
  });

  app.get("/vehicles/:vehicleId/service-records", async (request) => {
    await guard(request);
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    await getAccessibleVehicle(db(), uid(request), vehicleId, "drive_only", true);
    const rows = await db().select().from(serviceRecords).where(and(eq(serviceRecords.vehicleId, vehicleId), currentRecord(serviceRecords))).orderBy(desc(serviceRecords.servicedOn));
    const items = [];
    for (const row of rows) items.push(await loadService(db(), row.id));
    return { items };
  });

  app.post("/vehicles/:vehicleId/service-records", async (request, reply) => {
    await guard(request);
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    const vehicle = await getAccessibleVehicle(db(), uid(request), vehicleId, "full");
    const body = serviceBody.parse(request.body);
    validateServiceContents(body);
    for (const item of body.items) {
      if (item.catalog_key && !item.plan_item_id) {
        const [matching] = await db().select().from(planItems).where(and(eq(planItems.vehicleId, vehicleId), eq(planItems.catalogKey, item.catalog_key), eq(planItems.enabled, true), currentRecord(planItems)));
        item.plan_item_id = matching?.id ?? null;
      }
    }
    for (const item of body.items) if (item.plan_item_id) {
      const [plan] = await db().select().from(planItems).where(and(eq(planItems.id, item.plan_item_id), eq(planItems.vehicleId, vehicleId), currentRecord(planItems)));
      if (!plan && !organizationScoped && await wasPlanRemoved(uid(request), vehicleId, item.plan_item_id)) continue;
      if (!plan) throw new AppError(422, "invalid_plan_item", "Reminder must belong to this vehicle");
      if (plan.intervalDistance && body.odometer == null) throw new AppError(422, "odometer_required", "Distance repetition requires the service odometer reading");
    }
    const [existing] = await db().select().from(serviceRecords).where(and(eq(serviceRecords.id, body.id), currentRecord(serviceRecords))).limit(1);
    if (existing) { reply.code(201); return await loadService(db(), existing.id); }
    await db().insert(serviceRecords).values({
      isReading: body.is_reading,
      currency: body.is_reading ? undefined : (request.body as {currency:string}).currency,
      id: body.id,
      vehicleId,
      title: body.title ?? null,
      servicedOn: body.serviced_on,
      odometer: body.odometer == null ? null : String(body.odometer),
      totalCost: String(body.total_cost),
      workshopName: body.workshop_name ?? null,
      notes: body.notes ?? null,
      receiptMediaId: body.receipt_media_id ?? null,
      createdBy: reviewAuthor.getStore() ?? uid(request),
    });
    for (const item of body.items) {
      await db().insert(serviceRecordItems).values({
        id: item.id ?? newId(),
        serviceRecordId: body.id,
        planItemId: item.plan_item_id ?? null,
        name: item.name,
        lineCost: item.line_cost != null ? String(item.line_cost) : null,
      });
      if (item.plan_item_id) {
        const [plan] = await db().select().from(planItems).where(and(eq(planItems.id, item.plan_item_id), currentRecord(planItems))).limit(1);
        if (plan) {
          const due = dueFrom(plan.intervalDays, num(plan.intervalDistance), body.odometer ?? 0, body.serviced_on, plan.timeCount, plan.timeUnit);
          await db()
            .update(planItems)
            .set({
              nextDueOn: due.nextDueOn,
              nextDueMileage: due.nextDueMileage != null ? String(due.nextDueMileage) : null,
              initialServiceRequired: false,
            })
            .where(and(eq(planItems.id, plan.id), currentRecord(planItems)));
        }
      }
    }
    for (const part of body.parts ?? []) {
      await db().insert(serviceRecordParts).values({
        id: part.id ?? newId(),
        serviceRecordId: body.id,
        partId: part.part_id,
        name: part.name,
      });
    }
    if (body.odometer != null && body.odometer > reqNum(vehicle.mileage)) {
      await db().update(vehicles).set({ mileage: String(body.odometer), updatedAt: new Date() }).where(eq(vehicles.id, vehicleId));
      await fanOutVehicleChange(db(), { vehicleId, entityType: "vehicle", entityId: vehicleId, op: "upsert", payload: { id: vehicleId, mileage: body.odometer, name: vehicle.name } });
    }
    const payload = await loadService(db(), body.id);
    await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId, entityType: "service_record", entityId: body.id, op: "upsert", payload });
    reply.code(201); return payload;
  });

  app.get("/service-records/:serviceRecordId", async (request) => {
    await guard(request);
    requireOwner(request);
    const { serviceRecordId } = request.params as { serviceRecordId: string };
    const payload = await loadService(db(), serviceRecordId);
    if (!payload) throw new AppError(404, "not_found", "Service record not found");
    await getAccessibleVehicle(db(), uid(request), payload.vehicle_id, "drive_only", true);
    return payload;
  });

  app.patch("/service-records/:serviceRecordId", async (request) => {
    await guard(request);
    requireOwner(request);
    const { serviceRecordId } = request.params as { serviceRecordId: string };
    const existing = await loadService(db(), serviceRecordId);
    if (!existing) throw new AppError(404, "not_found", "Service record not found");
    await loadServiceRecordFor(db(), uid(request), serviceRecordId, "write");
    const body = serviceBody.partial().parse(request.body ?? {});
    if (body.is_reading !== undefined && body.is_reading !== existing.is_reading) {
      throw new AppError(422, "invalid_reading", "The record type cannot change");
    }
    if (existing.is_reading || body.items !== undefined) {
      validateServiceContents({ ...existing, ...body });
    }
    const historicalPlanIds = new Set(existing.items.map((item) => item.plan_item_id));
    for (const item of body.items ?? existing.items) if (item.plan_item_id) {
      const [plan] = await db().select().from(planItems).where(and(eq(planItems.id, item.plan_item_id), eq(planItems.vehicleId, existing.vehicle_id), currentRecord(planItems)));
      if (!plan && historicalPlanIds.has(item.plan_item_id)) continue;
      if (!plan) throw new AppError(422, "invalid_plan_item", "Reminder must belong to this vehicle");
      const mileage = body.odometer !== undefined ? body.odometer : existing.odometer;
      if (plan.intervalDistance && mileage == null) throw new AppError(422, "odometer_required", "Distance repetition requires the service odometer reading");
    }
    await db()
      .update(serviceRecords)
      .set({
        currency: existing.is_reading ? undefined : (request.body as {currency?: string}).currency,
        ...(body.title !== undefined ? { title: body.title } : {}),
        ...(body.serviced_on ? { servicedOn: body.serviced_on } : {}),
        ...(body.odometer !== undefined ? { odometer: body.odometer == null ? null : String(body.odometer) } : {}),
        ...(body.total_cost !== undefined ? { totalCost: String(body.total_cost) } : {}),
        ...(body.workshop_name !== undefined ? { workshopName: body.workshop_name } : {}),
        ...(body.notes !== undefined ? { notes: body.notes } : {}),
        ...(body.receipt_media_id !== undefined ? { receiptMediaId: body.receipt_media_id } : {}),
      })
      .where(and(eq(serviceRecords.id, serviceRecordId), currentRecord(serviceRecords)));
    if (body.items !== undefined) {
      await db().delete(serviceRecordItems).where(eq(serviceRecordItems.serviceRecordId, serviceRecordId));
      for (const item of body.items) {
        await db().insert(serviceRecordItems).values({
          id: item.id ?? newId(),
          serviceRecordId,
          planItemId: item.plan_item_id ?? null,
          name: item.name,
          lineCost: item.line_cost != null ? String(item.line_cost) : null,
        });
      }
    }
    if (body.parts !== undefined) {
      await db().delete(serviceRecordParts).where(eq(serviceRecordParts.serviceRecordId, serviceRecordId));
      for (const part of body.parts) {
        await db().insert(serviceRecordParts).values({
          id: part.id ?? newId(),
          serviceRecordId,
          partId: part.part_id,
          name: part.name,
        });
      }
    }
    if (body.odometer !== undefined && body.odometer != null) {
      const [vehicle] = await db().select({ mileage: vehicles.mileage, name: vehicles.name }).from(vehicles).where(eq(vehicles.id, existing.vehicle_id)).limit(1);
      if (vehicle && body.odometer > reqNum(vehicle.mileage)) {
        await db().update(vehicles).set({ mileage: String(body.odometer), updatedAt: new Date() }).where(eq(vehicles.id, existing.vehicle_id));
        await fanOutVehicleChange(db(), { vehicleId: existing.vehicle_id, entityType: "vehicle", entityId: existing.vehicle_id, op: "upsert", payload: { id: existing.vehicle_id, mileage: body.odometer, name: vehicle.name } });
      }
    }
    const payload = await loadService(db(), serviceRecordId);
    await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: existing.vehicle_id, entityType: "service_record", entityId: serviceRecordId, op: "upsert", payload });
    return payload;
  });

  app.get("/vehicles/:vehicleId/parts", async (request) => {
    await guard(request);
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    await getAccessibleVehicle(db(), uid(request), vehicleId, "drive_only", true);
    const items = await db().select().from(parts).where(and(eq(parts.vehicleId, vehicleId), currentRecord(parts))).orderBy(asc(parts.name));
    return {
      items: items.map((p) => ({
        id: p.id,
        vehicle_id: p.vehicleId,
        name: p.name,
        brand: p.brand,
        part_number: p.partNumber,
        notes: p.notes,
      })),
    };
  });

  app.post("/vehicles/:vehicleId/parts", async (request, reply) => {
    await guard(request);
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    await getAccessibleVehicle(db(), uid(request), vehicleId, "full");
    const body = z.object({
      id: uuid,
      name: z.string().min(1),
      brand: z.string().optional().nullable(),
      part_number: z.string().optional().nullable(),
      notes: z.string().optional().nullable(),
    }).parse(request.body);
    const [existing] = await db().select().from(parts).where(and(eq(parts.id, body.id), currentRecord(parts))).limit(1);
    if (existing) {
      reply.code(201); return publicPart(existing);
    }
    const [row] = await db()
      .insert(parts)
      .values({
        id: body.id,
        vehicleId,
        name: body.name,
        brand: body.brand ?? null,
        partNumber: body.part_number ?? null,
        notes: body.notes ?? null,
        createdBy: reviewAuthor.getStore() ?? uid(request),
      })
      .returning();
    const payload = publicPart(row);
    await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: row.vehicleId, entityType: "part", entityId: row.id, op: "upsert", payload });
    reply.code(201); return payload;
  });

  app.patch("/parts/:partId", async (request) => {
    await guard(request);
    requireOwner(request);
    const { partId } = request.params as { partId: string };
    await loadPartFor(db(), uid(request), partId, "write");
    const body = z.object({
      name: z.string().optional(),
      brand: z.string().optional().nullable(),
      part_number: z.string().optional().nullable(),
      notes: z.string().optional().nullable(),
    }).parse(request.body ?? {});
    const [updated] = await db()
      .update(parts)
      .set({
        ...(body.name !== undefined ? { name: body.name } : {}),
        ...(body.brand !== undefined ? { brand: body.brand } : {}),
        ...(body.part_number !== undefined ? { partNumber: body.part_number } : {}),
        ...(body.notes !== undefined ? { notes: body.notes } : {}),
      })
      .where(and(eq(parts.id, partId), currentRecord(parts)))
      .returning();
    const payload = publicPart(updated);
    await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: updated.vehicleId, entityType: "part", entityId: updated.id, op: "upsert", payload });
    return payload;
  });

  const publicFuelType = (row: typeof fuelTypes.$inferSelect) => ({
    id: row.id,
    user_id: row.userId,
    name: row.name,
    kind: row.kind,
    unit: row.unit,
  });

  app.get("/fuel-types", async (request) => {
    requireOwner(request);
    const items = await db().select().from(fuelTypes).where(eq(fuelTypes.userId, uid(request)));
    return { items: items.map(publicFuelType) };
  });

  app.post("/fuel-types", async (request, reply) => {
    requireOwner(request);
    const body = z.object({
      id: uuid,
      name: z.string().min(1),
      kind: z.enum(["liquid", "electric"]),
      unit: z.string().min(1),
    }).parse(request.body);
    const [existing] = await db().select().from(fuelTypes).where(eq(fuelTypes.id, body.id)).limit(1);
    if (existing) { reply.code(201); return publicFuelType(existing); }
    const clash = await db().select().from(fuelTypes).where(eq(fuelTypes.userId, uid(request)));
    const matching = clash.find((t) => t.name.toLowerCase() === body.name.toLowerCase());
    if (matching) {
      throw new AppError(409, "name_taken", "Fuel type name already exists", {
        existing_fuel_type: publicFuelType(matching),
      });
    }
    const [row] = await db()
      .insert(fuelTypes)
      .values({ id: body.id, userId: uid(request), name: body.name, kind: body.kind, unit: body.unit })
      .returning();
    const payload = publicFuelType(row);
    await recordChange(db(), { userId: uid(request), entityType: "fuel_type", entityId: row.id, op: "upsert", payload });
    reply.code(201); return payload;
  });

  app.patch("/fuel-types/:fuelTypeId", async (request) => {
    requireOwner(request);
    const { fuelTypeId } = request.params as { fuelTypeId: string };
    const [row] = await db().select().from(fuelTypes).where(eq(fuelTypes.id, fuelTypeId)).limit(1);
    if (!row || row.userId !== uid(request)) throw new AppError(404, "not_found", "Fuel type not found");
    const body = z.object({
      name: z.string().optional(),
      kind: z.enum(["liquid", "electric"]).optional(),
      unit: z.string().optional(),
    }).parse(request.body ?? {});
    const [updated] = await db()
      .update(fuelTypes)
      .set({
        ...(body.name !== undefined ? { name: body.name } : {}),
        ...(body.kind !== undefined ? { kind: body.kind } : {}),
        ...(body.unit !== undefined ? { unit: body.unit } : {}),
      })
      .where(eq(fuelTypes.id, fuelTypeId))
      .returning();
    const payload = publicFuelType(updated);
    await recordChange(db(), { userId: uid(request), entityType: "fuel_type", entityId: updated.id, op: "upsert", payload });
    return payload;
  });

  app.get("/vehicles/:vehicleId/fuel-logs", async (request) => {
    await guard(request);
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    await getAccessibleVehicle(db(), uid(request), vehicleId, "drive_only", true);
    const q = request.query as { fuel_type_id?: string; month?: string };
    let rows = await db().select().from(fuelLogs).where(and(eq(fuelLogs.vehicleId, vehicleId), currentRecord(fuelLogs))).orderBy(desc(fuelLogs.loggedOn));
    if (q.fuel_type_id) rows = rows.filter((r) => r.fuelTypeId === q.fuel_type_id);
    if (q.month === "this_month") {
      const prefix = new Date().toISOString().slice(0, 7);
      rows = rows.filter((r) => dateOnly(r.loggedOn)?.startsWith(prefix));
    }
    return { items: rows.map(publicFuelLog) };
  });

  app.post("/vehicles/:vehicleId/fuel-logs", async (request, reply) => {
    await guard(request);
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    const vehicle = await getAccessibleVehicle(db(), uid(request), vehicleId, "full");
    const body = z.object({
      id: uuid,
      fuel_type_id: uuid,
      logged_on: z.string(),
      amount: z.number().positive(),
      cost: z.number().min(0),
      battery_level: z.number().int().min(0).max(100).nullable().optional(),
      battery_level_before: z.number().int().min(0).max(100).nullable().optional(),
      fill_status: z.enum(["full", "partial", "unknown"]).default("unknown"),
      odometer: z.number().min(0).max(999999).optional().nullable(),
    }).parse(request.body);
    if (body.logged_on.slice(0, 10) > new Date().toISOString().slice(0, 10)) {
      throw new AppError(422, "invalid_date", "Date cannot be in the future");
    }
    const [existing] = await db().select().from(fuelLogs).where(and(eq(fuelLogs.id, body.id), currentRecord(fuelLogs))).limit(1);
    if (existing) { reply.code(201); return publicFuelLog(existing); }
    const [ft] = await db().select().from(fuelTypes).where(eq(fuelTypes.id, body.fuel_type_id)).limit(1);
    if (!ft || ft.userId !== (reviewAuthor.getStore() ?? uid(request))) throw new AppError(422, "invalid_fuel_type", "Unknown fuel type");
    const kind = vehicle.fuelType === "electric" || (vehicle.fuelType === "hybrid_plugin" && ft.kind === "electric") ? "charge" : "refuel";
    if (kind === "charge" && ft.kind !== "electric") {
      throw new AppError(422, "invalid_fuel_type", "Electric vehicles log charge types");
    }
    if (kind === "refuel" && ft.kind !== "liquid") {
      throw new AppError(422, "invalid_fuel_type", "Petrol and hybrid vehicles log liquid types");
    }
    if (!organizationScoped && body.odometer != null && body.odometer < reqNum(vehicle.mileage)) {
      throw new AppError(422, "mileage_decrease", "Fuel odometer cannot be below vehicle mileage");
    }
    if (kind === "charge") validateBatteryRange(body.battery_level_before, body.battery_level);
    const [row] = await db()
      .insert(fuelLogs)
      .values({
        currency: (request.body as {currency:string}).currency,
        id: body.id,
        userId: reviewAuthor.getStore() ?? uid(request),
        vehicleId,
        kind,
        batteryLevelBefore: kind === "charge" ? body.battery_level_before ?? null : null,
        batteryLevel: kind === "charge" ? body.battery_level ?? null : null,
        fillStatus: kind === "charge" ? "unknown" : body.fill_status,
        fuelTypeId: ft.id,
        fuelTypeName: ft.name,
        unit: ft.unit,
        loggedOn: body.logged_on,
        amount: String(body.amount),
        cost: String(body.cost),
        odometer: body.odometer != null ? String(body.odometer) : null,
      })
      .returning();
    if (body.odometer != null && body.odometer > reqNum(vehicle.mileage)) {
      await db().update(vehicles).set({ mileage: String(body.odometer), updatedAt: new Date() }).where(eq(vehicles.id, vehicleId));
      await fanOutVehicleChange(db(), { vehicleId, entityType: "vehicle", entityId: vehicleId, op: "upsert", payload: { id: vehicleId, mileage: body.odometer, name: vehicle.name } });
    }
    const payload = publicFuelLog(row);
    await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId, entityType: "fuel_log", entityId: row.id, op: "upsert", payload });
    reply.code(201); return payload;
  });

  app.get("/fuel-logs/:fuelLogId", async (request) => {
    await guard(request);
    requireOwner(request);
    const { fuelLogId } = request.params as { fuelLogId: string };
    const row = await loadFuelLogFor(db(), uid(request), fuelLogId, "read");
    return publicFuelLog(row);
  });

  app.patch("/fuel-logs/:fuelLogId", async (request) => {
    await guard(request);
    requireOwner(request);
    const { fuelLogId } = request.params as { fuelLogId: string };
    const row = await loadFuelLogFor(db(), uid(request), fuelLogId, "write");
    const body = z.object({
      fuel_type_id: uuid.optional(),
      logged_on: z.string().optional(),
      amount: z.number().optional(),
      cost: z.number().optional(),
      battery_level: z.number().int().min(0).max(100).nullable().optional(),
      battery_level_before: z.number().int().min(0).max(100).nullable().optional(),
      fill_status: z.enum(["full", "partial", "unknown"]).optional(),
      odometer: z.number().min(0).max(999999).optional().nullable(),
    }).parse(request.body ?? {});
    if (row.kind === "charge") {
      validateBatteryRange(
        body.battery_level_before === undefined ? row.batteryLevelBefore : body.battery_level_before,
        body.battery_level === undefined ? row.batteryLevel : body.battery_level,
      );
    }
    let fuelTypeName = row.fuelTypeName;
    let unit = row.unit;
    let fuelTypeId = row.fuelTypeId;
    if (body.fuel_type_id) {
      const [ft] = await db().select().from(fuelTypes).where(eq(fuelTypes.id, body.fuel_type_id)).limit(1);
      if (!ft || (ft.userId !== (reviewAuthor.getStore() ?? uid(request)) && ft.id !== row.fuelTypeId)) throw new AppError(422, "invalid_fuel_type", "Unknown fuel type");
      fuelTypeName = ft.name;
      unit = ft.unit;
      fuelTypeId = ft.id;
    }
    const [updated] = await db()
      .update(fuelLogs)
      .set({
        currency: (request.body as {currency?: string}).currency,
        ...(body.logged_on ? { loggedOn: body.logged_on } : {}),
        ...(body.amount !== undefined ? { amount: String(body.amount) } : {}),
        ...(body.cost !== undefined ? { cost: String(body.cost) } : {}),
        ...(body.battery_level_before !== undefined ? { batteryLevelBefore: row.kind === "charge" ? body.battery_level_before : null } : {}),
        ...(body.battery_level !== undefined ? { batteryLevel: row.kind === "charge" ? body.battery_level : null } : {}),
        ...(body.fill_status !== undefined ? { fillStatus: row.kind === "charge" ? "unknown" : body.fill_status } : {}),
        ...(body.odometer !== undefined ? { odometer: body.odometer != null ? String(body.odometer) : null } : {}),
        fuelTypeId,
        fuelTypeName,
        unit,
      })
      .where(and(eq(fuelLogs.id, fuelLogId), currentRecord(fuelLogs)))
      .returning();
    if (body.odometer != null) {
      const [vehicle] = await db().select({ mileage: vehicles.mileage, name: vehicles.name }).from(vehicles).where(eq(vehicles.id, row.vehicleId)).limit(1);
      if (body.odometer > reqNum(vehicle?.mileage ?? 0)) {
        await db().update(vehicles).set({ mileage: String(body.odometer), updatedAt: new Date() }).where(eq(vehicles.id, row.vehicleId));
        await fanOutVehicleChange(db(), { vehicleId: row.vehicleId, entityType: "vehicle", entityId: row.vehicleId, op: "upsert", payload: { id: row.vehicleId, mileage: body.odometer, name: vehicle?.name } });
      }
    }
    const payload = publicFuelLog(updated);
    await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: row.vehicleId, entityType: "fuel_log", entityId: updated.id, op: "upsert", payload });
    return payload;
  });

  const documentLinkBody = z.array(z.object({ kind: z.enum(["service_record", "fuel_log", "expense"]), record_id: uuid })).max(100);
  type DocumentLinkInput = z.infer<typeof documentLinkBody>[number];
  async function checkLink(request: FastifyRequest, vehicleId: string, link: DocumentLinkInput) {
    if (link.kind === "expense") {
      const expense = await loadExpenseFor(db(), uid(request), link.record_id, "write");
      if (expense.vehicleId !== vehicleId) throw new AppError(422, "invalid_attachment", "Attachments must belong to the same vehicle");
      return expense;
    }
    const record = link.kind === "service_record"
      ? await loadServiceRecordFor(db(), uid(request), link.record_id, "write")
      : await loadFuelLogFor(db(), uid(request), link.record_id, "write");
    if (record.vehicleId !== vehicleId) throw new AppError(422, "invalid_attachment", "Attachments must belong to the same vehicle");
  }
  async function assertIndependentExpense(expense: typeof expenses.$inferSelect) {
    if (!expense.sourceId && !expense.sourceKind) {
      // Personal logs create the expense with the source ID but without source metadata.
      const [source] = await db().select({ id: serviceRecords.id }).from(serviceRecords)
        .where(and(eq(serviceRecords.id, expense.id), eq(serviceRecords.vehicleId, expense.vehicleId), currentRecord(serviceRecords)))
        .unionAll(db().select({ id: fuelLogs.id }).from(fuelLogs)
          .where(and(eq(fuelLogs.id, expense.id), eq(fuelLogs.vehicleId, expense.vehicleId), currentRecord(fuelLogs))));
      if (!source) return;
    }
    throw new AppError(409, "derived_expense", "Attach the receipt to the source service or fuel log");
  }
  async function expenseDocument(expenseId: string) {
    const [link] = await db().select({ id: documentLinks.documentId }).from(documentLinks)
      .where(eq(documentLinks.expenseId, expenseId));
    return link?.id;
  }
  async function replaceDocumentLinks(request: FastifyRequest, documentId: string, vehicleId: string, next: DocumentLinkInput[]) {
    const current = await db().select().from(documentLinks).where(eq(documentLinks.documentId, documentId));
    const key = (link: DocumentLinkInput) => `${link.kind}:${link.record_id}`;
    const before = new Set(current.map(link => key(publicDocumentLink(link)))), after = new Set(next.map(key));
    for (const link of current) {
      const entry = publicDocumentLink(link);
      if (after.has(key(entry))) continue;
      await checkLink(request, vehicleId, entry);
      await db().delete(documentLinks).where(eq(documentLinks.id, link.id));
    }
    for (const link of next) if (!before.has(key(link))) {
      const expense = await checkLink(request, vehicleId, link);
      if (expense) await assertIndependentExpense(expense);
      if (expense && (expense.receiptMediaId || await expenseDocument(expense.id))) {
        throw new AppError(409, "receipt_exists", "Remove the current expense receipt first");
      }
      await db().insert(documentLinks).values({ id: newId(), documentId,
        expenseId: expense?.id ?? null,
        serviceRecordId: link.kind === "service_record" ? link.record_id : null,
        fuelLogId: link.kind === "fuel_log" ? link.record_id : null });
      before.add(key(link));
    }
  }

  app.get("/vehicles/:vehicleId/documents", async (request) => {
    await guard(request);
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    await getAccessibleVehicle(db(), uid(request), vehicleId, "drive_only", true);
    const category = (request.query as { category?: string }).category;
    let rows = await db().select().from(documents).where(and(eq(documents.vehicleId, vehicleId), currentRecord(documents)));
    if (category) rows = rows.filter((r) => r.category === category);
    return { items: await Promise.all(rows.map(row => publicDoc(db(), row))) };
  });

  app.post("/vehicles/:vehicleId/documents", async (request, reply) => {
    await guard(request);
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    await getAccessibleVehicle(db(), uid(request), vehicleId, "full");
    if (!organizationScoped && await getVehicleAccessLevel(db(), uid(request), vehicleId) !== "owner") throw new AppError(403, "insufficient_permission", "Only the owner can upload documents");
    const body = z.object({
      id: uuid,
      name: z.string().min(1).max(120),
      category: z.enum(["insurance", "registration", "invoice", "warranty", "receipt", "other"]),
      notes: z.string().optional().nullable(),
      expires_on: z.string().regex(/^\d{4}-\d{2}-\d{2}$/).optional().nullable(),
      media_id: uuid.optional().nullable(),
      links: documentLinkBody.optional(),
    }).parse(request.body);
    const [existing] = await db().select().from(documents).where(and(eq(documents.id, body.id), currentRecord(documents))).limit(1);
    if (existing) {
      if (existing.vehicleId !== vehicleId) throw new AppError(409, "id_conflict", "Document ID already exists");
      await loadDocumentFor(db(), uid(request), existing.id, "write");
      reply.code(201); return publicDoc(db(), existing);
    }
    if (body.media_id) await assertDocumentMedia(db(), body.media_id, vehicleId);
    const [row] = await db()
      .insert(documents)
      .values({
        id: body.id,
        vehicleId,
        name: body.name,
        category: body.category,
        notes: body.notes ?? null,
        expiresOn: body.expires_on ?? null,
        mediaId: body.media_id ?? null,
        createdBy: reviewAuthor.getStore() ?? uid(request),
      })
      .returning();
    if (body.links) await replaceDocumentLinks(request, row.id, vehicleId, body.links);
    const payload = await publicDoc(db(), row);
    await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId, entityType: "document", entityId: row.id, op: "upsert", payload });
    reply.code(201); return payload;
  });

  app.get("/documents/:documentId", async (request) => {
    await guard(request);
    requireOwner(request);
    const { documentId } = request.params as { documentId: string };
    const [row] = await db().select().from(documents).where(and(eq(documents.id, documentId), currentRecord(documents))).limit(1);
    if (!row) throw new AppError(404, "not_found", "Document not found");
    await getAccessibleVehicle(db(), uid(request), row.vehicleId, "drive_only", true);
    return await publicDoc(db(), row);
  });

  app.patch("/documents/:documentId", async (request) => {
    await guard(request);
    requireOwner(request);
    const { documentId } = request.params as { documentId: string };
    await loadDocumentFor(db(), uid(request), documentId, "write");
    const [row] = await db().select().from(documents).where(and(eq(documents.id, documentId), currentRecord(documents))).limit(1);
    if (!row) throw new AppError(404, "not_found", "Document not found");
    const body = z.object({
      name: z.string().trim().min(1).max(120).optional(),
      category: z.enum(["insurance", "registration", "invoice", "warranty", "receipt", "other"]).optional(),
      notes: z.string().optional().nullable(),
      expires_on: z.string().regex(/^\d{4}-\d{2}-\d{2}$/).optional().nullable(),
      media_id: uuid.optional().nullable(),
      links: documentLinkBody.optional(),
    }).parse(request.body ?? {});
    if (body.media_id) await assertDocumentMedia(db(), body.media_id, row.vehicleId);
    const [updated] = await db()
      .update(documents)
      .set({
        name: body.name ?? row.name,
        ...(body.category !== undefined ? { category: body.category } : {}),
        ...(body.notes !== undefined ? { notes: body.notes } : {}),
        ...(body.expires_on !== undefined ? { expiresOn: body.expires_on } : {}),
        ...(body.media_id !== undefined ? { mediaId: body.media_id } : {}),
      })
      .where(and(eq(documents.id, documentId), currentRecord(documents)))
      .returning();
    if (body.links) await replaceDocumentLinks(request, updated.id, row.vehicleId, body.links);
    if (row.mediaId && updated.mediaId !== row.mediaId) {
      // Storage refresh checks for other references after this transaction commits.
      await db().insert(mediaCleanup).values({ mediaId: row.mediaId }).onConflictDoNothing();
    }
    const payload = await publicDoc(db(), updated);
    await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: row.vehicleId, entityType: "document", entityId: updated.id, op: "upsert", payload });
    return payload;
  });

  app.delete("/documents/:documentId", async (request, reply) => {
    await guard(request);
    requireOwner(request);
    const { documentId } = request.params as { documentId: string };
    const [row] = await db().select().from(documents).where(and(eq(documents.id, documentId), currentRecord(documents))).limit(1);
    if (row) {
      await loadDocumentFor(db(), uid(request), documentId, "write");
      const linked = await publicDoc(db(), row);
      for (const link of linked.links) await checkLink(request, row.vehicleId, link);
      if (row.mediaId) {
        // Older clients stored a direct receipt pointer. Explicit file deletion
        // must clear that pointer as well as the new reusable links.
        const receipts = await db().select().from(serviceRecords).where(and(eq(serviceRecords.receiptMediaId, row.mediaId), currentRecord(serviceRecords)));
        for (const receipt of receipts) {
          await loadServiceRecordFor(db(), uid(request), receipt.id, "write");
          await db().update(serviceRecords).set({ receiptMediaId: null }).where(and(eq(serviceRecords.id, receipt.id), currentRecord(serviceRecords)));
          await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: receipt.vehicleId,
            entityType: "service_record", entityId: receipt.id, op: "upsert", payload: await loadService(db(), receipt.id) });
        }
        const expenseReceipts = await db().select().from(expenses).where(and(eq(expenses.receiptMediaId, row.mediaId), currentRecord(expenses)));
        for (const expense of expenseReceipts) {
          await loadExpenseFor(db(), uid(request), expense.id, "write");
          await db().update(expenses).set({ receiptMediaId: null }).where(and(eq(expenses.id, expense.id), currentRecord(expenses)));
          await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: expense.vehicleId,
            entityType: "expense", entityId: expense.id, op: "upsert", payload: await publicExpense(db(), expense.id) });
        }
        await db().insert(mediaCleanup).values({ mediaId: row.mediaId }).onConflictDoNothing();
      }
      await db().delete(documents).where(and(eq(documents.id, documentId), currentRecord(documents)));
      if (row.mediaId) {
        try { await deleteUnreferencedMedia(db(), app.media, row.mediaId); }
        catch (error) { app.log.warn({ err: error }, "Document file cleanup pending; storage remains charged"); }
      }
      await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: row.vehicleId, entityType: "document", entityId: documentId, op: "delete", payload: { id: documentId } });
    }
    reply.code(204); return null;
  });

  const expenseBody = z.object({
    id: uuid,
    category: z.enum(["fuel", "maintenance", "insurance", "parking", "tolls", "parts", "other"]),
    amount: z.number().min(0.01).max(999999.99),
    incurred_on: z.string(),
    notes: z.string().max(500).optional().nullable(),
    receipt_media_id: uuid.optional().nullable(),
    parts: z.array(z.object({ part_id: uuid, name: z.string(), id: uuid.optional() })).max(100).optional(),
  });

  app.get("/vehicles/:vehicleId/expenses", async (request) => {
    await guard(request);
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    await getAccessibleVehicle(db(), uid(request), vehicleId, "drive_only", true);
    const category = (request.query as { category?: string }).category;
    let rows = await db().select().from(expenses).where(and(eq(expenses.vehicleId, vehicleId), currentRecord(expenses))).orderBy(desc(expenses.incurredOn));
    if (category) rows = rows.filter((r) => r.category === category);
    const items = [];
    for (const row of rows) items.push(await publicExpense(db(), row.id));
    return { items };
  });

  app.post("/vehicles/:vehicleId/expenses", async (request, reply) => {
    await guard(request);
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    await getAccessibleVehicle(db(), uid(request), vehicleId, "full");
    const body = expenseBody.parse(request.body);
    const [existing] = await db().select().from(expenses).where(and(eq(expenses.id, body.id), currentRecord(expenses))).limit(1);
    if (existing) { reply.code(201); return await publicExpense(db(), existing.id); }
    await db().insert(expenses).values({
      currency: (request.body as {currency:string}).currency,
      id: body.id,
      vehicleId,
      category: body.category,
      amount: String(body.amount),
      incurredOn: body.incurred_on,
      notes: body.notes ?? null,
      receiptMediaId: body.receipt_media_id ?? null,
      createdBy: reviewAuthor.getStore() ?? uid(request),
    });
    for (const part of body.parts ?? []) {
      await db().insert(expenseParts).values({
        id: part.id ?? newId(),
        expenseId: body.id,
        partId: part.part_id,
        name: part.name,
      });
    }
    const payload = await publicExpense(db(), body.id);
    await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId, entityType: "expense", entityId: body.id, op: "upsert", payload });
    reply.code(201); return payload;
  });

  app.get("/vehicles/:vehicleId/expenses/summary", async (request) => {
    await guard(request);
    requireOwner(request);
    const { vehicleId } = request.params as { vehicleId: string };
    await getAccessibleVehicle(db(), uid(request), vehicleId, "drive_only", true);
    const rows = await db().select().from(expenses).where(and(eq(expenses.vehicleId, vehicleId), currentRecord(expenses)));
    const prefix = new Date().toISOString().slice(0, 7);
    const total = rows.reduce((s, e) => s + reqNum(e.amount), 0);
    const thisMonth = rows.filter((e) => dateOnly(e.incurredOn)?.startsWith(prefix)).reduce((s, e) => s + reqNum(e.amount), 0);
    const byCat = new Map<string, number>();
    for (const e of rows) byCat.set(e.category, (byCat.get(e.category) ?? 0) + reqNum(e.amount));
    return {
      this_month: thisMonth,
      total,
      by_category: [...byCat.entries()].map(([category, amount]) => ({
        category,
        amount,
        percent: total ? (amount / total) * 100 : 0,
      })),
    };
  });

  app.patch("/expenses/:expenseId", async (request) => {
    await guard(request);
    requireOwner(request);
    const { expenseId } = request.params as { expenseId: string };
    await loadExpenseFor(db(), uid(request), expenseId, "write");
    const current = await publicExpense(db(), expenseId);
    if (!current) throw new AppError(404, "not_found", "Expense not found");
    const body = expenseBody.partial().parse(request.body ?? {});
    if (body.receipt_media_id && await expenseDocument(expenseId)) {
      throw new AppError(409, "receipt_exists", "Remove the linked expense receipt first");
    }
    await db()
      .update(expenses)
      .set({
        currency: (request.body as {currency?: string}).currency,
        ...(body.category ? { category: body.category } : {}),
        ...(body.amount !== undefined ? { amount: String(body.amount) } : {}),
        ...(body.incurred_on ? { incurredOn: body.incurred_on } : {}),
        ...(body.notes !== undefined ? { notes: body.notes } : {}),
        ...(body.receipt_media_id !== undefined ? { receiptMediaId: body.receipt_media_id } : {}),
      })
      .where(and(eq(expenses.id, expenseId), currentRecord(expenses)));
    if (body.parts !== undefined) {
      await db().delete(expenseParts).where(eq(expenseParts.expenseId, expenseId));
      for (const part of body.parts) {
        await db().insert(expenseParts).values({
          id: part.id ?? newId(),
          expenseId,
          partId: part.part_id,
          name: part.name,
        });
      }
    }
    const payload = await publicExpense(db(), expenseId);
    await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: current.vehicle_id, entityType: "expense", entityId: expenseId, op: "upsert", payload });
    return payload;
  });

  app.delete("/expenses/:expenseId", async (request, reply) => {
    await guard(request);
    requireOwner(request);
    const { expenseId } = request.params as { expenseId: string };
    const current = await publicExpense(db(), expenseId);
    if (current) {
      await loadExpenseFor(db(), uid(request), expenseId, "write");
      await db().delete(expenseParts).where(eq(expenseParts.expenseId, expenseId));
      const documentId = await expenseDocument(expenseId);
      await db().delete(expenses).where(and(eq(expenses.id, expenseId), currentRecord(expenses)));
      if (documentId && !organizationScoped) {
        const [doc] = await db().select().from(documents).where(and(eq(documents.id, documentId), currentRecord(documents)));
        if (doc) await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: doc.vehicleId,
          entityType: "document", entityId: doc.id, op: "upsert", payload: await publicDoc(db(), doc) });
      }
      await recordVehicleScopedChange(db(), { actorUserId: uid(request), vehicleId: current.vehicle_id, entityType: "expense", entityId: expenseId, op: "delete", payload: { id: expenseId } });
    }
    reply.code(204); return null;
  });

  app.get("/notifications", async (request) => {
    requireOwner(request);
    const rows = await db()
      .select({ notification: notificationFeed })
      .from(notificationFeed)
      .leftJoin(vehicles, eq(vehicles.id, notificationFeed.vehicleId))
      .where(and(eq(notificationFeed.userId, uid(request)), or(isNull(notificationFeed.vehicleId), eq(vehicles.archived, false))))
      .orderBy(desc(notificationFeed.createdAt));
    return {
      items: rows.map(({ notification: n }) => ({
        id: n.id,
        vehicle_id: n.vehicleId,
        plan_item_id: n.planItemId,
        title: n.title,
        body: n.body,
        status: n.status,
        due_reason: n.dueReason,
        created_at: n.createdAt.toISOString(),
      })),
    };
  });

  app.patch("/notifications/:notificationId", async (request) => {
    requireOwner(request);
    const { notificationId } = request.params as { notificationId: string };
    const body = z.object({ status: z.enum(["unread", "read", "done", "dismissed"]) }).parse(request.body ?? {});
    const [row] = await db().select().from(notificationFeed).where(eq(notificationFeed.id, notificationId)).limit(1);
    if (!row || row.userId !== uid(request)) throw new AppError(404, "not_found", "Notification not found");
    if (row.vehicleId) await getAccessibleVehicle(db(), uid(request), row.vehicleId, "drive_only");
    const [updated] = await db()
      .update(notificationFeed)
      .set({ status: body.status })
      .where(eq(notificationFeed.id, notificationId))
      .returning();
    const payload = {
      id: updated.id,
      vehicle_id: updated.vehicleId,
      plan_item_id: updated.planItemId,
      title: updated.title,
      body: updated.body,
      status: updated.status,
      due_reason: updated.dueReason,
      created_at: updated.createdAt.toISOString(),
    };
    await recordChange(db(), { userId: uid(request), entityType: "notification", entityId: updated.id, op: "upsert", payload });
    return payload;
  });
};
}
