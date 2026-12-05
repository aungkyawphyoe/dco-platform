import { and, eq, gt, isNull, lt, ne, or, sql } from "drizzle-orm";
import { z } from "zod";
import type { Db } from "../db/client.js";
import { driverAssignments, routeRuns, tripAmendments, tripTrackBatches, tripTrackSummaries, trips, users, vehicleOwnershipPeriods, vehicles } from "../db/schema.js";
import { recordChange } from "./dbx.js";
import { isDeepStrictEqual } from "node:util";
import { expenseLinks, replaceTripExpenses, tripCosts } from "./trip-expenses.js";
import { AppError } from "./errors.js";

const uuid = z.string().uuid();
const odometer = z.number().finite().min(0).max(60_000_000_000).multipleOf(0.1);
export const personalPurposes = ["personal", "business"] as const;
export const fleetPurposes = ["delivery", "client_visit", "inter_branch", "other"] as const;

const completion = z.object({
  id: uuid,
  origin: z.string().trim().max(200).nullish(),
  driver_label: z.string().trim().max(120).nullish(),
  note: z.string().trim().max(1000).nullish(),
  destination: z.string().trim().min(1).max(200),
  purpose: z.enum([...personalPurposes, ...fleetPurposes]),
  billable: z.boolean().nullish(),
  started_at: z.string().datetime({ offset: true }),
  ended_at: z.string().datetime({ offset: true }),
  start_odometer: odometer,
  end_odometer: odometer,
  odometer_unit: z.enum(["mi", "km"]),
  route_run_id: uuid.nullish(),
  route_run_revision: z.number().int().positive().nullish(),
  expense_links: expenseLinks.optional(),
});

type Trip = typeof trips.$inferSelect;

export function publicTrip(row: Trip) {
  return {
    id: row.id, vehicle_id: row.vehicleId, created_by: row.createdBy,
    origin: row.origin,
    driver_label: row.driverLabel,
    note: row.note,
    destination: row.destination, purpose: row.purpose, billable: row.billable,
    started_at: row.startedAt.toISOString(), ended_at: row.endedAt.toISOString(),
    start_odometer: Number(row.startOdometer), end_odometer: Number(row.endOdometer),
    odometer_unit: row.odometerUnit, revision: row.revision,
    route_run_id: row.routeRunId, route_run_revision: row.routeRunRevision,
    voided_at: row.voidedAt?.toISOString() ?? null,
    admin_corrected_by: row.adminCorrectedBy,

  };
}

export async function tripDetail(db: Db, row: Trip) {
  return { ...publicTrip(row), expense_links: await tripCosts(db, [row.id]) };
}

export const tripPatch = z.object({
  operation_id: uuid,
  revision: z.number().int().positive(),
  origin: completion.shape.origin,
  driver_label: completion.shape.driver_label,
  note: completion.shape.note,
  destination: completion.shape.destination.optional(),
  purpose: completion.shape.purpose.optional(),
  billable: z.boolean().nullable().optional(),
  started_at: completion.shape.started_at.optional(),
  ended_at: completion.shape.ended_at.optional(),
  start_odometer: odometer.optional(),
  end_odometer: odometer.optional(),
  void: z.literal(true).optional(),
  reason: z.string().trim().min(1).max(500).optional(),
  expense_links: expenseLinks.optional(),
}).strict().superRefine((value, context) => {
  if (value.void && !value.reason) context.addIssue({ code: "custom", path: ["reason"], message: "Enter a void reason" });
  if (Object.keys(value).every(key => ["operation_id", "revision", "reason"].includes(key))) {
    context.addIssue({ code: "custom", message: "Choose a trip change" });
  }
});

