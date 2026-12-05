import { isDeepStrictEqual } from "node:util";
import { and, eq, isNull, sql } from "drizzle-orm";
import type { FastifyPluginAsync, FastifyRequest } from "fastify";
import { z } from "zod";
import type { Db } from "../db/client.js";
import { driverAssignments, tripTrackBatches, tripTrackSummaries, trips } from "../db/schema.js";
import { AppError } from "../lib/errors.js";
import { assertPersonalGarageAllowed } from "../lib/personal-garage.js";
import { currentRecord } from "../lib/record-ownership.js";
import { requireOwner } from "./auth.js";
import { assertPasswordChangeClear, getOrganizationAccess } from "./fleet.js";

const uuid = z.string().uuid();
const point = z.object({
  at: z.string().datetime({ offset: true }),
  lat: z.number().finite().min(-90).max(90), lon: z.number().finite().min(-180).max(180),
  accuracy: z.number().finite().min(0).max(10000),
});
type Point = z.infer<typeof point>;
type Tx = Parameters<Parameters<Db["transaction"]>[0]>[0];
const pointsSchema = z.array(point).min(1).max(200);
const unavailable = () => new AppError(404, "trip_not_found", "Trip not found");

export function measureTrack(points: Point[], startedAt: Date, endedAt: Date, interrupted: boolean) {
  const unique = new Map<string, Point>();
  for (const p of points) if (p.accuracy <= 40) unique.set(p.at, p);
  const usable = [...unique.values()].sort((a, b) => Date.parse(a.at) - Date.parse(b.at));
  let meters = 0;
  let complete = usable.length > 1 && !interrupted &&
    Date.parse(usable[0].at) - startedAt.getTime() <= 120000 &&
    endedAt.getTime() - Date.parse(usable[usable.length - 1].at) <= 120000;
  const radians = (x: number) => x * Math.PI / 180;
  for (let index = 1; index < usable.length; index++) {
    const a = usable[index - 1], b = usable[index];
    const seconds = (Date.parse(b.at) - Date.parse(a.at)) / 1000;
    const factor = Math.sin(radians(b.lat - a.lat) / 2) ** 2 +
      Math.cos(radians(a.lat)) * Math.cos(radians(b.lat)) * Math.sin(radians(b.lon - a.lon) / 2) ** 2;
    const distance = 12742000 * Math.asin(Math.min(1, Math.sqrt(factor)));
    if (seconds <= 0 || seconds > 120 || distance / seconds > 75) {
      complete = false;
      continue;
    }
    if (distance >= Math.max(a.accuracy, b.accuracy) / 2) meters += distance;
  }
  return { distanceKm: usable.length > 1 ? meters / 1000 : null, pointCount: usable.length, complete };
}

async function expireRawPoints(db: Db) {
  await db.execute(sql`DELETE FROM trip_track_batches b USING trip_track_summaries s
    WHERE b.trip_id = s.trip_id AND s.expires_at <= now()`);
}

