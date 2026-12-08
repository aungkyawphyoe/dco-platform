"use client";

import { useFleetCopy } from "@/i18n/context";
import { formatMessage } from "@/i18n/format";
import { useState } from "react";
import Link from "next/link";
import { useQuery } from "@tanstack/react-query";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { Card } from "@dco/ui/components/card";
import { EmptyState } from "@dco/ui/components/empty-state";
import { Skeleton } from "@dco/ui/components/skeleton";
import { formatDateTime } from "@dco/ui/lib/format";
import { apiGet } from "@/lib/api/client";
import type { components, paths } from "@/lib/api/schema";
import { vehicleServiceHref, workOrderHref } from "@/lib/fleet-record-links";

type Entry = components["schemas"]["VehicleHistoryEntry"];
type History = paths["/organizations/{id}/vehicles/{vehicleId}/history"]["get"]["responses"][200]["content"]["application/json"];





const tones = {
  open: "warning",
  closed: "neutral",
  reported: "warning",
  in_progress: "info",
  completed: "success",
  cancelled: "neutral",
} as const;

const recordLink = "w-fit text-sm text-gold underline underline-offset-2 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus";
const serviceDate = new Intl.DateTimeFormat(undefined, { dateStyle: "medium", timeZone: "UTC" });

function TimelineRow({ entry, vehicleId }: { entry: Entry; vehicleId: string }) {
  const copy = useFleetCopy("vehicleHistory");
  const title = entry.kind === "service"
    ? entry.is_reading ? copy.odometerReading : entry.title
    : entry.title.replaceAll("_", " ");
  const when = entry.kind === "service" ? serviceDate.format(new Date(entry.occurred_at)) : formatDateTime(entry.occurred_at);

  return (
    <li>
      <details className="group">
        <summary className="grid cursor-pointer list-none gap-2 px-4 py-4 hover:bg-panel focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-focus sm:grid-cols-[9rem_minmax(0,1fr)_auto] sm:items-start sm:gap-4 sm:px-5 [&::-webkit-details-marker]:hidden">
          <time dateTime={entry.occurred_at} className="text-xs text-ink-caption sm:pt-1">{when}</time>
          <span className="min-w-0">
            <span className="block text-xs text-ink-caption">
              {entry.kind === "service" && entry.is_reading ? copy.reading : copy.kinds[entry.kind]}
            </span>
            <span className={`block break-words font-display font-semibold text-ink ${entry.kind === "service" ? "" : "capitalize"}`}>{title}</span>
          </span>
          <span className="flex items-center gap-3 sm:justify-end">
            {entry.kind === "service"
              ? !entry.is_reading && <span className="font-mono text-xs">{entry.total_cost.toLocaleString()} {entry.currency}</span>
              : <Badge tone={tones[entry.status]}>{copy.statusLabels[entry.status]}</Badge>}
            <span aria-hidden="true" className="ml-auto size-2 shrink-0 rotate-45 border-r border-b border-current text-ink-caption group-open:rotate-[225deg]" />
          </span>
        </summary>
        <div className="flex flex-col gap-3 px-4 pb-5 text-sm text-ink-muted sm:pr-5 sm:pl-[11.25rem]">
          {entry.description && <p className="max-w-prose whitespace-pre-wrap break-words">{entry.description}</p>}
          {entry.kind === "incident" && (
            <>
              <Link className={recordLink} href={`/incidents?incident=${encodeURIComponent(entry.id)}`}>{copy.viewIncident}</Link>
              {entry.work_orders.length > 0 && (
                <ul className="space-y-2">
                  {entry.work_orders.map((order) => (
                    <li key={order.id}>
                      <Link className={recordLink} href={workOrderHref(vehicleId, order.id)}>{formatMessage(copy.workOrder, { description: String(order.description ?? "") })}</Link>
                    </li>
                  ))}
                </ul>
              )}
            </>
          )}
          {entry.kind === "work_order" && (
            <>
              {entry.resolved_at && <p>{formatMessage(copy.completed, { dateTime: String(formatDateTime(entry.resolved_at) ?? "") })}</p>}
              {entry.resolution_notes && <p className="max-w-prose whitespace-pre-wrap break-words">{entry.resolution_notes}</p>}
              {entry.cancelled_at && <p>{formatMessage(copy.cancelled, { dateTime: String(formatDateTime(entry.cancelled_at) ?? "") })}</p>}
              {entry.cancellation_reason && <p className="max-w-prose whitespace-pre-wrap break-words">{entry.cancellation_reason}</p>}
              <Link className={recordLink} href={workOrderHref(vehicleId, entry.id)}>{copy.viewWorkOrder}</Link>
              {entry.service_record_id && <Link className={recordLink} href={vehicleServiceHref(vehicleId, entry.service_record_id)}>{copy.viewLinkedServiceRecord}</Link>}
            </>
          )}
          {entry.kind === "service" && (
            <>
              {entry.workshop_name && <p className="break-words">{entry.workshop_name}</p>}
              {entry.odometer !== null && <p>{entry.odometer.toLocaleString()}{" "}{copy.km}</p>}
              <Link className={recordLink} href={vehicleServiceHref(vehicleId, entry.id)}>{copy.viewServiceRecord}</Link>
              {entry.work_order_id && <Link className={recordLink} href={workOrderHref(vehicleId, entry.work_order_id)}>{copy.viewLinkedWorkOrder}</Link>}
            </>
          )}
        </div>
      </details>
    </li>
  );
}