export async function completeTrip(db: Db, input: {
  body: unknown; vehicle: typeof vehicles.$inferSelect; author: string; orgId?: string; reviewed: boolean;
}) {
  const body = completion.parse(input.body);
  const { vehicle, author, orgId, reviewed } = input;
  if (Boolean(body.route_run_id) !== Boolean(body.route_run_revision) || (body.route_run_id && !orgId)) {
    throw new AppError(422, "invalid_route_trip", "A route trip requires its published fleet assignment");
  }
  const startedAt = new Date(body.started_at);
  const endedAt = new Date(body.ended_at);
  const purposes: readonly string[] = orgId ? fleetPurposes : personalPurposes;
  if (!purposes.includes(body.purpose) || (!orgId && body.billable != null)) {
    throw new AppError(422, "invalid_trip_purpose", "Choose a purpose for this account");
  }
  if (endedAt <= startedAt || endedAt.getTime() > Date.now() + 5 * 60_000 || body.end_odometer < body.start_odometer) {
    throw new AppError(422, "invalid_trip_readings", "Check the trip times and odometer readings");
  }
  const [period] = await db.select().from(vehicleOwnershipPeriods).where(and(
    eq(vehicleOwnershipPeriods.vehicleId, vehicle.id), isNull(vehicleOwnershipPeriods.endedAt),
    orgId ? eq(vehicleOwnershipPeriods.orgId, orgId) : eq(vehicleOwnershipPeriods.userId, author),
  ));
  if (!period || (period.origin !== "legacy_baseline" && startedAt < period.startedAt)) {
    throw new AppError(409, "invalid_trip_ownership_period", "The trip falls outside the current ownership period");
  }
  if (orgId && !reviewed) {
    const [assignment] = await db.select({ id: driverAssignments.id }).from(driverAssignments).where(and(
      eq(driverAssignments.orgId, orgId), eq(driverAssignments.vehicleId, vehicle.id),
      eq(driverAssignments.driverId, author), eq(driverAssignments.status, "active"),
      sql`${driverAssignments.assignedAt} <= ${startedAt.toISOString()}`,
    )).for("update");
    if (!assignment) throw new AppError(403, "not_assigned_to_vehicle", "The trip falls outside your active assignment");
  }

  if (body.route_run_id && orgId) {
    const [run] = await db.select().from(routeRuns).where(and(eq(routeRuns.id, body.route_run_id),
      eq(routeRuns.orgId, orgId), eq(routeRuns.vehicleId, vehicle.id),
      eq(routeRuns.ownershipPeriodId, period.id))).for("update");
    if (!run || run.driverId !== author || run.revision !== body.route_run_revision ||
        !["published", "started"].includes(run.state)) {
      throw new AppError(409, "route_assignment_changed", "This route assignment changed");
    }
  }

  await db.select({ id: users.id }).from(users).where(eq(users.id, author)).for("update");
  const proposed = {
    id: body.id, vehicleId: vehicle.id, ownershipPeriodId: period.id, orgId: orgId ?? null,
    origin: body.origin ?? null,
    driverLabel: body.driver_label ?? null,
    note: body.note ?? null,
    createdBy: author, destination: body.destination, purpose: body.purpose, billable: body.billable ?? null,
    startedAt, endedAt, startOdometer: String(body.start_odometer),
    endOdometer: String(body.end_odometer), odometerUnit: body.odometer_unit, revision: 1,
    routeRunId: body.route_run_id ?? null, routeRunRevision: body.route_run_revision ?? null,
    voidedAt: null, adminCorrectedBy: null,
  };
  const duplicate = async () => {
    const [existing] = await db.select().from(trips).where(eq(trips.id, body.id));
    if (!existing) return null;
    if (existing.ownershipPeriodId !== period.id || existing.orgId !== proposed.orgId ||
        !isDeepStrictEqual(publicTrip(existing), publicTrip(proposed))) {
      throw new AppError(409, "trip_id_conflict", "Trip ID already used");
    }
    return tripDetail(db, existing);
  };
  const existing = await duplicate();
  if (existing) return { payload: existing, mileageUpdate: undefined };
  const [overlap] = await db.select({ id: trips.id }).from(trips).where(and(
    isNull(trips.voidedAt), lt(trips.startedAt, endedAt), gt(trips.endedAt, startedAt),
    or(eq(trips.ownershipPeriodId, period.id), and(eq(trips.createdBy, author),
      orgId ? eq(trips.orgId, orgId) : isNull(trips.orgId))),
  )).limit(1);
  if (overlap) throw new AppError(409, "trip_overlap", "This trip overlaps another recorded trip");
  const [row] = await db.insert(trips).values(proposed).onConflictDoNothing().returning();
  if (!row) {
    const prior = await duplicate();
    if (!prior) throw new Error("Trip insert returned no record");
    return { payload: prior, mileageUpdate: undefined };
  }

  if (body.expense_links) await replaceTripExpenses(db, row, author, false, body.expense_links);
  if (row.routeRunId) {
    await db.update(routeRuns).set({ state: "started" })
      .where(and(eq(routeRuns.id, row.routeRunId), eq(routeRuns.state, "published")));
  }
  return publishTrip(db, vehicle, row);
}

async function publishTrip(db: Db, vehicle: typeof vehicles.$inferSelect, row: Trip) {
  const reading = Number(row.endOdometer);
  const ending = row.odometerUnit === vehicle.mileageUnit ? reading
    : vehicle.mileageUnit === "km" ? reading * 1.609344 : reading / 1.609344;
  const [mileageUpdate] = row.voidedAt ? [] : await db.update(vehicles)
    .set({ mileage: sql`greatest(${vehicles.mileage}, round(${ending}::numeric, 1))`, updatedAt: new Date() })
    .where(and(eq(vehicles.id, vehicle.id), sql`${vehicles.mileage} < round(${ending}::numeric, 1)`)).returning();
  const payload = await tripDetail(db, row);
  if (!row.orgId) {
    await recordChange(db, { userId: row.createdBy, entityType: "trip", entityId: row.id, op: "upsert", payload });
  }
  return { payload, mileageUpdate };
}

