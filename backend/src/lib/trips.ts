import { and, eq, gt, isNull, lt, or, sql } from "drizzle-orm";
import { z } from "zod";
import type { Db } from "../db/client.js";
import { driverAssignments, trips, users, vehicleOwnershipPeriods, vehicles } from "../db/schema.js";
import { recordChange } from "./dbx.js";
import { AppError } from "./errors.js";

const uuid = z.string().uuid();
const odometer = z.number().finite().min(0).max(60_000_000_000).multipleOf(0.1);
export const personalPurposes = ["personal", "business"] as const;
export const fleetPurposes = ["delivery", "client_visit", "inter_branch", "other"] as const;

const completion = z.object({
  id: uuid,
  destination: z.string().trim().min(1).max(200),
  purpose: z.enum([...personalPurposes, ...fleetPurposes]),
  billable: z.boolean().nullish(),
  started_at: z.string().datetime({ offset: true }),
  ended_at: z.string().datetime({ offset: true }),
  start_odometer: odometer,
  end_odometer: odometer,
  odometer_unit: z.enum(["mi", "km"]),
});

type Trip = typeof trips.$inferSelect;

export function publicTrip(row: Trip) {
  return {
    id: row.id, vehicle_id: row.vehicleId, created_by: row.createdBy,
    destination: row.destination, purpose: row.purpose, billable: row.billable,
    started_at: row.startedAt.toISOString(), ended_at: row.endedAt.toISOString(),
    start_odometer: Number(row.startOdometer), end_odometer: Number(row.endOdometer),
    odometer_unit: row.odometerUnit, revision: row.revision,
  };
}

export async function completeTrip(db: Db, input: {
  body: unknown; vehicle: typeof vehicles.$inferSelect; author: string; orgId?: string; reviewed: boolean;
}) {
  const body = completion.parse(input.body);
  const { vehicle, author, orgId, reviewed } = input;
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

  await db.select({ id: users.id }).from(users).where(eq(users.id, author)).for("update");
  const proposed = {
    id: body.id, vehicleId: vehicle.id, ownershipPeriodId: period.id, orgId: orgId ?? null,
    createdBy: author, destination: body.destination, purpose: body.purpose, billable: body.billable ?? null,
    startedAt, endedAt, startOdometer: String(body.start_odometer),
    endOdometer: String(body.end_odometer), odometerUnit: body.odometer_unit, revision: 1,
  };
  const duplicate = async () => {
    const [existing] = await db.select().from(trips).where(eq(trips.id, body.id));
    if (!existing) return null;
    if (existing.ownershipPeriodId !== period.id || existing.orgId !== proposed.orgId ||
        JSON.stringify(publicTrip(existing)) !== JSON.stringify(publicTrip(proposed))) {
      throw new AppError(409, "trip_id_conflict", "Trip ID already used");
    }
    return publicTrip(existing);
  };
  const existing = await duplicate();
  if (existing) return { payload: existing, mileageUpdate: undefined };
  const [overlap] = await db.select({ id: trips.id }).from(trips).where(and(
    lt(trips.startedAt, endedAt), gt(trips.endedAt, startedAt),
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

  const ending = body.odometer_unit === vehicle.mileageUnit ? body.end_odometer
    : vehicle.mileageUnit === "km" ? body.end_odometer * 1.609344 : body.end_odometer / 1.609344;
  const [updated] = await db.update(vehicles).set({ mileage: sql`greatest(${vehicles.mileage}, round(${ending}::numeric, 1))`, updatedAt: new Date() })
    .where(and(eq(vehicles.id, vehicle.id), sql`${vehicles.mileage} < round(${ending}::numeric, 1)`)).returning();
  const payload = publicTrip(row);
  if (!orgId) {
    await recordChange(db, { userId: author, entityType: "trip", entityId: row.id, op: "upsert", payload });
  }
  return { payload, mileageUpdate: updated };
}