export const tripTracksPlugin: FastifyPluginAsync = async app => {
  async function access(request: FastifyRequest, tx: Tx) {
    requireOwner(request);
    const { tripId, organizationId } = z.object({ tripId: uuid, organizationId: uuid.optional() }).parse(request.params);
    const actor = request.authUser!.sub;
    if (organizationId) {
      await getOrganizationAccess(tx, actor, organizationId, ["org_driver"]);
      await assertPasswordChangeClear(tx, actor);
    } else {
      await assertPersonalGarageAllowed(tx, actor);
    }
    const [trip] = await tx.select().from(trips).where(and(eq(trips.id, tripId), eq(trips.createdBy, actor),
      organizationId ? eq(trips.orgId, organizationId) : isNull(trips.orgId), currentRecord(trips))).for("update");
    if (!trip) throw unavailable();
    if (organizationId) {
      const [assignment] = await tx.select({ id: driverAssignments.id }).from(driverAssignments).where(and(
        eq(driverAssignments.orgId, organizationId), eq(driverAssignments.vehicleId, trip.vehicleId),
        eq(driverAssignments.driverId, actor), eq(driverAssignments.status, "active")));
      if (!assignment) throw unavailable();
    }
    return trip;
  }
  const allowed = () => {
    if (app.env.TRIP_GPS_ENABLED !== "on") throw new AppError(403, "trip_gps_disabled", "GPS upload is disabled");
  };
  const retention = () => new Date(Date.now() + 30 * 86400000);
  const summaryPayload = (row: typeof tripTrackSummaries.$inferSelect) => ({
    distance_km: row.distanceKm, point_count: row.pointCount, complete: row.complete, raw_expires_at: row.expiresAt.toISOString(),
  });
  for (const base of ["/trips/:tripId/track", "/organizations/:organizationId/records/trips/:tripId/track"]) {
    app.put(`${base}/batches/:batchId`, async request => {
      allowed();
      const { batchId } = z.object({ batchId: uuid }).parse(request.params);
      const { points } = z.object({ points: pointsSchema }).parse(request.body);
      return app.db.transaction(async tx => {
        const trip = await access(request, tx);
        if (trip.voidedAt) throw unavailable();
        const [summary] = await tx.select().from(tripTrackSummaries).where(eq(tripTrackSummaries.tripId, trip.id));
        if (summary?.removed || (summary && !summary.batchIds.includes(batchId) && summary.batchIds.length > 0)) {
          throw new AppError(409, "track_closed", "The trip track is closed");
        }
        if (summary?.batchIds.includes(batchId)) return { saved: true };
        if (points.some(p => Date.parse(p.at) < +trip.startedAt || Date.parse(p.at) > +trip.endedAt)) {
          throw new AppError(422, "invalid_track_time", "Track points must fall within the trip");
        }
        const [prior] = await tx.select().from(tripTrackBatches).where(and(
          eq(tripTrackBatches.tripId, trip.id), eq(tripTrackBatches.batchId, batchId)));
        if (prior) {
          if (!isDeepStrictEqual(prior.points, points)) throw new AppError(409, "track_batch_conflict", "Batch ID already used");
          return { saved: true };
        }
        const [{ count }] = await tx.select({ count: sql<number>`count(*)::int` }).from(tripTrackBatches)
          .where(eq(tripTrackBatches.tripId, trip.id));
        if (count >= 100) throw new AppError(422, "track_limit", "Trip track is too large");
        await tx.insert(tripTrackBatches).values({ tripId: trip.id, batchId, points });
        await tx.insert(tripTrackSummaries).values({ tripId: trip.id, batchIds: [], complete: false, pointCount: 0,
          expiresAt: retention() }).onConflictDoNothing();
        return { saved: true };
      });
    });
    app.post(`${base}/complete`, async request => {
      allowed();
      const body = z.object({
        batch_ids: z.array(uuid).max(100).refine(ids => ids.length === new Set(ids).size),
        interrupted: z.boolean(),
      }).parse(request.body);
      return app.db.transaction(async tx => {
        const trip = await access(request, tx);
        if (trip.voidedAt) throw unavailable();
        const [summary] = await tx.select().from(tripTrackSummaries).where(eq(tripTrackSummaries.tripId, trip.id));
        if (summary?.removed) throw unavailable();
        if (summary?.batchIds.length) {
          if (!isDeepStrictEqual(summary.batchIds, body.batch_ids)) throw new AppError(409, "track_closed", "The trip track is closed");
          return summaryPayload(summary);
        }
        const batches = await tx.select().from(tripTrackBatches).where(eq(tripTrackBatches.tripId, trip.id));
        if (batches.length !== body.batch_ids.length || batches.some(row => !body.batch_ids.includes(row.batchId))) {
          throw new AppError(409, "track_incomplete", "Upload the full set of batches before completing");
        }
        const metrics = measureTrack(batches.flatMap(row => pointsSchema.parse(row.points)), trip.startedAt, trip.endedAt, body.interrupted);
        const [saved] = await tx.insert(tripTrackSummaries).values({ ...metrics, tripId: trip.id, batchIds: body.batch_ids, expiresAt: retention() })
          .onConflictDoUpdate({ target: tripTrackSummaries.tripId, set: { ...metrics, batchIds: body.batch_ids } }).returning();
        return summaryPayload(saved);
      });
    });
    app.get(base, async request => app.db.transaction(async tx => {
      const trip = await access(request, tx);
      const [summary] = await tx.select().from(tripTrackSummaries).where(eq(tripTrackSummaries.tripId, trip.id));
      if (!summary || summary.removed || trip.voidedAt) return { summary: null, points: [] };
      const live = summary.expiresAt > new Date();
      const batches = live ? await tx.select().from(tripTrackBatches).where(eq(tripTrackBatches.tripId, trip.id)) : [];
      return { summary: summaryPayload(summary), points: batches.flatMap(row => pointsSchema.parse(row.points))
        .sort((a, b) => Date.parse(a.at) - Date.parse(b.at)) };
    }));
    app.delete(base, async request => app.db.transaction(async tx => {
      const trip = await access(request, tx);
      await tx.delete(tripTrackBatches).where(eq(tripTrackBatches.tripId, trip.id));
      await tx.insert(tripTrackSummaries).values({ tripId: trip.id, batchIds: [], complete: false, pointCount: 0,
        expiresAt: new Date(), removed: true }).onConflictDoUpdate({ target: tripTrackSummaries.tripId,
        set: { batchIds: [], complete: false, pointCount: 0, distanceKm: null, removed: true } });
      return { removed: true };
    }));
  }
  if (app.env.APP_ENV !== "local") {
    const prune = () => void expireRawPoints(app.db).catch(error => app.log.error({ err: error }, "Trip track cleanup failed"));
    const task = setInterval(prune, 60 * 60_000);
    task.unref();
    app.addHook("onReady", async () => prune());
    app.addHook("onClose", async () => clearInterval(task));
  }
};
