"use client";

import { useQuery } from "@tanstack/react-query";
import { useUnifiedInbox } from "@/app/providers";
import { apiGet } from "@/lib/api/client";
import type { paths } from "@/lib/api/schema";
import { inboxFilters, inboxQuery, inboxHref, views } from "@/lib/work-order-inbox";
import { Incidents } from "../incidents/incident-workspace";
import { RepairDetails } from "./repair-details";
import { useFleetMessageState } from "@/i18n/message-state";
import { useFleetCopy } from "@/i18n/context";
import { formatMessage, lookupLabel } from "@/i18n/format";
import { Input } from "@dco/ui/components/input";
import { useFleetCurrency, type Currency } from "@/lib/api/currency";
import { Suspense, useEffect, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import Link from "next/link";
import { FleetGuideHeader } from "@/components/guides/fleet-guide-header";
import { Card } from "@dco/ui/components/card";
import { Badge } from "@dco/ui/components/badge";
import { Button } from "@dco/ui/components/button";
import { FleetModal } from "@/components/layout/fleet-modal";
import { Select } from "@dco/ui/components/select";
import { EmptyState } from "@dco/ui/components/empty-state";
import { Skeleton } from "@dco/ui/components/skeleton";
import { WorkOrderVehicleFilter } from "@/components/vehicles/work-order-vehicle-filter";
import { vehicleServiceHref } from "@/lib/fleet-record-links";
import { useMembers, useUpdateWorkOrder, useVehicles, useWorkOrders } from "@/lib/api/hooks";
import type { WorkOrder } from "@/lib/api/types";
import { useOrgId, useOrgRole, useSession } from "@/lib/auth/session-context";
import { formatDateTime } from "@dco/ui/lib/format";

type Inbox = paths["/organizations/{id}/work-order-inbox"]["get"]["responses"][200]["content"]["application/json"];

function urgencyTone(urgency: string): "danger" | "warning" | "neutral" {
  if (urgency === "critical" || urgency === "high") return "danger";
  if (urgency === "medium") return "warning";
  return "neutral";
}

function WorkOrderCard({
  order,
  vehicleName,
  action,
}: {
  order: WorkOrder;
  vehicleName: string;
  action?: React.ReactNode;
}) {
  const copy = useFleetCopy("workOrders");
  const incidentCopy = useFleetCopy("incidents");
  return (
    <article className="rounded-lg border border-line-subtle bg-card p-4">
      <div className="flex items-start justify-between gap-3">
        <p className="font-medium text-ink">{vehicleName}</p>
        <Badge tone={order.status === "cancelled" ? "neutral" : urgencyTone(order.urgency)}>
          {order.status === "cancelled" ? copy.cancelled : incidentCopy.urgency + " · " + (lookupLabel(copy.urgencyLabels, order.urgency) ?? order.urgency)}
        </Badge>
      </div>
      <p className="mt-2 text-sm capitalize text-ink">{lookupLabel(copy.issueLabels, order.issue_type) ?? order.issue_type.replaceAll("_", " ")}</p>
      <p className="mt-1 whitespace-pre-wrap break-words text-sm text-ink-caption">{order.description}</p>
      {order.status === "cancelled" && order.cancellation_reason ? (
        <p className="mt-2 text-xs text-ink-caption">
          {formatMessage(copy.cancelled2, { cancellation_reason: String(order.cancellation_reason ?? "") })}
        </p>
      ) : null}
      <p className="mt-3 font-mono text-xs text-ink-caption">
        {order.odometer_km.toLocaleString(undefined, { maximumFractionDigits: 0 })}{" "}{copy.km}
      </p>
      <p className="text-xs text-ink-faint">
        {order.reported_at ? formatDateTime(order.reported_at) : copy.reported}
      </p>
      {order.completion_cost !== null && order.completion_cost !== undefined && <p className="mt-2 text-sm">{formatMessage(copy.completionCost, { value: String(order.completion_cost.toLocaleString(undefined, { maximumFractionDigits: 20 }) ?? ""), currency: String(order.currency ?? "") })}</p>}
      {order.completed_service_record_id && (
        <Link href={vehicleServiceHref(order.vehicle_id, order.completed_service_record_id)} className="mt-3 inline-block text-sm text-gold underline underline-offset-2 focus-visible:outline-2 focus-visible:outline-focus">
          {copy.viewServiceRecord}
        </Link>
      )}
      {action ? <div className="mt-3">{action}</div> : null}
    </article>
  );
}

function PipelineColumn({
  title,
  accent,
  orders,
  emptyText,
  renderCard,
}: {
  title: string;
  accent: string;
  orders: WorkOrder[];
  emptyText: string;
  renderCard: (order: WorkOrder) => React.ReactNode;
}) {
  return (
    <section className="flex min-w-0 flex-col gap-3">
      <div
        className={`flex items-center justify-between rounded-md border-t-2 bg-panel px-4 py-2.5 ${accent}`}
      >
        <h2 className="font-display text-sm font-semibold text-ink">{title}</h2>
        <Badge tone="neutral">{orders.length}</Badge>
      </div>
      {orders.length === 0 ? (
        <Card><EmptyState title={emptyText} /></Card>
      ) : (
        orders.map((order) => <div key={order.id} id={`order-${order.id}`} className="scroll-mt-6">{renderCard(order)}</div>)
      )}
    </section>
  );
}

export default function WorkOrdersPage() {
  return (
    <Suspense fallback={<Skeleton className="h-40 w-full" />}>
      <WorkOrdersBoard />
    </Suspense>
  );
}

function WorkOrdersBoard() {
  const copy = useFleetCopy("workOrders");
  const router = useRouter();
  const params = useSearchParams();
  const vehicleId = params.get("vehicle")?.toLowerCase() || null;
  const orgId = useOrgId();
  const role = useOrgRole();
  const { user } = useSession();
  const canManage = role === "org_admin" || role === "org_manager";

  const unified = useUnifiedInbox();
  const incidents = useFleetCopy("incidents");
  const [hash, setHash] = useState("");
  useEffect(() => {
    const sync = () => setHash(window.location.hash);
    sync();
    window.addEventListener("hashchange", sync);
    window.addEventListener("popstate", sync);
    return () => {
      window.removeEventListener("hashchange", sync);
      window.removeEventListener("popstate", sync);
    };
  }, [params]);
  const filters = inboxFilters(params, hash);
  const query = inboxQuery(filters);
  const inbox = useQuery({
    queryKey: ["fleet", "work-order-inbox", orgId, role, user?.id, query],
    queryFn: () => apiGet<Inbox>(`/organizations/${orgId}/work-order-inbox?${query}`),
    enabled: unified && !!orgId,
  });
  function navigate(changes: Parameters<typeof inboxHref>[1]) {
    setHash("");
    router.replace(inboxHref(params, changes), { scroll: false });
  }
  const legacy = useWorkOrders(unified ? null : orgId, vehicleId);
  const { isLoading, isError, isFetching, refetch } = unified ? inbox : legacy;
  const data = legacy.data;
  const { data: members } = useMembers(orgId, canManage);
  const vehiclesQuery = useVehicles(orgId);
  const updateOrder = useUpdateWorkOrder(orgId);
  const currencyQuery = useFleetCurrency(orgId);
  const fleetCurrency = currencyQuery.data ? (currencyQuery.data.enabled ? currencyQuery.data.currency : "MMK") : null;
  const [draftCurrency, setDraftCurrency] = useState<Currency | null>(null);
  const [cost, setCost] = useState("");
  const [error, setError] = useFleetMessageState("workOrders", null);

  const [advance, setAdvance] = useState<{ id: string; next: string; revision?: string; assign?: boolean } | null>(
    null,
  );
  const [assignee, setAssignee] = useState("");
  const [notes, setNotes] = useState("");
  const [cancelling, setCancelling] = useState<WorkOrder | null>(null);
  const [cancelReason, setCancelReason] = useState("");

  useEffect(() => {
    if (window.location.hash) document.getElementById(window.location.hash.slice(1))?.scrollIntoView({ block: "center" });
  }, [data, inbox.data]);

  const orders = unified ? inbox.data?.items.flatMap(item => item.kind === "incident" ? item.repairs : [item.order]) ?? [] : data?.items ?? [];
  const vehicles = vehiclesQuery.data?.items ?? [];
  const selectedVehicle = vehicles.find((vehicle) => vehicle.id === vehicleId);
  const currencyFor = (order?: WorkOrder) => vehicles.find(v => v.id === order?.vehicle_id)?.base_currency ?? fleetCurrency;
  const currentCurrency = currencyFor(orders.find(o => o.id === advance?.id));
  const mechanics =
    members?.items.filter((m) => ["org_manager", "org_mechanic"].includes(m.role)) ?? [];

  const options = [
    { value: "", label: copy.unassigned },
    ...mechanics.filter(m => m.status === "active").map(m => ({ value: m.user_id, label: m.display_name || m.email })),
  ];
  const person = (id: string) => {
    const member = members?.items.find(m => m.user_id === id);
    return member?.display_name || member?.email || id;
  };

  function nextStatus(status: string): string | null {
    if (status === "reported") return "in_progress";
    if (status === "in_progress") return "completed";
    return null;
  }

  const byStage = (stage: string) => orders.filter((o) => o.status === stage);
  const reported = byStage("reported");
  const inProgress = byStage("in_progress");
  const completed = byStage("completed");
  const cancelled = byStage("cancelled");
  const openCount = reported.length + inProgress.length;
  const criticalOpen = orders.filter(
    (o) =>
      o.status !== "completed" &&
      o.status !== "cancelled" &&
      (o.urgency === "critical" || o.urgency === "high"),
  ).length;

  const vehicleName = (id: string) => vehicles.find((v) => v.id === id)?.name ?? id.slice(0, 8);

  function selectVehicle(id: string | null) {
    if (unified) return navigate({ vehicle: id });
    if (id === vehicleId) return;
    const next = new URLSearchParams(params);
    if (id) next.set("vehicle", id);
    else next.delete("vehicle");
    router.replace(next.size ? `/work-orders?${next}` : "/work-orders", { scroll: false });
  }

  async function onAdvance() {
    if (!advance) return;
    setError(null);
    if (advance.next === "completed") {
      if (!draftCurrency || currencyQuery.isError || draftCurrency !== currentCurrency) {
        setError({ key: "fleetCurrencyIsUnavailableOrHasChangedConfirm" });
        return;
      }
      const pattern = draftCurrency === "MMK" ? /^\d+$/ : /^\d+(?:\.\d{1,2})?$/;
      if (!pattern.test(cost) || !Number.isFinite(Number(cost))) {
        setError(draftCurrency === "MMK" ? { key: "enterANonNegativeWholeMmkAmount" } : { key: "enterANonNegativeAmountWithAtMost" });
        return;
      }
    }
    try {
      await updateOrder.mutateAsync({
        id: advance.id,
        expected_updated_at: advance.revision,
        status: advance.next,
        ...(advance.assign && assignee ? { assigned_to: assignee } : {}),
        ...(advance.next === "completed" ? { completion_cost: Number(cost), currency: draftCurrency!, resolution_notes: notes || null } : {}),
      });
      setAdvance(null);
      setAssignee("");
      setNotes("");
      setCost("");
    } catch (err) {
      setError(err instanceof Error ? err.message : { key: "unableToUpdateWorkOrder" });
      await currencyQuery.refetch();
    }
  }

  async function onCancelWorkOrder() {
    if (!cancelling) return;
    setError(null);
    if (!cancelReason.trim()) {
      setError({ key: "recordWhyThisRepairIsBeingCancelled" });
      return;
    }
    try {
      await updateOrder.mutateAsync({
        id: cancelling.id,
        expected_updated_at: cancelling.updated_at ?? undefined,
        status: "cancelled",
        cancellation_reason: cancelReason.trim(),
      });
      setCancelling(null);
      setCancelReason("");
    } catch (err) {
      setError(err instanceof Error ? err.message : { key: "unableToCancelWorkOrder" });
    }
  }

  function actionFor(order: WorkOrder) {
    const next = nextStatus(order.status);
    if (!canManage || !next) return undefined;
    return (
      <div className="flex flex-col gap-2">
        <Button
          size="sm"
          variant={next === "in_progress" ? "primary" : "secondary"}
          className="w-full"
          onClick={() => {
            setCost(""); setNotes(""); setAssignee(""); setError(null); setDraftCurrency(currencyFor(order));
            setAdvance({ id: order.id, next, revision: order.updated_at ?? undefined, assign: !unified && next === "in_progress" });
          }}
        >
          {next === "in_progress" ? copy.startWork : copy.markCompleted}
        </Button>
        <Button
          size="sm"
          variant="destructive"
          className="w-full"
          onClick={() => {
            setCancelReason("");
            setError(null);
            setCancelling(order);
          }}
        >
          {copy.cancelRepair}
        </Button>
      </div>
    );
  }

  function renderRepair(order: WorkOrder) {
    return <div key={order.id} id={filters.view === "incidents" ? undefined : "order-" + order.id}>
      <WorkOrderCard order={order} vehicleName={vehicleName(order.vehicle_id)} action={
        <div className="flex flex-col gap-2">
          <p className="text-sm font-medium">{lookupLabel(incidents.eventLabels, order.status)} · {copy.severity} {lookupLabel(copy.urgencyLabels, order.severity ?? order.urgency)}</p>
          {order.resolution_notes && <p className="text-sm">{order.resolution_notes}</p>}
          {canManage && orgId && <RepairDetails order={order} org={orgId} options={options} person={person} />}
          {actionFor(order)}
        </div>
      } />
    </div>;
  }
  const counts = inbox.data?.counts;
  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="workOrders"
        title={copy.workOrders}
        meta={
          unified ? (counts && formatMessage(copy.summary, { reviews: counts.openIncidents, repairs: counts.openRepairs, urgent: counts.urgentRepairs })) :
          orders.length === 0
            ? undefined
            : formatMessage(copy.openCriticalOrHigh, { openCount: String(openCount), criticalOpen: String(criticalOpen) })
        }
        actions={
          <div className="flex flex-wrap items-center gap-2">
          {unified && orgId && <Incidents key={orgId} org={orgId} manage={canManage} embedded />}
          <WorkOrderVehicleFilter
            vehicles={vehicles}
            selectedId={vehicleId}
            loading={vehiclesQuery.isLoading}
            failed={vehiclesQuery.isError}
            onSelect={selectVehicle}
          />
          </div>
        }
      />

      {unified && <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap gap-2">
          {views.map(view => <Button key={view} size="sm" aria-pressed={filters.view === view}
            variant={filters.view === view ? "primary" : "secondary"} onClick={() => navigate({ view })}>{copy[view]}</Button>)}
        </div>
        <form className="flex flex-wrap items-center gap-2" onSubmit={event => {
          event.preventDefault();
          navigate({ q: String(new FormData(event.currentTarget).get("q") ?? "").trim() });
        }}>
          <Input type="search" name="q" key={query} defaultValue={filters.search} maxLength={200} aria-label={copy.query} placeholder={copy.query} />
          <Button type="submit" variant="secondary">{copy.search}</Button>
          {(filters.search || filters.orderId || vehicleId) && <Button type="button" variant="secondary"
            onClick={() => navigate({ vehicle: null, q: "" })}>{copy.clear}</Button>}
        </form>
      </div>}
      {isError ? (
        <Card>
          <EmptyState
            title={copy.couldNotLoadWorkOrders}
            action={<Button variant="secondary" onClick={() => void refetch()} disabled={isFetching}>{copy.tryAgain}</Button>}
          />
        </Card>
      ) : isLoading ? (
        <div className="grid grid-cols-1 gap-5 lg:grid-cols-2 xl:grid-cols-4">
          {[0, 1, 2, 3].map((i) => (
            <Skeleton key={i} className="h-40 w-full" />
          ))}
        </div>
      ) : unified ? (
        <div className="flex flex-col gap-4">
          <p role="status" className="text-sm text-ink-caption">{formatMessage(copy.matches, { count: inbox.data?.total ?? 0 })}</p>
          {!inbox.data?.items.length && <Card><EmptyState title={copy.empty} /></Card>}
          {inbox.data?.items.map(item => {
            if (item.kind === "work_order") return renderRepair(item.order);
            const event = item.incident;
            const openRepairs = item.repairs.filter(o => nextStatus(o.status)).length;
            return <section key={item.kind + item.id} className="rounded-lg border border-line-subtle bg-panel p-4">
              <div className="flex flex-wrap items-center gap-3">
                <h2 className="font-semibold">{vehicleName(event.vehicleId)} · {lookupLabel(incidents.eventLabels, event.category)}</h2>
                <Badge tone={event.closedAt ? "neutral" : "warning"}>{event.closedAt ? copy.reviewed : copy.pending}</Badge>
                <Badge tone={urgencyTone(event.severity)}>{copy.severity} · {lookupLabel(copy.urgencyLabels, event.severity)}</Badge>
                {openRepairs > 0 && <span className="text-sm">{formatMessage(copy.openRepairs, { count: openRepairs })}</span>}
                <time className="text-sm text-ink-caption">{formatDateTime(event.eventAt)}</time>
                <Button className="ml-auto" size="sm" variant="secondary" onClick={() => navigate({ incident: item.id })}>{incidents.incidentDetails}</Button>
              </div>
              <p className="mt-2 whitespace-pre-wrap break-words text-sm">{event.description}</p>
              {item.repairs.length > 0 && <div className="mt-4 grid gap-3 lg:grid-cols-2">{item.repairs.map(renderRepair)}</div>}
            </section>;
          })}
          {(filters.page > 1 || inbox.data?.hasMore) && <div className="flex items-center gap-3">
            <Button variant="secondary" disabled={filters.page === 1} onClick={() => navigate({ page: filters.page - 1 })}>{incidents.previous}</Button>
            {filters.page}
            <Button variant="secondary" disabled={!inbox.data?.hasMore} onClick={() => navigate({ page: filters.page + 1 })}>{incidents.next}</Button>
          </div>}
        </div>
      ) : orders.length === 0 && !vehicleId ? (
        <Card>
          <EmptyState
            title={copy.noWorkOrders}
            description={copy.driversReportIssuesFromTheirAssignmentOrdersAppear}
          />
        </Card>
      ) : (
        <div className="grid grid-cols-1 gap-5 lg:grid-cols-2 xl:grid-cols-4">
          {orders.length === 0 && (
            <p className="col-span-full text-sm text-ink-caption" role="status">
              {copy.noWorkOrdersFor}{" "}{selectedVehicle?.name ?? copy.theSelectedVehicle}.
            </p>
          )}
          <PipelineColumn
            title={copy.reported}
            accent="border-t-warning"
            orders={reported}
            emptyText="No reported work orders"
            renderCard={(order) => (
              <WorkOrderCard
                order={order}
                vehicleName={vehicleName(order.vehicle_id)}
                action={actionFor(order)}
              />
            )}
          />
          <PipelineColumn
            title={copy.inProgress}
            accent="border-t-info"
            orders={inProgress}
            emptyText="No active repairs"
            renderCard={(order) => (
              <WorkOrderCard
                order={order}
                vehicleName={vehicleName(order.vehicle_id)}
                action={actionFor(order)}
              />
            )}
          />
          <PipelineColumn
            title={copy.completed}
            accent="border-t-success"
            orders={completed}
            emptyText="No completed work orders"
            renderCard={(order) => (
              <WorkOrderCard order={order} vehicleName={vehicleName(order.vehicle_id)} />
            )}
          />
          <PipelineColumn
            title={copy.cancelled3}
            accent="border-t-line-strong"
            orders={cancelled}
            emptyText="No cancelled work orders"
            renderCard={(order) => (
              <WorkOrderCard order={order} vehicleName={vehicleName(order.vehicle_id)} />
            )}
          />
        </div>
      )}

      <FleetModal
        open={Boolean(advance)}
        onClose={() => setAdvance(null)}
        title={advance?.next === "completed" ? copy.completeWorkOrder : copy.startWorkOrder}
        confirmLabel={advance?.next === "completed" ? copy.complete : copy.start}
        loading={updateOrder.isPending}
        onSubmit={() => void onAdvance()}
      >
        <div className="flex flex-col gap-3">
          {advance?.assign ? (
            <Select
              label={copy.assignTo}
              options={[
                { value: "", label: copy.unassigned },
                ...mechanics.map((m) => ({
                  value: m.user_id,
                  label: m.display_name || m.email,
                })),
              ]}
              value={assignee}
              onChange={setAssignee}
            />
          ) : null}
          {advance?.next === "completed" ? (
            <>
            <Input label={formatMessage(copy.completionCost2, { value: String(draftCurrency ?? copy.currencyNotSelected) })} inputMode="decimal" value={cost} onChange={e => setCost(e.target.value)} />
            <p className="text-xs">{copy.enterTheEquivalentCostIn}{" "}{draftCurrency ?? copy.theFleetCurrency}{copy.noAutomaticConversionIsAppliedYouMayRecord}</p>
            {currentCurrency && currentCurrency !== draftCurrency && <Button variant="secondary" onClick={() => { setDraftCurrency(currentCurrency); setCost(""); setError(null); }}>{formatMessage(copy.useAndReEnterCost, { currentCurrency: String(currentCurrency ?? "") })}</Button>}
            <textarea
              className="min-h-20 rounded-md border border-line-strong bg-field p-3 text-sm text-ink"
              placeholder={copy.resolutionNotesOptional}
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
            />
            </>
          ) : null}
          {error && <p role="alert" className="text-danger">{error}</p>}
          <p className="text-xs text-ink-caption">
            {formatMessage(copy.signedInAs, { email: String(user?.email ?? "") })}{role ?? "—"})
          </p>
        </div>
      </FleetModal>

      <FleetModal
        open={Boolean(cancelling)}
        onClose={() => {
          if (!updateOrder.isPending) {
            setCancelling(null);
            setCancelReason("");
            setError(null);
          }
        }}
        title={copy.cancelRepair}
        confirmLabel={copy.cancelRepair}
        destructive
        loading={updateOrder.isPending}
        onSubmit={() => void onCancelWorkOrder()}
      >
        <div className="flex flex-col gap-3">
          <p>
            {copy.thisClearsTheOpenRepairSoHandoverCan}
          </p>
          <label className="flex flex-col gap-1.5 text-xs font-medium text-ink-caption">
            {copy.reason}
            <textarea
              className="min-h-24 rounded-md border border-line-strong bg-field p-3 text-sm text-ink"
              rows={3}
              maxLength={1000}
              value={cancelReason}
              onChange={(event) => {
                setCancelReason(event.target.value);
                setError(null);
              }}
            />
          </label>
          {error && <p role="alert" className="text-danger">{error}</p>}
        </div>
      </FleetModal>
    </div>
  );
}
