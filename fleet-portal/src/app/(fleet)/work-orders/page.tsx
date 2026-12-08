"use client";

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
  return (
    <article className="rounded-lg border border-line-subtle bg-card p-4">
      <div className="flex items-start justify-between gap-3">
        <p className="font-medium text-ink">{vehicleName}</p>
        <Badge tone={order.status === "cancelled" ? "neutral" : urgencyTone(order.urgency)}>
          {order.status === "cancelled" ? copy.cancelled : lookupLabel(copy.urgencyLabels, order.urgency) ?? order.urgency}
        </Badge>
      </div>
      <p className="mt-2 text-sm capitalize text-ink">{lookupLabel(copy.issueLabels, order.issue_type) ?? order.issue_type.replaceAll("_", " ")}</p>
      <p className="mt-1 line-clamp-2 text-xs text-ink-caption">{order.description}</p>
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

  const { data, isLoading, isError, isFetching, refetch } = useWorkOrders(orgId, vehicleId);
  const { data: members } = useMembers(orgId);
  const vehiclesQuery = useVehicles(orgId);
  const updateOrder = useUpdateWorkOrder(orgId);
  const currencyQuery = useFleetCurrency(orgId);
  const fleetCurrency = currencyQuery.data ? (currencyQuery.data.enabled ? currencyQuery.data.currency : "MMK") : null;
  const [draftCurrency, setDraftCurrency] = useState<Currency | null>(null);
  const [cost, setCost] = useState("");
  const [error, setError] = useFleetMessageState("workOrders", null);

  const [advance, setAdvance] = useState<{ id: string; next: string; assign?: boolean } | null>(
    null,
  );
  const [assignee, setAssignee] = useState("");
  const [notes, setNotes] = useState("");
  const [cancelling, setCancelling] = useState<WorkOrder | null>(null);
  const [cancelReason, setCancelReason] = useState("");

  useEffect(() => {
    if (window.location.hash) document.getElementById(window.location.hash.slice(1))?.scrollIntoView({ block: "center" });
  }, [data]);

  const orders = data?.items ?? [];
  const vehicles = vehiclesQuery.data?.items ?? [];
  const selectedVehicle = vehicles.find((vehicle) => vehicle.id === vehicleId);
  const currencyFor = (order?: WorkOrder) => vehicles.find(v => v.id === order?.vehicle_id)?.base_currency ?? fleetCurrency;
  const currentCurrency = currencyFor(orders.find(o => o.id === advance?.id));
  const mechanics =
    members?.items.filter((m) => ["org_manager", "org_mechanic"].includes(m.role)) ?? [];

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
            setAdvance({ id: order.id, next, assign: next === "in_progress" });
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

  return (
    <div className="flex flex-col gap-6">
      <FleetGuideHeader guide="workOrders"
        title={copy.workOrders}
        meta={
          orders.length === 0
            ? undefined
            : formatMessage(copy.openCriticalOrHigh, { openCount: String(openCount), criticalOpen: String(criticalOpen) })
        }
        actions={
          <WorkOrderVehicleFilter
            vehicles={vehicles}
            selectedId={vehicleId}
            loading={vehiclesQuery.isLoading}
            failed={vehiclesQuery.isError}
            onSelect={selectVehicle}
          />
        }
      />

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
