import { and, eq, isNull, sql } from "drizzle-orm";
import type { FastifyPluginAsync } from "fastify";
import { z } from "zod";
import { organizationVehicles, serviceRecords, vehicleOwnershipPeriods, workOrders } from "../db/schema.js";
import { AppError } from "../lib/errors.js";
import { currentRecord } from "../lib/record-ownership.js";
import { requireFleetPortal } from "./auth.js";
import { assertPasswordChangeClear, getOrganizationAccess } from "./fleet.js";

const uuid = z.string().uuid();
const params = z.object({ id: uuid, vehicleId: uuid });
const query = z.object({
  kind: z.enum(["incident", "work_order", "service"]).optional(),
  page: z.coerce.number().int().min(1).max(100000).default(1),
});
const pageSize = 30;

export const fleetVehicleHistoryPlugin: FastifyPluginAsync = async (app) => {
  app.get("/organizations/:id/vehicles/:vehicleId/history", async (request) => {
    requireFleetPortal(request);
    const { id: orgId, vehicleId } = params.parse(request.params);
    const { kind, page } = query.parse(request.query);
    const actor = request.authUser!.sub;
    await assertPasswordChangeClear(app.db, actor);
    const { membership } = await getOrganizationAccess(app.db, actor, orgId, ["org_admin", "org_manager", "org_mechanic"]);
    const mechanic = membership.role === "org_mechanic";
    const [inventory] = await app.db.select({ id: organizationVehicles.id }).from(organizationVehicles)
      .where(and(eq(organizationVehicles.orgId, orgId), eq(organizationVehicles.vehicleId, vehicleId)));
    if (!inventory) throw new AppError(404, "vehicle_not_in_org", "Vehicle not found in this organization");

    const result = await app.db.execute<{ entry: unknown }>(sql`
      WITH tenure AS (
        SELECT ${vehicleOwnershipPeriods.id} AS id
        FROM ${vehicleOwnershipPeriods}
        INNER JOIN ${organizationVehicles} ON ${organizationVehicles.vehicleId} = ${vehicleOwnershipPeriods.vehicleId}
          AND ${organizationVehicles.orgId} = ${vehicleOwnershipPeriods.orgId}
        WHERE ${vehicleOwnershipPeriods.orgId} = ${orgId}
          AND ${vehicleOwnershipPeriods.vehicleId} = ${vehicleId}
          AND ${isNull(vehicleOwnershipPeriods.endedAt)}
      ),
      orders AS (
        SELECT work_orders.* FROM work_orders
        WHERE org_id = ${orgId} AND vehicle_id = ${vehicleId}
          AND EXISTS (SELECT 1 FROM tenure)
          AND ${currentRecord(workOrders)}
          ${mechanic ? sql`AND assigned_to = ${actor}` : sql.empty()}
      ),
      services AS (
        SELECT service_records.* FROM service_records
        WHERE vehicle_id = ${vehicleId} AND EXISTS (SELECT 1 FROM tenure)
          AND ${currentRecord(serviceRecords)}
      ),
      entries AS (
        SELECT 'incident' AS kind, incident.id, incident.event_at AS occurred,
          jsonb_build_object(
            'kind', 'incident', 'id', incident.id, 'occurred_at', incident.event_at,
            'title', incident.category, 'description', incident.description,
            'status', CASE WHEN incident.closed_at IS NULL THEN 'open' ELSE 'closed' END,
            'work_orders', COALESCE(repairs.items, '[]'::jsonb)
          ) AS entry
        FROM fleet_incidents incident
        INNER JOIN tenure ON tenure.id = incident.ownership_period_id
        LEFT JOIN LATERAL (
          SELECT jsonb_agg(jsonb_build_object('id', orders.id, 'description', orders.description)
            ORDER BY orders.reported_at DESC, orders.id) AS items
          FROM fleet_incident_work_orders link
          INNER JOIN orders ON orders.id = link.work_order_id
          WHERE link.incident_id = incident.id
        ) repairs ON true
        WHERE incident.org_id = ${orgId} AND incident.vehicle_id = ${vehicleId}
          ${mechanic ? sql`AND repairs.items IS NOT NULL` : sql.empty()}
        UNION ALL
        SELECT 'work_order', orders.id, orders.reported_at,
          jsonb_build_object(
            'kind', 'work_order', 'id', orders.id, 'occurred_at', orders.reported_at,
            'title', orders.issue_type, 'description', orders.description, 'status', orders.status,
            'resolved_at', orders.resolved_at, 'resolution_notes', orders.resolution_notes,
            'cancelled_at', orders.cancelled_at, 'cancellation_reason', orders.cancellation_reason,
            'service_record_id', services.id
          )
        FROM orders LEFT JOIN services ON services.id = orders.completed_service_record_id
        UNION ALL
        SELECT 'service', services.id, services.serviced_on::timestamp AT TIME ZONE 'UTC',
          jsonb_build_object(
            'kind', 'service', 'id', services.id, 'occurred_at', services.serviced_on,
            'is_reading', services.is_reading,
            'title', COALESCE(NULLIF(services.title, ''), line_items.names, 'Service visit'),
            'description', services.notes, 'total_cost', services.total_cost, 'currency', services.currency,
            'odometer', services.odometer, 'workshop_name', services.workshop_name,
            'work_order_id', orders.id
          )
        FROM services
        LEFT JOIN orders ON orders.completed_service_record_id = services.id
        LEFT JOIN LATERAL (
          SELECT string_agg(item.name, ', ' ORDER BY item.name) AS names
          FROM service_record_items item
          WHERE item.service_record_id = services.id
        ) line_items ON true
      )
      SELECT entry FROM entries
      ${kind ? sql`WHERE kind = ${kind}` : sql.empty()}
      ORDER BY occurred DESC, kind, id
      LIMIT ${pageSize + 1} OFFSET ${(page - 1) * pageSize}
    `);
    return { items: result.rows.slice(0, pageSize).map((row) => row.entry), hasMore: result.rows.length > pageSize };
  });
};
