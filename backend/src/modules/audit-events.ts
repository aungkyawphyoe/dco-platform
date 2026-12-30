import { sql, type SQL } from "drizzle-orm";
import type { FastifyPluginAsync } from "fastify";
import { z } from "zod";
import type { Db } from "../db/client.js";
import { AppError } from "../lib/errors.js";
import { requireAdmin, requireFleetPortal } from "./auth.js";
import { assertPasswordChangeClear, getOrganizationAccess } from "./fleet.js";

const pageSize = 50;
const source = z.enum(["Admin", "Fleet Portal", "Mobile", "Workshop", "Integration", "System", "Unknown"]);
const eventId = z.string().regex(/^[1-9]\d{0,18}$/).refine(id => id.length < 19 || id <= "9223372036854775807");
const instant = z.string().datetime({ offset: true }).refine(value =>
  !value.startsWith("0000-") && Number.isFinite(Date.parse(value)) && !/[+-](?:1[6-9]|[2-9]\d):?\d\d$/.test(value),
  "Invalid audit timestamp");
const searchText = z.string().trim().min(1).max(120).optional();
const cursor = z.string().max(100).transform(value => value.split("|")).pipe(z.tuple([instant, eventId]));
const filters = z.object({
  from: instant.optional(),
  to: instant.optional(),
  username: searchText,
  action: searchText,
  itemType: searchText,
  source: source.optional(),
  search: searchText,
  cursor: cursor.optional(),
}).strict().refine(q => !q.from || !q.to || Date.parse(q.from) < Date.parse(q.to), "Invalid date range");

const entry = z.object({
  id: z.string(),
  at: z.string(),
  username: z.string().nullable(),
  role: z.string().nullable(),
  source,
  action: z.string(),
  itemType: z.string(),
  itemId: z.string(),
  itemLabel: z.string(),
  vehicle: z.object({ id: z.string(), name: z.string(), licensePlate: z.string() }).nullable(),
  summary: z.string(),
});
const details = entry.extend({
  changes: z.array(z.object({ field: z.string(), before: z.string().nullable(), after: z.string().nullable() })),
  occurredAt: instant.nullish(),
  reason: z.string().nullish(),
  operationId: z.string().nullable(),
});

// Keep PostgreSQL microseconds in the cursor. JS Date would skip same-millisecond events.
const timestamp = sql`to_char(at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"')`;
const columns = sql`id::text AS "eventId", ${timestamp} AS "eventAt", snapshot`;
type EventRow = { eventId: string; eventAt: string; snapshot: Record<string, unknown> };

function toEntry(row: EventRow) {
  return entry.parse({ ...row.snapshot, id: row.eventId, at: row.eventAt });
}

async function listEvents(db: Db, scope: SQL, query: unknown) {
  const q = filters.parse(query);
  const conditions = [scope];
  if (q.from) conditions.push(sql`at >= ${q.from}::timestamptz`);
  if (q.to) conditions.push(sql`at < ${q.to}::timestamptz`);
  if (q.source) conditions.push(sql`snapshot->>'source' = ${q.source}`);
  for (const field of ["username", "action", "itemType"] as const) {
    if (q[field]) conditions.push(sql`strpos(lower(snapshot->>${field}::text), lower(${q[field]})) > 0`);
  }
  if (q.search) {
    conditions.push(sql`strpos(lower(concat_ws(' ', snapshot->>'itemLabel', snapshot->>'itemId',
      snapshot #>> '{vehicle,name}', snapshot #>> '{vehicle,licensePlate}')), lower(${q.search})) > 0`);
  }
  if (q.cursor) conditions.push(sql`(at, id) < (${q.cursor[0]}::timestamptz, ${q.cursor[1]}::bigint)`);
  const { rows } = await db.execute<EventRow>(sql`
    SELECT ${columns} FROM audit_feed WHERE ${sql.join(conditions, sql` AND `)}
    ORDER BY at DESC, id DESC LIMIT ${pageSize + 1}`);
  const earliest = await db.execute<{ at: string }>(sql`
    SELECT ${timestamp} AS at FROM audit_feed WHERE ${scope} ORDER BY audit_feed.at, id LIMIT 1`);
  const items = rows.slice(0, pageSize).map(toEntry);
  const last = items.at(-1);
  return {
    items,
    nextCursor: rows.length > pageSize && last ? `${last.at}|${last.id}` : null,
    earliestAt: earliest.rows[0]?.at ?? null,
  };
}

