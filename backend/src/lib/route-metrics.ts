import { and, asc, eq, inArray, isNull, sql } from "drizzle-orm";
import type { Db } from "../db/client.js";
import { fuelLogs, routeEvents, routeRuns, tripTrackSummaries, trips, vehicleOwnershipPeriods, vehicles } from "../db/schema.js";
import type { RoutePlan } from "./route-plans.js";
import { tripCosts } from "./trip-expenses.js";

type Reading = { start: number; end: number };
export function tripDistance(trip: { odometerUnit: "mi" | "km"; startOdometer: string; endOdometer: string }): Reading {
  const scale = trip.odometerUnit === "mi" ? 1.609344 : 1;
  return { start: scale * Number(trip.startOdometer), end: scale * Number(trip.endOdometer) };
}

async function estimate(db: Db, run: typeof routeRuns.$inferSelect, segments: Reading[], currency: string) {
  if (!segments.length) return null;
  const [vehicle] = await db.select({ mileageUnit: vehicles.mileageUnit }).from(vehicles).where(eq(vehicles.id, run.vehicleId));
  const [currentPeriod] = await db.select({ id: vehicleOwnershipPeriods.id }).from(vehicleOwnershipPeriods)
    .where(and(eq(vehicleOwnershipPeriods.id, run.ownershipPeriodId), isNull(vehicleOwnershipPeriods.endedAt)));
  if (!vehicle || !currentPeriod) return null;
  // Fleet logs use km. Existing snapshots infer legacy units from the active vehicle
  // and preserve historical readings in their own report.
  const logs = await db.select().from(fuelLogs).where(and(eq(fuelLogs.vehicleId, run.vehicleId),
    eq(fuelLogs.ownershipPeriodId, run.ownershipPeriodId))).orderBy(asc(fuelLogs.loggedOn), asc(fuelLogs.id)).limit(2001);
  if (logs.length > 2000) return null;
  const scale = vehicle.mileageUnit === "mi" ? 1.609344 : 1;
  const intervals: { start: number; end: number; amount: number; cost: number; unit: string }[] = [];
  let anchor: { reading: number; unit: string; type: string } | undefined;
  let quantity = 0, cost = 0, previous = -1;
  for (const [index, log] of logs.entries()) {
    const duplicateDay = logs[index - 1]?.loggedOn === log.loggedOn || logs[index + 1]?.loggedOn === log.loggedOn;
    const unit = log.kind === "charge" ? "kWh" : "L";
    const reading = log.odometer == null ? NaN : Number(log.odometer) * scale;
    const valid = !duplicateDay && Number.isFinite(reading) && log.unit === unit &&
      log.currency === currency && Number(log.amount) > 0 &&
      (log.kind === "charge" || ["full", "partial"].includes(log.fillStatus));
    if (!valid || reading < previous || (anchor && (anchor.unit !== unit || anchor.type !== log.fuelTypeName))) {
      anchor = undefined;
      quantity = 0;
      cost = 0;
      previous = -1;
    }
    if (!valid) continue;
    if (anchor) {
      quantity += Number(log.amount);
      cost += Number(log.cost);
    }
    if (log.kind === "charge" || log.fillStatus === "full") {
      if (anchor && reading > anchor.reading) intervals.push({ start: anchor.reading, end: reading, amount: quantity, cost, unit });
      anchor = { reading, unit, type: log.fuelTypeName };
      quantity = 0;
      cost = 0;
    }
    previous = reading;
  }
  let energy = 0, estimatedCost = 0, unit: string | undefined;
  for (const segment of segments) {
    let covered = 0;
    for (const interval of intervals) {
      const length = Math.max(0, Math.min(segment.end, interval.end) - Math.max(segment.start, interval.start));
      if (!length) continue;
      if (unit && unit !== interval.unit) return null;
      unit = interval.unit;
      covered += length;
      energy += interval.amount * length / (interval.end - interval.start);
      estimatedCost += interval.cost * length / (interval.end - interval.start);
    }
    if (Math.abs(covered - (segment.end - segment.start)) > 0.001) return null;
  }
  return unit ? { energy, estimatedCost, unit } : null;
}

