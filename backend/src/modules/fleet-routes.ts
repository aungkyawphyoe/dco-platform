import { isDeepStrictEqual } from "node:util";
import { and, asc, desc, eq, inArray, isNull, sql } from "drizzle-orm";
import type { FastifyPluginAsync, FastifyRequest } from "fastify";
import { z } from "zod";
import type { Db } from "../db/client.js";
import { driverAssignments, inspections, routeEvents, routeRuns, routeTemplates, trips, vehicleOwnershipPeriods, vehicles } from "../db/schema.js";
import { AppError } from "../lib/errors.js";
import { activeFleetAssignment, routeMetrics } from "../lib/route-metrics.js";
import { dateTime, planInput, routeAction, routeEventInput, uuid } from "../lib/route-plans.js";
import { assertOrganizationWritable } from "../lib/subscriptions.js";
import { requireFleetPortal, requireOwner } from "./auth.js";
import { assertPasswordChangeClear, getOrganizationAccess } from "./fleet.js";

const context = z.object({ id: uuid });
const runParams = context.extend({ runId: uuid });
const templateParams = context.extend({ templateId: uuid });
const pageQuery = z.object({ page: z.coerce.number().int().positive().max(10000).default(1) });
type Run = typeof routeRuns.$inferSelect;
type Event = typeof routeEvents.$inferSelect;
type Tx = Parameters<Parameters<Db["transaction"]>[0]>[0];
type Action = z.infer<typeof routeAction>;

const stale = () => new AppError(409, "route_changed", "Refresh the route before saving");
const notFound = () => new AppError(404, "route_not_found", "Route not found");

function publicEvent(row: Event) {
  return { id: row.id, actor_id: row.actorId, action: row.payload,
    revision: row.runRevision, event_at: row.eventAt.toISOString(), status: row.status };
}

function publicRun(run: Run, events: Event[]) {
  return {
    id: run.id, template_id: run.templateId, template_revision: run.templateRevision,
    vehicle_id: run.vehicleId, driver_id: run.driverId, revision: run.revision,
    scheduled_at: run.scheduledAt.toISOString(), state: run.state, plan: planInput.parse(run.plan),
    events: events.map(publicEvent),
  };
}

async function runEvents(db: Db | Tx, runId: string) {
  return db.select().from(routeEvents).where(eq(routeEvents.runId, runId))
    .orderBy(asc(routeEvents.receivedAt), asc(routeEvents.id));
}

async function lockRun(tx: Tx, id: string, runId: string) {
  const [run] = await tx.select().from(routeRuns).where(and(eq(routeRuns.orgId, id), eq(routeRuns.id, runId))).for("update");
  if (!run) throw notFound();
  return run;
}

async function findAssignment(tx: Tx, id: string, vehicleId: string, driverId: string) {
  const [assignment] = await tx.select({ id: driverAssignments.id, periodId: vehicleOwnershipPeriods.id })
    .from(driverAssignments)
    .innerJoin(vehicleOwnershipPeriods, and(eq(vehicleOwnershipPeriods.vehicleId, driverAssignments.vehicleId),
      eq(vehicleOwnershipPeriods.orgId, driverAssignments.orgId), isNull(vehicleOwnershipPeriods.endedAt)))
    .innerJoin(vehicles, and(eq(vehicles.id, driverAssignments.vehicleId), eq(vehicles.archived, false)))
    .where(and(eq(driverAssignments.orgId, id), eq(driverAssignments.vehicleId, vehicleId),
      eq(driverAssignments.driverId, driverId), eq(driverAssignments.status, "active")));
  if (!assignment) throw new AppError(422, "invalid_route_assignment", "Choose a driver assigned to this vehicle");
  return assignment;
}