export async function amendTrip(db: Db, input: {
  body: unknown; vehicle: typeof vehicles.$inferSelect; tripId: string; actor: string;
  orgId?: string; staff: boolean; reviewed: boolean;
}) {
  const change = tripPatch.parse(input.body);
  const { vehicle, tripId, actor, orgId, staff, reviewed } = input;
  const [trip] = await db.select().from(trips).where(and(eq(trips.id, tripId), eq(trips.vehicleId, vehicle.id),
    orgId ? eq(trips.orgId, orgId) : isNull(trips.orgId))).for("update");
  if (!trip || (!staff && trip.createdBy !== actor)) throw new AppError(404, "trip_not_found", "Trip not found");
  const [period] = await db.select().from(vehicleOwnershipPeriods)
    .where(and(eq(vehicleOwnershipPeriods.id, trip.ownershipPeriodId), isNull(vehicleOwnershipPeriods.endedAt)));
  if (!period) throw new AppError(409, "invalid_trip_ownership_period", "This trip belongs to a previous ownership period");
  const [prior] = await db.select().from(tripAmendments).where(eq(tripAmendments.id, change.operation_id));
  if (prior) {
    if (prior.actorId !== actor || prior.tripId !== trip.id || !isDeepStrictEqual(prior.request, change)) {
      throw new AppError(409, "operation_id_conflict", "Operation ID already used");
    }
    return { payload: await tripDetail(db, trip), mileageUpdate: undefined };
  }
  if (trip.voidedAt) throw new AppError(409, "trip_voided", "This trip has been voided");
  if (!staff && trip.adminCorrectedBy) throw new AppError(409, "admin_corrected", "Submit the change for Fleet Admin review");
  if (!reviewed && trip.revision !== change.revision) throw new AppError(409, "revision_conflict", "Refresh the trip before saving");
  const purpose = change.purpose ?? trip.purpose;
  const billable = change.billable === undefined ? trip.billable : change.billable;
  const allowed: readonly string[] = orgId ? fleetPurposes : personalPurposes;
  if (!allowed.includes(purpose) || (!orgId && billable != null)) {
    throw new AppError(422, "invalid_trip_purpose", "Choose a purpose for this account");
  }
  const startedAt = change.started_at ? new Date(change.started_at) : trip.startedAt;
  const endedAt = change.ended_at ? new Date(change.ended_at) : trip.endedAt;
  const startOdometer = change.start_odometer ?? Number(trip.startOdometer);
  const endOdometer = change.end_odometer ?? Number(trip.endOdometer);
  if (startedAt >= endedAt || endedAt.getTime() > Date.now() + 5 * 60_000 || endOdometer < startOdometer ||
      (period.origin !== "legacy_baseline" && startedAt < period.startedAt)) {
    throw new AppError(422, "invalid_trip_readings", "Check the trip times and odometer readings");
  }
  await db.select({ id: users.id }).from(users).where(eq(users.id, trip.createdBy)).for("update");
  if (!change.void) {
    const [overlap] = await db.select({ id: trips.id }).from(trips).where(and(ne(trips.id, trip.id), isNull(trips.voidedAt),
      lt(trips.startedAt, endedAt), gt(trips.endedAt, startedAt),
      or(eq(trips.ownershipPeriodId, trip.ownershipPeriodId), and(eq(trips.createdBy, trip.createdBy),
        orgId ? eq(trips.orgId, orgId) : isNull(trips.orgId))))).limit(1);
    if (overlap) throw new AppError(409, "trip_overlap", "This trip overlaps another recorded trip");
  }
  const snapshot = await tripDetail(db, trip);
  await db.insert(tripAmendments).values({ id: change.operation_id, tripId: trip.id, actorId: actor, request: change, prior: snapshot });
  await replaceTripExpensesIfChanged(db, trip, actor, staff, change);
  if (change.void) {
    await db.delete(tripTrackBatches).where(eq(tripTrackBatches.tripId, trip.id));
    await db.delete(tripTrackSummaries).where(eq(tripTrackSummaries.tripId, trip.id));
  }
  const [row] = await db.update(trips).set({
    purpose, billable, startedAt, endedAt, startOdometer: String(startOdometer), endOdometer: String(endOdometer),
    origin: change.origin === undefined ? trip.origin : change.origin,
    driverLabel: change.driver_label === undefined ? trip.driverLabel : change.driver_label,
    note: change.note === undefined ? trip.note : change.note,
    destination: change.destination ?? trip.destination, revision: trip.revision + 1,
    voidedAt: change.void ? new Date() : null, adminCorrectedBy: staff ? actor : trip.adminCorrectedBy,
  }).where(eq(trips.id, trip.id)).returning();
  return publishTrip(db, vehicle, row);
}

async function replaceTripExpensesIfChanged(db: Db, trip: Trip, actor: string, staff: boolean, change: z.infer<typeof tripPatch>) {
  if (change.void || change.expense_links) {
    await replaceTripExpenses(db, trip, actor, staff, change.void ? [] : change.expense_links ?? []);
  }
}
