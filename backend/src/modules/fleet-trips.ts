import { and, desc, eq, isNull, sql } from "drizzle-orm";
import type { FastifyPluginAsync } from "fastify";
import { z } from "zod";
import { trips, users, vehicles, vehicleOwnershipPeriods } from "../db/schema.js";
import { fleetPurposes, publicTrip } from "../lib/trips.js";
import { requireFleetPortal } from "./auth.js";
import { assertPasswordChangeClear, getOrganizationAccess } from "./fleet.js";

const uuid = z.string().uuid();
const day = z.string().date();

export const fleetTripsPlugin: FastifyPluginAsync = async app => {
  app.get("/organizations/:id/trips", async request => {
    requireFleetPortal(request);
    const { id } = z.object({ id: uuid }).parse(request.params);
    const actor = request.authUser!.sub;
    const { organization } = await getOrganizationAccess(app.db, actor, id, ["org_admin", "org_manager"]);
    const settings = z.object({ analytics: z.object({ timezone: z.string().optional() }).optional() }).safeParse(organization.settings);
    const timezone = settings.success ? settings.data.analytics?.timezone ?? "UTC" : "UTC";
    await assertPasswordChangeClear(app.db, actor);
    const query = z.object({
      page: z.coerce.number().int().min(1).max(100_000).default(1),
      vehicle_id: uuid.optional(), driver_id: uuid.optional(),
      purpose: z.enum(fleetPurposes).optional(),
      billable: z.enum(["true", "false", "unset"]).optional(),
      from: day.optional(), before: day.optional(),
    }).parse(request.query);
    const rows = await app.db.select({
      trip: trips, driver_name: users.displayName, vehicle_name: vehicles.name,
      period_ended_at: vehicleOwnershipPeriods.endedAt,
    }).from(trips)
      .innerJoin(users, eq(users.id, trips.createdBy))
      .innerJoin(vehicles, eq(vehicles.id, trips.vehicleId))
      .innerJoin(vehicleOwnershipPeriods, and(eq(vehicleOwnershipPeriods.id, trips.ownershipPeriodId),
        eq(vehicleOwnershipPeriods.vehicleId, trips.vehicleId), eq(vehicleOwnershipPeriods.orgId, id)))
      .where(and(eq(trips.orgId, id),
        query.vehicle_id ? eq(trips.vehicleId, query.vehicle_id) : undefined,
        query.driver_id ? eq(trips.createdBy, query.driver_id) : undefined,
        query.purpose ? eq(trips.purpose, query.purpose) : undefined,
        query.billable && query.billable !== "unset" ? eq(trips.billable, query.billable === "true") : undefined,
        query.billable === "unset" ? isNull(trips.billable) : undefined,
        query.from ? sql`(${trips.startedAt} AT TIME ZONE ${timezone})::date >= ${query.from}::date` : undefined,
        query.before ? sql`(${trips.startedAt} AT TIME ZONE ${timezone})::date < ${query.before}::date` : undefined))
      .orderBy(desc(trips.startedAt), desc(trips.id)).limit(51).offset((query.page - 1) * 50);
    return { items: rows.slice(0, 50).map(({ trip, driver_name, vehicle_name, period_ended_at }) =>
      ({ ...publicTrip(trip), driver_name, vehicle_name: period_ended_at ? null : vehicle_name })),
    has_more: rows.length > 50, timezone };
  });
};