async function actionState(tx: Tx, run: Run, actor: string, action: Action, at: Date): Promise<Run["state"] | null> {
  const plan = planInput.parse(run.plan);
  const { kind } = action;
  if (kind === "inspection") {
    const [inspection] = await tx.select({ id: inspections.id }).from(inspections).where(and(
      eq(inspections.id, action.inspection_id), eq(inspections.orgId, run.orgId), eq(inspections.driverId, actor),
      eq(inspections.vehicleId, run.vehicleId), eq(inspections.ownershipPeriodId, run.ownershipPeriodId),
      eq(inspections.inspectionType, "pre_trip"), inArray(inspections.status, ["completed", "failed"]),
    ));
    return inspection && ["published", "started"].includes(run.state) ? run.state : null;
  }
  if (kind === "start") {
    const [prior] = await tx.select({ id: routeEvents.id }).from(routeEvents).where(and(eq(routeEvents.runId, run.id),
      eq(routeEvents.runRevision, run.revision), eq(routeEvents.status, "accepted"), sql`${routeEvents.payload}->>'kind' = 'start'`));
    return !prior && ["published", "started"].includes(run.state) ? "started" : null;
  }
  if (run.state !== "started") return null;
  const accepted = (await runEvents(tx, run.id)).filter(event => event.status === "accepted");
  const latest = new Map<string, { state: string; at: Date }>();
  for (const event of accepted) {
    const parsed = routeAction.safeParse(event.payload);
    if (parsed.success && parsed.data.kind === "stop") latest.set(parsed.data.stop_id, { state: parsed.data.state, at: event.eventAt });
  }
  if (kind === "stop") {
    const old = latest.get(action.stop_id);
    if (!plan.stops.some(stop => stop.id === action.stop_id) || old?.state === "completed" || old?.state === "skipped" ||
        (old && (action.state === "arrived" || at < old.at))) return null;
    return "started";
  }
  if (plan.stops.some(stop => !["completed", "skipped"].includes(latest.get(stop.id)?.state ?? ""))) return null;
  const [segment] = await tx.select({ id: trips.id }).from(trips).where(and(eq(trips.routeRunId, run.id),
    eq(trips.routeRunRevision, run.revision), eq(trips.createdBy, actor), isNull(trips.voidedAt),
    sql`${trips.endedAt} <= ${at.toISOString()}`)).limit(1);
  return segment ? "completed" : null;
}