async function eventDetail(db: Db, scope: SQL, params: unknown) {
  const id = z.object({ eventId }).parse(params).eventId;
  const { rows: [row] } = await db.execute<EventRow & { operationId: string | null; scope: string }>(sql`
    SELECT ${columns}, scope, operation_id AS "operationId" FROM audit_feed WHERE ${scope} AND id = ${id}::bigint`);
  if (!row) throw new AppError(404, "not_found", "Audit event not found");

  const event = details.parse({ ...row.snapshot, id, at: row.eventAt, operationId: row.operationId });
  if (row.scope === "fleet" && event.source === "Admin" && event.itemType === "Organization") {
    return { ...toEntry(row), changes: event.changes.filter(change => change.field === "Status"), operationId: null, related: [] };
  }
  const linkedIds = z.array(z.string()).nullish().parse(row.snapshot.relatedIds) ?? [];
  const links = [
    sql`snapshot->'relatedIds' ? ${event.itemId}`,
    sql`(snapshot->>'itemType' = ${event.itemType} AND snapshot->>'itemId' = ${event.itemId})`,
  ];
  if (event.operationId) links.push(sql`operation_id = ${event.operationId}::uuid`);
  if (linkedIds.length) links.push(sql`snapshot->>'itemId' IN (${sql.join(linkedIds.map(item => sql`${item}`), sql`, `)})`);
  // Match the relation indexes before sorting. A time-ordered scan can walk the entire fleet.
  const { rows } = await db.execute<EventRow>(sql`
    WITH linked AS MATERIALIZED (
      SELECT id, at, snapshot, operation_id FROM audit_feed
      WHERE ${scope} AND id <> ${id}::bigint AND (${sql.join(links, sql` OR `)})
        AND NOT (scope = 'fleet' AND snapshot->>'source' = 'Admin' AND snapshot->>'itemType' = 'Organization')
    ), recent AS (
      SELECT * FROM linked
      ORDER BY coalesce(operation_id = ${event.operationId}::uuid, false) DESC, at DESC, id DESC
      LIMIT 50
    )
    SELECT ${columns} FROM recent ORDER BY at, id`);
  return { ...event, related: rows.map(toEntry) };
}

export const auditEventsPlugin: FastifyPluginAsync = async app => {
  const platform = sql`scope = 'platform' AND org_id IS NULL`;
  const fleet = async (actor: string, params: unknown) => {
    const { id } = z.object({ id: z.string().uuid() }).parse(params);
    await assertPasswordChangeClear(app.db, actor);
    await getOrganizationAccess(app.db, actor, id, ["org_admin"]);
    return sql`scope = 'fleet' AND org_id = ${id}::uuid`;
  };

  app.get("/admin/audit-events", async request => {
    requireAdmin(request, app.env.JWT_ADMIN_AUD);
    return listEvents(app.db, platform, request.query);
  });
  app.get("/admin/audit-events/:eventId", async request => {
    requireAdmin(request, app.env.JWT_ADMIN_AUD);
    return eventDetail(app.db, platform, request.params);
  });
  app.get("/organizations/:id/audit-events", async request => {
    requireFleetPortal(request);
    return listEvents(app.db, await fleet(request.authUser!.sub, request.params), request.query);
  });
  app.get("/organizations/:id/audit-events/:eventId", async request => {
    requireFleetPortal(request);
    return eventDetail(app.db, await fleet(request.authUser!.sub, request.params), request.params);
  });
};