export function VehicleHistory({ orgId, vehicleId }: { orgId: string; vehicleId: string }) {
  const copy = useFleetCopy("vehicleHistory");
  const filters = [
    { kind: "all", label: copy.all },
    { kind: "incident", label: copy.incidents },
    { kind: "work_order", label: copy.workOrders },
    { kind: "service", label: copy.services },
  ] as const;
  const [filter, setFilter] = useState<typeof filters[number]["kind"]>("all");
  const [page, setPage] = useState(1);
  const search = new URLSearchParams({ page: String(page) });
  if (filter !== "all") search.set("kind", filter);
  const history = useQuery({
    queryKey: ["fleet", "vehicle-history", orgId, vehicleId, filter, page],
    queryFn: () => apiGet<History>(`/organizations/${orgId}/vehicles/${vehicleId}/history?${search}`),
  });

  return (
    <section aria-label={copy.vehicleHistory} className="flex flex-col gap-4">
      <div role="group" aria-label={copy.historyType} className="flex flex-wrap gap-1.5 sm:gap-2">
        {filters.map(({ kind, label }) => (
          <Button key={kind} type="button" size="sm" variant="secondary"
            aria-pressed={filter === kind}
            className="aria-pressed:border-gold aria-pressed:bg-panel aria-pressed:text-gold max-sm:h-10 max-sm:px-2"
            onClick={() => { setFilter(kind); setPage(1); }}>
            {label}
          </Button>
        ))}
      </div>
      <Card>
        {history.isPending ? (
          <div role="status" aria-label={copy.loadingHistory} className="space-y-3 p-5">
            {[0, 1, 2].map((index) => <Skeleton key={index} className="h-12 w-full" />)}
          </div>
        ) : history.isError ? (
          <EmptyState title={copy.couldNotLoadVehicleHistory}
            action={<Button variant="secondary" onClick={() => void history.refetch()}>{copy.tryAgain}</Button>} />
        ) : history.data.items.length === 0 ? (
          <EmptyState title={page === 1 ? copy.descriptions[filter] : copy.noHistoryOnThisPage} />
        ) : (
          <ol className="divide-y divide-line-subtle">
            {history.data.items.map((entry) => <TimelineRow key={`${entry.kind}:${entry.id}`} entry={entry} vehicleId={vehicleId} />)}
          </ol>
        )}
      </Card>
      {(page > 1 || history.data?.hasMore) && (
        <div className="flex gap-2 self-end">
          <Button type="button" variant="secondary" disabled={page === 1} onClick={() => setPage(page - 1)}>{copy.previous}</Button>
          <Button type="button" variant="secondary" disabled={!history.data?.hasMore} onClick={() => setPage(page + 1)}>{copy.next}</Button>
        </div>
      )}
    </section>
  );
}