export async function routeMetrics(db: Db, run: typeof routeRuns.$inferSelect, plan: RoutePlan, currency: string | null) {
  const rows = await db.select().from(trips).where(and(eq(trips.routeRunId, run.id), isNull(trips.voidedAt)))
    .orderBy(asc(trips.startedAt));
  const segments = rows.map(tripDistance);
  const starts = await db.select({ revision: routeEvents.runRevision }).from(routeEvents).where(and(
    eq(routeEvents.runId, run.id), eq(routeEvents.status, "accepted"), sql`${routeEvents.payload}->>'kind' = 'start'`));
  const represented = new Set(rows.map(row => row.routeRunRevision));
  const consistent = segments.length > 0 && starts.every(event => represented.has(event.revision)) &&
    segments.every((segment, index) => index === 0 || Math.abs(segment.start - segments[index - 1].end) < 0.15);
  const distance = run.state === "completed" && consistent
    ? segments.reduce((total, segment) => total + segment.end - segment.start, 0) : null;
  const tripIds = rows.map(row => row.id);
  const costs = await tripCosts(db, tripIds);
  const tracks = tripIds.length ? await db.select().from(tripTrackSummaries).where(and(
    inArray(tripTrackSummaries.tripId, tripIds), eq(tripTrackSummaries.removed, false))) : [];
  const gpsComplete = tracks.length === tripIds.length && tracks.length > 0 &&
    tracks.every(track => track.complete && track.distanceKm != null);
  const gpsDistance = gpsComplete ? tracks.reduce((sum, track) => sum + (track.distanceKm ?? 0), 0) : null;
  const eligible = costs.filter(cost => cost.currency === currency);
  const recordedSpend = currency && eligible.length ? eligible.reduce((sum, cost) => sum + cost.amount, 0) : null;
  const matchedCurrencies = eligible.length === costs.length;
  const energy = currency && distance && matchedCurrencies ? await estimate(db, run, segments, currency) : null;
  const direct = eligible.filter(cost => cost.kind === "expense").reduce((sum, cost) => sum + cost.amount, 0);
  const estimated = energy ? energy.estimatedCost + direct : null;
  const distanceVariance = distance == null ? null : distance - plan.expected_distance_km;
  const distancePercent = distanceVariance == null ? null : distanceVariance / plan.expected_distance_km * 100;
  const energyPercent = energy && plan.expected_energy?.unit === energy.unit
    ? (energy.energy - plan.expected_energy.quantity) / plan.expected_energy.quantity * 100 : null;
  return {
    currency, gps_distance_km: gpsDistance, gps_complete: gpsComplete, distance_km: distance, distance_variance_km: distanceVariance, distance_variance_percent: distancePercent,
    recorded_spend: recordedSpend, recorded_spend_per_km: recordedSpend != null && matchedCurrencies && distance ? recordedSpend / distance : null,
    cross_currency_records: costs.length - eligible.length, linked_costs: costs,
    estimated_operating_cost: estimated, estimated_cost_per_km: estimated != null && distance ? estimated / distance : null,
    estimated_energy: energy?.energy ?? null, energy_unit: energy?.unit ?? null, energy_variance_percent: energyPercent,
    alerts: [
      ...(distancePercent != null && plan.distance_alert_percent != null && distancePercent > plan.distance_alert_percent ? ["distance"] : []),
      ...(energyPercent != null && plan.energy_alert_percent != null && energyPercent > plan.energy_alert_percent ? ["energy"] : []),
    ],
  };
}

export const activeFleetAssignment = (run: typeof routeRuns.$inferSelect) => sql`EXISTS (
  SELECT 1 FROM driver_assignments a JOIN vehicle_ownership_periods p
    ON p.id = ${run.ownershipPeriodId} AND p.vehicle_id = a.vehicle_id AND p.org_id = a.org_id
  WHERE a.id = ${run.assignmentId} AND a.driver_id = ${run.driverId} AND a.vehicle_id = ${run.vehicleId}
    AND a.org_id = ${run.orgId} AND a.status = 'active' AND p.ended_at IS NULL
)`;