export const fleetRoutesPlugin: FastifyPluginAsync = async app => {
  const base = "/organizations/:id";
  async function access(request: FastifyRequest, portal: boolean, write = false) {
    if (portal) requireFleetPortal(request); else requireOwner(request);
    const { id } = context.parse(request.params);
    const actor = request.authUser!.sub;
    await assertPasswordChangeClear(app.db, actor);
    const { organization } = await getOrganizationAccess(app.db, actor, id, portal ? ["org_admin", "org_manager"] : ["org_driver"]);
    if (write) await assertOrganizationWritable(app.db, id);
    return { id, actor, organization };
  }

  app.get(`${base}/route-templates`, async request => {
    const { id } = await access(request, true);
    const { page } = pageQuery.parse(request.query);
    const templates = await app.db.select().from(routeTemplates).where(eq(routeTemplates.orgId, id))
      .orderBy(asc(routeTemplates.archived), asc(routeTemplates.id)).limit(51).offset((page - 1) * 50);
    return { items: templates.slice(0, 50), has_more: templates.length > 50 };
  });

  app.post(`${base}/route-templates`, async (request, reply) => {
    const { id } = await access(request, true, true);
    const input = z.object({ id: uuid, plan: planInput }).parse(request.body);
    const [created] = await app.db.insert(routeTemplates).values({ id: input.id, orgId: id, plan: input.plan })
      .onConflictDoNothing().returning();
    const [existing] = created ? [created] : await app.db.select().from(routeTemplates)
      .where(and(eq(routeTemplates.id, input.id), eq(routeTemplates.orgId, id)));
    if (!existing || !isDeepStrictEqual(existing.plan, input.plan)) throw stale();
    reply.code(201);
    return existing;
  });

  app.patch(`${base}/route-templates/:templateId`, async request => {
    const { id } = await access(request, true, true);
    const { templateId } = templateParams.parse(request.params);
    const input = z.object({ revision: z.number().int().positive(), plan: planInput.optional(), archived: z.boolean().optional() })
      .refine(value => value.plan !== undefined || value.archived !== undefined).parse(request.body);
    const [row] = await app.db.update(routeTemplates).set({
      plan: input.plan, archived: input.archived, revision: input.revision + 1,
    }).where(and(eq(routeTemplates.id, templateId), eq(routeTemplates.orgId, id), eq(routeTemplates.revision, input.revision),
      input.plan && !input.plan.path ? sql`NOT (${routeTemplates.plan} ? 'path')` : undefined)).returning();
    if (!row) throw stale();
    return row;
  });

  app.post(`${base}/route-runs`, async (request, reply) => {
    const { id } = await access(request, true, true);
    const input = z.object({ id: uuid, template_id: uuid, template_revision: z.number().int().positive(),
      vehicle_id: uuid, driver_id: uuid, scheduled_at: dateTime }).parse(request.body);
    return app.db.transaction(async tx => {
      const [existing] = await tx.select().from(routeRuns).where(eq(routeRuns.id, input.id));
      if (existing) {
        if (existing.orgId !== id || existing.driverId !== input.driver_id || existing.vehicleId !== input.vehicle_id ||
            existing.templateId !== input.template_id || existing.templateRevision !== input.template_revision ||
            existing.scheduledAt.getTime() !== Date.parse(input.scheduled_at)) throw stale();
        return publicRun(existing, []);
      }
      const [template] = await tx.select().from(routeTemplates).where(and(eq(routeTemplates.id, input.template_id),
        eq(routeTemplates.orgId, id), eq(routeTemplates.archived, false), eq(routeTemplates.revision, input.template_revision))).for("share");
      if (!template) throw stale();
      const plan = planInput.parse(template.plan);
      if (!plan.path) throw new AppError(422, "route_path_required", "Add the planned path before publishing this route");
      const assignment = await findAssignment(tx, id, input.vehicle_id, input.driver_id);
      const [row] = await tx.insert(routeRuns).values({
        id: input.id, orgId: id, vehicleId: input.vehicle_id, driverId: input.driver_id, assignmentId: assignment.id,
        ownershipPeriodId: assignment.periodId, templateId: template.id, templateRevision: template.revision,
        plan, scheduledAt: new Date(input.scheduled_at),
      }).onConflictDoNothing().returning();
      if (!row) throw stale();
      reply.code(201);
      return publicRun(row, []);
    });
  });

  app.get(`${base}/route-runs`, async request => {
    const { id, organization } = await access(request, true);
    const { page } = pageQuery.parse(request.query);
    const runs = await app.db.select().from(routeRuns).where(eq(routeRuns.orgId, id))
      .orderBy(desc(routeRuns.scheduledAt), asc(routeRuns.id)).limit(26).offset((page - 1) * 25);
    const items = await Promise.all(runs.slice(0, 25).map(async run => {
      const record = publicRun(run, await runEvents(app.db, run.id));
      return { ...record, metrics: await routeMetrics(app.db, run, record.plan, organization.currency) };
    }));
    const settings = z.object({ analytics: z.object({ timezone: z.string().optional() }).optional() }).safeParse(organization.settings);
    return { items, has_more: runs.length > 25, timezone: settings.success ? settings.data.analytics?.timezone ?? "UTC" : "UTC" };
  });

  app.get(`${base}/route-runs/report`, async request => {
    const { id, organization } = await access(request, true);
    const range = z.object({ from: z.string().date(), through: z.string().date() }).parse(request.query);
    const days = (Date.parse(range.through) - Date.parse(range.from)) / 86400000;
    if (days < 0 || days >= 93) throw new AppError(422, "invalid_route_range", "Choose up to 93 reporting dates");
    const settings = z.object({ analytics: z.object({ timezone: z.string().optional() }).optional() }).safeParse(organization.settings);
    const timezone = settings.success ? settings.data.analytics?.timezone ?? "UTC" : "UTC";
    const runs = await app.db.select().from(routeRuns).where(and(eq(routeRuns.orgId, id), eq(routeRuns.state, "completed"),
      sql`(${routeRuns.scheduledAt} AT TIME ZONE ${timezone})::date BETWEEN ${range.from}::date AND ${range.through}::date`)).limit(251);
    if (runs.length > 250) throw new AppError(422, "route_range_too_large", "Shorten the range to include up to 250 runs");
    let recordedSpend = 0, estimatedCost = 0, recordedDistance = 0, estimatedDistance = 0;
    let recordedRuns = 0, estimatedRuns = 0, alerts = 0;
    for (const run of runs) {
      const metrics = await routeMetrics(app.db, run, planInput.parse(run.plan), organization.currency);
      alerts += metrics.alerts.length;
      if (metrics.distance_km && metrics.recorded_spend != null && metrics.cross_currency_records === 0) {
        recordedSpend += metrics.recorded_spend;
        recordedDistance += metrics.distance_km;
        recordedRuns++;
      }
      if (metrics.distance_km && metrics.estimated_operating_cost != null) {
        estimatedCost += metrics.estimated_operating_cost;
        estimatedDistance += metrics.distance_km;
        estimatedRuns++;
      }
    }
    return {
      currency: organization.currency, timezone, completed_runs: runs.length, alerts,
      recorded_runs: recordedRuns, recorded_distance_km: recordedDistance,
      recorded_spend_per_km: recordedDistance ? recordedSpend / recordedDistance : null,
      estimated_runs: estimatedRuns, estimated_distance_km: estimatedDistance,
      estimated_cost_per_km: estimatedDistance ? estimatedCost / estimatedDistance : null,
    };
  });

  app.patch(`${base}/route-runs/:runId`, async request => {
    const { id, actor } = await access(request, true, true);
    const { runId } = runParams.parse(request.params);
    const input = z.object({ revision: z.number().int().positive(), driver_id: uuid.optional(), cancel: z.literal(true).optional() })
      .refine(value => Boolean(value.driver_id) !== Boolean(value.cancel)).parse(request.body);
    return app.db.transaction(async tx => {
      const run = await lockRun(tx, id, runId);
      if (run.revision !== input.revision || !["published", "started"].includes(run.state)) throw stale();
      if (input.cancel && run.state !== "published") throw new AppError(409, "route_started", "A started route must be completed");
      if (input.driver_id === run.driverId) throw new AppError(422, "route_same_driver", "Choose a different driver");
      if (run.state === "started") {
        const [segment] = await tx.select({ id: trips.id }).from(trips).where(and(eq(trips.routeRunId, run.id),
          eq(trips.routeRunRevision, run.revision), eq(trips.createdBy, run.driverId), isNull(trips.voidedAt))).limit(1);
        if (!segment) throw new AppError(409, "route_segment_open", "The outgoing driver must finish and sync their trip");
      }
      const assignee = input.driver_id ? await findAssignment(tx, id, run.vehicleId, input.driver_id) : null;
      if (assignee && assignee.periodId !== run.ownershipPeriodId) throw stale();
      const [row] = await tx.update(routeRuns).set({
        revision: run.revision + 1, state: input.cancel ? "cancelled" : run.state,
        driverId: input.driver_id, assignmentId: assignee?.id,
      }).where(eq(routeRuns.id, run.id)).returning();
      await tx.insert(routeEvents).values({
        id: crypto.randomUUID(), runId: run.id, actorId: actor, runRevision: row.revision,
        eventAt: new Date(), payload: { kind: input.cancel ? "cancel" : run.state === "started" ? "handoff" : "reassign",
          previous_driver_id: run.driverId, driver_id: row.driverId },
      });
      return publicRun(row, await runEvents(tx, run.id));
    });
  });

  app.get(`${base}/driver-routes`, async request => {
    const { id, actor } = await access(request, false);
    const runs = await app.db.select().from(routeRuns).where(and(eq(routeRuns.orgId, id), eq(routeRuns.driverId, actor),
      inArray(routeRuns.state, ["published", "started"]),
      sql`EXISTS (SELECT 1 FROM driver_assignments a JOIN vehicle_ownership_periods p ON p.id = ${routeRuns.ownershipPeriodId}
        WHERE a.id = ${routeRuns.assignmentId} AND a.status = 'active' AND p.ended_at IS NULL)`))
      .orderBy(asc(routeRuns.scheduledAt), asc(routeRuns.id));
    const review = await app.db.select({ id: routeEvents.id, status: routeEvents.status }).from(routeEvents)
      .innerJoin(routeRuns, and(eq(routeRuns.id, routeEvents.runId), eq(routeRuns.orgId, id)))
      .where(and(eq(routeEvents.actorId, actor), inArray(routeEvents.status, ["review", "rejected"])));
    const items = await Promise.all(runs.map(async run => publicRun(run, (await runEvents(app.db, run.id))
      .filter(event => event.status === "accepted" && ["stop", "start", "inspection"].includes(String((event.payload as { kind?: string }).kind))))));
    return { items, review };
  });

  app.post(`${base}/driver-routes/:runId/events`, async request => {
    const { id, actor } = await access(request, false, true);
    const { runId } = runParams.parse(request.params);
    const event = routeEventInput.parse(request.body);
    const at = new Date(event.event_at);
    if (at.getTime() > Date.now() + 300_000) throw new AppError(422, "invalid_route_event_time", "Check the time on your device");
    return app.db.transaction(async tx => {
      const run = await lockRun(tx, id, runId);
      const [prior] = await tx.select().from(routeEvents).where(eq(routeEvents.id, event.id));
      if (prior) {
        if (prior.runId !== run.id || prior.actorId !== actor || prior.runRevision !== event.revision ||
            prior.eventAt.getTime() !== at.getTime() || !isDeepStrictEqual(prior.payload, event.action)) throw stale();
        return { status: prior.status };
      }
      if (run.driverId !== actor) {
        const [history] = await tx.select({ id: routeEvents.id }).from(routeEvents).where(and(eq(routeEvents.runId, run.id),
          inArray(sql`(${routeEvents.payload}->>'kind')`, ["reassign", "handoff"]),
          sql`${routeEvents.payload}->>'previous_driver_id' = ${actor}`)).limit(1);
        if (!history) throw notFound();
      }
      const [allowed] = await tx.select({ id: routeRuns.id }).from(routeRuns)
        .where(and(eq(routeRuns.id, run.id), activeFleetAssignment(run)));
      const state = allowed && run.driverId === actor && event.revision === run.revision
        ? await actionState(tx, run, actor, event.action, at) : null;
      const [entered] = await tx.insert(routeEvents).values({
        id: event.id, runId: run.id, actorId: actor, payload: event.action,
        runRevision: event.revision, eventAt: at, status: state ? "accepted" : "review",
      }).onConflictDoNothing().returning();
      if (!entered) throw stale();
      if (state && state !== run.state) await tx.update(routeRuns).set({ state }).where(eq(routeRuns.id, run.id));
      return { status: entered.status };
    });
  });

  app.post(`${base}/route-runs/:runId/events/:eventId/decision`, async request => {
    const { id, actor } = await access(request, true, true);
    const { runId, eventId } = runParams.extend({ eventId: uuid }).parse(request.params);
    const { decision, revision } = z.object({ decision: z.enum(["accept", "reject"]), revision: z.number().int().positive() }).parse(request.body);
    return app.db.transaction(async tx => {
      const run = await lockRun(tx, id, runId);
      if (run.revision !== revision) throw stale();
      const [event] = await tx.select().from(routeEvents).where(and(eq(routeEvents.id, eventId), eq(routeEvents.runId, run.id)));
      if (!event) throw notFound();
      if (event.status !== "review") return { status: event.status };
      if (decision === "accept") {
        const [current] = await tx.select({ id: routeRuns.id }).from(routeRuns)
          .where(and(eq(routeRuns.id, run.id), activeFleetAssignment(run)));
        const state = current && event.actorId === run.driverId
          ? await actionState(tx, run, event.actorId, routeAction.parse(event.payload), event.eventAt) : null;
        if (!state) throw new AppError(409, "route_event_conflict", "This submission conflicts with current route progress or assignment");
        if (state !== run.state) await tx.update(routeRuns).set({ state }).where(eq(routeRuns.id, run.id));
      }
      const status = decision === "accept" ? "accepted" : "rejected";
      await tx.update(routeEvents).set({ status, decisionBy: actor }).where(eq(routeEvents.id, event.id));
      return { status };
    });
  });
};
