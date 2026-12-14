import { and, eq, getTableColumns, inArray, sql } from "drizzle-orm";
import { z } from "zod";
import type { Db } from "../db/client.js";
import { fleetIncidents, workOrders } from "../db/schema.js";
import { serializeWorkOrder } from "./fleet.js";

const filters = z.object({
  view: z.enum(["all", "incidents", "repairs", "history"]).default("all"),
  page: z.coerce.number().int().min(1).max(100000).default(1),
  vehicle_id: z.string().uuid().optional(),
  order_id: z.string().uuid().optional(),
  q: z.string().trim().max(200).default(""),
});
const pageSize = 50;
const { submissionFingerprint, ownershipPeriodId, originalReport, ...columns } = getTableColumns(fleetIncidents);

type Entry = { id: string; kind: "incident" | "work_order"; repairs: string[] };
type Summary = { total: number; entries: Entry[]; open_incidents: number; open_repairs: number; urgent: number };

export async function workOrderInbox(db: Db, org: string, mechanic: string | null, query: unknown) {
  const { page, vehicle_id, order_id, view, q } = filters.parse(query);
  const offset = (page - 1) * pageSize;
  const vehicle = vehicle_id ? sql`and vehicle_id = ${vehicle_id}` : sql``;
  const mode = order_id ? "repairs" : view;
  const grouped = mode === "history" || mode === "all";
  return db.transaction(async tx => {
    // Filter and paginate complete groups. Shared repairs appear under the most
    // recent incident in the combined queue, and under every review in Incidents.
    const { rows: [summary] } = await tx.execute<Summary>(sql`
      with orders as (
        select id, vehicle_id, reported_at, urgency, status in ('reported','in_progress') as active,
          concat_ws(' ', description, issue_type, resolution_notes, cancellation_reason) as terms
        from work_orders where org_id = ${org} ${vehicle}
          ${mechanic ? sql`and assigned_to = ${mechanic}` : sql``}
      ), links as (
        select l.incident_id, o.*, row_number() over(partition by o.id order by i.event_at desc, i.id) as pos
        from fleet_incident_work_orders l join orders o on o.id = l.work_order_id
        join fleet_incidents i on i.id = l.incident_id where l.org_id = ${org}
      ), cases as (
        select i.id, i.vehicle_id, i.event_at, i.closed_at is null as pending,
          i.closed_at is null or coalesce(bool_or(l.active),false) as active,
          greatest(i.severity, max(l.urgency) filter(where l.active)) as priority,
          concat_ws(' ', i.description, i.category, i.review_note, string_agg(l.terms,' ')) as terms,
          coalesce(array_agg(l.id order by l.reported_at desc, l.id)
            filter(where l.id is not null ${grouped ? sql`and l.pos = 1` : sql``}), '{}') as repairs
        from fleet_incidents i left join links l on l.incident_id = i.id
        where i.org_id = ${org} ${vehicle_id ? sql`and i.vehicle_id = ${vehicle_id}` : sql``}
          ${mechanic ? sql`and l.id is not null` : sql``}
        group by i.id
      ), entries as (
        select id, vehicle_id, event_at as occurred, priority, terms, repairs, 'incident' as kind
        from cases where ${mode !== "repairs"} ${grouped ? sql`and active = ${mode === "all"}` : sql``}
        union all
        select id, vehicle_id, reported_at, urgency, terms, '{}'::uuid[], 'work_order'
        from orders o where ${mode !== "incidents"}
          ${grouped ? sql`and active = ${mode === "all"} and not exists(select 1 from links where id = o.id)` : sql``}
          ${order_id ? sql`and id = ${order_id}` : sql``}
      ), filtered as (
        select e.* from entries e join vehicles v on v.id = e.vehicle_id
        where strpos(lower(concat_ws(' ', e.terms, v.name, v.license_plate)),lower(${q}::text)) > 0
      )
      select (select count(*)::int from filtered) as total,
        (select count(*)::int from cases where pending) as open_incidents,
        (select count(*)::int from orders where active) as open_repairs,
        (select count(*)::int from orders where active and urgency in ('high','critical')) as urgent,
        array(select json_build_object('id',id,'kind',kind,'repairs',repairs)
          from filtered order by ${mode === "all" ? sql`priority desc,` : sql``} occurred desc, id, kind
          limit ${pageSize} offset ${offset}) as entries
    `);
    const incidentIds = summary.entries.filter(e => e.kind === "incident").map(e => e.id);
    const orderIds = summary.entries.flatMap(e => e.kind === "incident" ? e.repairs : [e.id]);
    const incidents = await tx.select(columns).from(fleetIncidents).where(and(
      eq(fleetIncidents.orgId, org), inArray(fleetIncidents.id, incidentIds)));
    const orders = await tx.select().from(workOrders).where(and(
      eq(workOrders.orgId, org), inArray(workOrders.id, orderIds),
      mechanic ? eq(workOrders.assignedTo, mechanic) : undefined));
    const byOrder = new Map(orders.map(o => [o.id, serializeWorkOrder(o)]));
    const byIncident = new Map(incidents.map(i => [i.id, i]));
    const items = summary.entries.map(({ id, kind, repairs }) => kind === "incident"
      ? { id, kind, incident: byIncident.get(id), repairs: repairs.map(key => byOrder.get(key)) }
      : { id, kind, order: byOrder.get(id) });
    return { items, total: summary.total, hasMore: offset + items.length < summary.total,
      counts: { openIncidents: summary.open_incidents, openRepairs: summary.open_repairs, urgentRepairs: summary.urgent } };
  }, { isolationLevel: "repeatable read" });
}
