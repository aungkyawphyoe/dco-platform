import { and, eq, inArray } from "drizzle-orm";
import { z } from "zod";
import type { Db } from "../db/client.js";
import { expenses, fuelLogs, tripExpenseLinks, trips } from "../db/schema.js";
import { AppError } from "./errors.js";

export const expenseLinks = z.array(z.object({
  kind: z.enum(["expense", "fuel_log"]), source_id: z.string().uuid(),
})).max(100);
type Link = z.infer<typeof expenseLinks>[number];
type Trip = typeof trips.$inferSelect;

export async function replaceTripExpenses(db: Db, trip: Trip, actor: string, staff: boolean, inputs: Link[]) {
  const keys = new Set<string>();
  for (const link of inputs) {
    const key = `${link.kind}:${link.source_id}`;
    if (keys.has(key)) throw new AppError(422, "duplicate_trip_expense", "An expense can be linked once");
    keys.add(key);
    const [prior] = await db.select().from(tripExpenseLinks).where(and(
      eq(tripExpenseLinks.kind, link.kind), eq(tripExpenseLinks.sourceId, link.source_id),
    ));
    if (prior?.tripId === trip.id) continue;
    if (prior) throw new AppError(409, "trip_expense_in_use", "The expense is linked to another trip");
    if (link.kind === "fuel_log") {
      const [row] = await db.select().from(fuelLogs).where(and(eq(fuelLogs.id, link.source_id),
        eq(fuelLogs.vehicleId, trip.vehicleId), eq(fuelLogs.ownershipPeriodId, trip.ownershipPeriodId)));
      if (!row || (trip.orgId && !staff && row.userId !== actor)) {
        throw new AppError(422, "invalid_trip_expense", "Choose a fuel or charging record for this trip");
      }
    } else {
      const [row] = await db.select().from(expenses).where(and(eq(expenses.id, link.source_id),
        eq(expenses.vehicleId, trip.vehicleId), eq(expenses.ownershipPeriodId, trip.ownershipPeriodId)));
      if (!row || row.sourceId || !["tolls", "parking"].includes(row.category) ||
          (trip.orgId && !staff && row.createdBy !== actor)) {
        throw new AppError(422, "invalid_trip_expense", "Choose a toll or parking expense for this trip");
      }
    }
  }
  await db.delete(tripExpenseLinks).where(eq(tripExpenseLinks.tripId, trip.id));
  if (inputs.length) await db.insert(tripExpenseLinks).values(inputs.map(link => ({
    tripId: trip.id, sourceId: link.source_id, kind: link.kind,
  })));
}

export async function tripCosts(db: Db, tripIds: string[]) {
  if (!tripIds.length) return [];
  const links = await db.select().from(tripExpenseLinks).where(inArray(tripExpenseLinks.tripId, tripIds));
  const fuelIds = links.filter(link => link.kind === "fuel_log").map(link => link.sourceId);
  const expenseIds = links.filter(link => link.kind === "expense").map(link => link.sourceId);
  const [fuel, direct, mirrors, tripRows] = await Promise.all([
    fuelIds.length ? db.select().from(fuelLogs).where(inArray(fuelLogs.id, fuelIds)) : [],
    expenseIds.length ? db.select().from(expenses).where(inArray(expenses.id, expenseIds)) : [],
    fuelIds.length ? db.select().from(expenses).where(and(
      eq(expenses.sourceKind, "fuel_log"), inArray(expenses.sourceId, fuelIds))) : [],
    db.select().from(trips).where(inArray(trips.id, tripIds)),
  ]);
  return links.flatMap(link => {
    const trip = tripRows.find(row => row.id === link.tripId);
    if (!trip || trip.voidedAt) return [];
    const record = link.kind === "fuel_log"
      ? fuel.find(row => row.id === link.sourceId)
      : direct.find(row => row.id === link.sourceId);
    if (!record || record.vehicleId !== trip.vehicleId || record.ownershipPeriodId !== trip.ownershipPeriodId) return [];
    const mirror = trip.orgId && link.kind === "fuel_log"
      ? mirrors.find(row => row.sourceId === link.sourceId && row.ownershipPeriodId === trip.ownershipPeriodId)
      : null;
    const cost = mirror ?? record;
    return [{
      trip_id: trip.id, kind: link.kind, source_id: link.sourceId,
      category: "category" in record ? record.category : record.kind,
      amount: Number("cost" in cost ? cost.cost : cost.amount), currency: cost.currency,
    }];
  });
}
